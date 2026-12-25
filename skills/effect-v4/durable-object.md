# Run Effect inside a Durable Object

`kru:durable-objects` covers choosing the object, storage, alarms and test setup. This recipe covers what Effect adds: where the runtime lives, how a socket hibernates around it and what keeps an idle object awake. The browser side is `effect-ui`'s [live data recipe](../effect-ui/live.md), which reads the same frames.

## One runtime per object, built from its storage

- **Keep the `ManagedRuntime` in an instance field.** Objects of one class can share an isolate, so a module-level runtime would hand every object the first one's storage. The Layer takes `ctx.storage.sql` and builds on the first run. Every later run waits for that build, so a schema created there needs no `blockConcurrencyWhile`.
- **Rebuild from storage every time.** Waking runs the constructor again with empty memory. Store what must survive in SQLite, and small per-socket facts in `ws.serializeAttachment`. Cloudflare has no shutdown hook, so a Layer finalizer may never run: save at the write, never at release.
- **Accept with `ctx.acceptWebSocket`** in the object's `fetch`, since an upgrade can't go through RPC, and handle events in the class methods. `webSocketMessage` gets text or an `ArrayBuffer` from the client: decode it with a Schema and run the effect as `add` does below. `server.accept()` or a socket held by a scoped Stream keeps the object in memory. Read the open sockets from `ctx.getWebSockets()` at each send, because a `PubSub` or `SubscriptionRef` of subscribers is empty after a wake. Answer client heartbeats with `ctx.setWebSocketAutoResponse`, which replies without waking the object.
- **Send whole state, read and sent in one synchronous step.** An older list then never lands after a newer one, and a client that reconnects is current after its first frame.
- **Finish every fiber inside the call that started it.** `Effect.sleep`, `Schedule` and `Effect.timeout` use `setTimeout`, and a pending timer blocks hibernation. A forked fiber that only waits on a queue doesn't block it and disappears without a finalizer. A bounded retry awaited by a method is fine. Later or repeating work goes in `ctx.storage.setAlarm`, with `alarm()` running the effect. A failure left in that effect rejects `alarm()`, and Cloudflare runs it again up to six times: make it safe to repeat, and catch what shouldn't be retried.

The Worker in front has no such object to own a runtime. Run each request with `Effect.runPromise`, or read the `MixedScheduler` gotcha in the installed `effect/src/Scheduler.ts` before sharing one runtime across requests.

```ts
// src/worker.ts
import { DurableObject } from "cloudflare:workers"
import { Context, Effect, Layer, ManagedRuntime, Schema } from "effect"

export interface Env { readonly ROOM: DurableObjectNamespace<Room> }

const Add = Schema.Struct({ video: Schema.NonEmptyString })
const Clip = Schema.Struct({ id: Schema.Number, video: Schema.String })
const encodePush = Schema.encodeSync(Schema.fromJsonString(Schema.Struct({ clips: Schema.Array(Clip) })))

class Clips extends Context.Service<Clips, {
  readonly add: (video: string) => Effect.Effect<void>
  readonly push: (sockets: ReadonlyArray<WebSocket>) => Effect.Effect<void>
}>()("app/Clips") {
  static readonly layer = (sql: SqlStorage) => Layer.sync(Clips, () => {
    sql.exec("CREATE TABLE IF NOT EXISTS clips (id INTEGER PRIMARY KEY AUTOINCREMENT, video TEXT NOT NULL)")
    return Clips.of({
      add: (video) => Effect.sync(() => { sql.exec("INSERT INTO clips (video) VALUES (?)", video) }),
      push: (sockets) => Effect.sync(() => {
        const clips = sql.exec<typeof Clip.Type>("SELECT id, video FROM clips ORDER BY id").toArray()
        const text = encodePush({ clips })
        // A closing socket is still listed, and sending to it throws, so skip it.
        for (const ws of sockets) if (ws.readyState === WebSocket.OPEN) ws.send(text)
      })
    })
  })
}

export class Room extends DurableObject<Env> {
  private readonly runtime: ManagedRuntime.ManagedRuntime<Clips, never>
  constructor(ctx: DurableObjectState, env: Env) {
    super(ctx, env)
    this.runtime = ManagedRuntime.make(Clips.layer(ctx.storage.sql))
  }
  override async fetch(): Promise<Response> {
    const { 0: client, 1: server } = new WebSocketPair()
    this.ctx.acceptWebSocket(server)
    await this.runtime.runPromise(Clips.use((clips) => clips.push([server])))
    return new Response(null, { status: 101, webSocket: client })
  }
  async add(video: string): Promise<void> {
    await this.runtime.runPromise(Clips.use((clips) =>
      Effect.andThen(clips.add(video), Effect.suspend(() => clips.push(this.ctx.getWebSockets())))
    ))
  }
  override webSocketClose(ws: WebSocket) { ws.close() }
}

export default {
  fetch: (request: Request, env: Env): Promise<Response> =>
    Effect.runPromise(Effect.gen(function*() {
      const url = new URL(request.url)
      const room = env.ROOM.getByName(url.searchParams.get("room") ?? "main")
      if (url.pathname === "/live") return yield* Effect.promise(() => room.fetch(request))
      const { video } = yield* Effect.tryPromise(() => request.json()).pipe(
        Effect.flatMap(Schema.decodeUnknownEffect(Add))
      )
      yield* Effect.promise(async () => { await room.add(video) })
      return new Response(null, { status: 204 })
    }).pipe(Effect.catch(() => Effect.succeed(new Response("Expected { video }", { status: 400 })))))
}
```

For SQL through `effect/sql`, build `SqliteClient.layer({ storage: ctx.storage })` from `@effect/sql-sqlite-do` into the same runtime. Passing `db: ctx.storage.sql` instead makes `withTransaction` fail.

## Prove it sleeps and wakes

Check two things: the object is rebuilt while its sockets stay open, and a leftover timer is caught. The probe subclass adds the instance id and the two leftovers, so the recipe stays free of test code.

```ts
// src/probe.ts
import { Effect } from "effect"
import app, { Room } from "./worker.js"

export class Probe extends Room {
  private readonly born = crypto.randomUUID()
  probe(act: string): string {
    if (act === "sleep") Effect.runFork(Effect.sleep("60 seconds"))
    if (act === "park") Effect.runFork(Effect.never)
    return this.born
  }
}

export default {
  fetch: async (request: Request, env: { readonly ROOM: DurableObjectNamespace<Probe> }) => {
    const { pathname, searchParams } = new URL(request.url)
    if (pathname !== "/probe") return app.fetch(request, env)
    const room = env.ROOM.getByName(searchParams.get("room") ?? "main")
    return new Response(await room.probe(searchParams.get("act") ?? ""))
  }
}
```

```ts
// cloudflare.config.ts
import { bindings, defineConfig, exports } from "cf/config"
import * as entrypoint from "./src/probe.ts" with { type: "cf-worker" }

// The app itself uses ./src/worker.ts and exports Room.
export default defineConfig({
  worker: {
    name: "effect-room",
    entrypoint,
    compatibilityDate: "2026-12-10",
    env: { ROOM: bindings.durableObject({ worker: "effect-room", exportName: "Probe" }) },
    exports: { Probe: exports.durableObject({ storage: "sqlite" }) }
  }
})
```

```ts
// vite.config.ts
import { cloudflare } from "@cloudflare/vite-plugin"
import { defineConfig } from "vite"
export default defineConfig({ plugins: [cloudflare()] })
```

```js
// check.mjs
import assert from "node:assert/strict"
const http = process.argv[2]
const run = crypto.randomUUID()
const url = (path, room, act = "") => `${http}${path}?room=${run}-${room}&act=${act}`
const probe = async (room, act) => (await fetch(url("/probe", room, act))).text()
const add = async (room, body) =>
  (await fetch(url("/clips", room), { method: "POST", body: JSON.stringify(body) })).status
const open = (room) => new Promise((resolve, reject) => {
  const live = { frames: [], closed: false }
  const ws = new WebSocket(url("/live", room).replace("http", "ws"))
  ws.onmessage = ({ data }) => { live.frames.push(JSON.parse(data).clips.map((c) => c.video)); resolve(live) }
  ws.onclose = () => { live.closed = true }
  ws.onerror = reject
})

const rooms = ["idle", "sleep", "park"]
const live = await Promise.all(rooms.map(open))
assert.equal(await add("idle", { video: "one" }), 204)
assert.equal(await add("idle", { video: "" }), 400)
const before = await Promise.all(rooms.map((room) => probe(room, room)))
await new Promise((resolve) => setTimeout(resolve, 20_000))
const after = await Promise.all(rooms.map((room) => probe(room)))
const rebuilt = rooms.filter((_, i) => before[i] !== after[i])
assert.deepEqual(rebuilt, ["idle", "park"], "a pending timer must be the only thing that blocks sleep")
assert.deepEqual(live.map((l) => l.closed), [false, false, false])

assert.equal(await add("idle", { video: "two" }), 204)
await new Promise((resolve) => setTimeout(resolve, 500))
assert.deepEqual(live[0].frames, [[], ["one"], ["one", "two"]])
console.log("ok: slept with sockets open, woke with its clips, pushed over the same socket")
process.exit(0)
```

Reproduced with `effect@4.2.2`, `cf@1.1.0`, `@cloudflare/vite-plugin@2.0.3`, `vite@8.4.2` and `@cloudflare/workers-types@5.20261208.1`, on strict NodeNext settings with `types: ["@cloudflare/workers-types"]`. Start `vite dev`, then run `node check.mjs <dev server URL>`.

**What local dev can't prove.** The local runtime does evict the idle object and rebuild it with its sockets attached, so this check catches a leftover timer and state kept only in memory. It says nothing about when Cloudflare's network evicts, what duration it bills or how a deploy drops sockets. Hibernated sockets do close on a deploy, so the client still has to reconnect. After a deploy, confirm idle duration in the Durable Object metrics.

## `@effect/platform-cloudflare` is for Effect Cluster

It runs `effect/cluster` on Durable Objects: each entity instance, workflow, durable queue and singleton is an object, reached through typed RPC from the Worker. Choose it when the design is already entities or workflows, or when you need persisted requests that replay after a restart.

For browser WebSockets, use the recipe above. In 4.2.2 the package has no WebSocket code: its object classes answer typed RPC and their own alarms. A plain object that only wants Effect inside needs `effect` alone.

Install both together: `pnpm add --save-exact effect@latest @effect/platform-cloudflare@latest`. Its 4.2.2 README says `@rc`, but the package has no `rc` tag and `effect@rc` is an older 4.0.0 prerelease. Check `dist-tags` on npm for both. It is experimental and may change in a patch release, so keep both pinned to one exact version.
