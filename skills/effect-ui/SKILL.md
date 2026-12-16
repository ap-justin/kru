---
name: effect-ui
description: "Effect UI on Effect v4. Use for effect/ui imports, component state, Commands, pending work and Story or mounted tests. Use effect-v4 alone for a headless operation."
user-invocable: false
---

Reproduced on **`effect@4.2.1`** (npm `latest`, 2026-12-16) with Node 24, TypeScript 7.0.2 and jsdom 29.1.1. Re-verify after a minor bump. These exports are experimental.

## Put the command where its answer belongs

Find the component that will still exist when the answer arrives. An optimistic delete can remove the row that issued it. Let the surviving list issue the delete and handle recovery. Use the [command lifetime rules](https://github.com/Effect-TS/effect/blob/effect@4.2.1/ai-docs/src/90_ui/01_basics/40_command-results.ts) and `effect-v4` for the operation itself.

Keep `update` pure. Capture the submitted value in the command arguments. Map the outcome to a message, store a successful snapshot separately from the current draft and keep the draft on failure. Clear the stale error on resubmission. Derive pending from `h.isRunning` when one save is allowed. If saves overlap, identify which result still owns the saved state.

## Reproduce an edit during a save

Check the installed subpaths with strict types and `exactOptionalPropertyTypes`. The [editor test](editor.md) uses `Command` and `UiSchema` from `effect/ui`, `Html` from `effect/ui/html` and `Story` from `effect/ui/testing`.

1. Assert the exact issued command, including its snapshot. Before sending a second edit, call `keepPending` on that command. A Story rejects the next send with unacknowledged work even after `expectExact`. Resolving first removes the race the test was meant to exercise.
2. Resolve the earlier snapshot. Verify both the saved value and the newer draft. A Story supplies the answer itself, so it cannot establish that the service ran.
3. [Mount the editor](mounted.md) with `BrowserHost` and a controllable `Save.toLayer`. Check the actual disabled button, failure, retry and unmount during a blocked save. Wait for the rendered alert to disappear as well as the model to update. The model can advance before the DOM flush.

Choose the [test level](https://github.com/Effect-TS/effect/blob/effect@4.2.1/ai-docs/src/90_ui/10_testing/LLMS.md) by what could break. For event wiring with simulated results, `HtmlScene` from `effect/ui/html/testing` exercises the view.
