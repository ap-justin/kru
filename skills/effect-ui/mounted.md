# Close the editor during an active save

Compile beside [editor.ts](editor.md) as `mounted.ts` with DOM types. Run in a jsdom test environment with its document and event constructors installed before import. The first save waits for the test, the second recovers, and the third blocks until the mount scope closes. The finalizer counts actual cleanup.

```ts
import { strict as assert } from "node:assert"
import { Deferred, Effect } from "effect"
import { BrowserHost } from "effect/ui/html"
import { Editor, Msg, Save } from "./editor.js"

const container = document.createElement("div")
document.body.append(container)
let calls = 0
let released = 0
const waitFor = (test: () => boolean) => Effect.gen(function* () {
  while (!test()) yield* Effect.sleep("5 millis")
})
await Effect.runPromise(Effect.scoped(Effect.gen(function* () {
  const gate = yield* Deferred.make<void>()
  const testSave = Save.toLayer(({ text }) => Effect.gen(function* () {
    calls++
    if (calls === 1) {
      yield* Deferred.await(gate)
      return Msg.Failed({ reason: "Offline" })
    }
    if (calls === 2) return Msg.Saved({ text })
    return yield* Effect.never.pipe(Effect.ensuring(Effect.sync(() => { released++ })))
  }))
  const root = yield* BrowserHost.mountEffect(Editor, {}, container).pipe(Effect.provide(testSave))
  yield* waitFor(() => !!container.querySelector("input"))
  const input = container.querySelector("input")
  const button = container.querySelector("button")
  assert.ok(input && button)
  input.value = "a"
  input.dispatchEvent(new Event("input", { bubbles: true }))
  yield* waitFor(() => root.model()?.draft === "a")
  button.click()
  yield* waitFor(() => button.disabled && calls === 1)
  yield* Deferred.succeed(gate, undefined)
  yield* waitFor(() => !button.disabled && container.querySelector('[role="alert"]')?.textContent === "Offline")
  assert.equal(input.value, "a")
  button.click()
  yield* waitFor(() => root.model()?.saved === "a" && !button.disabled && !container.querySelector("[role=alert]"))
  assert.equal(container.querySelector('[role="alert"]'), null)
  button.click()
  yield* waitFor(() => button.disabled && calls === 3)
})).pipe(Effect.timeout("3 seconds")))
assert.equal(released, 1)
assert.equal(container.childElementCount, 0)
console.log("mounted save: pending, failure, recovery, cleanup passed")
```
