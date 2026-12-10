# The acceptance package — what Step 5 returns

Step 5 of `${CLAUDE_PLUGIN_ROOT}/skills/lead/SKILL.md`. A slice that finished Step 4 (and 4.5 when it committed) returns one package to the caller; the rule that you never declare the work accepted stays in `SKILL.md`.

The package contains:

1. **Acceptance criteria** — the behavior list from your grill or `brief.md`'s `Done when`, each item marked with **builder evidence** (test name, command output or CI run link, in the PR description — never a committed file, `skills/local-browser/SKILL.md` → *Proof images are never committed*) when a user could not verify it from the product alone, or marked **unproven** when only product use can confirm it.
2. **Links and status** — the PR URL (or branch name when no PR yet), **preview URL(s)** when they exist, and current CI status for the revision you are handing off.
3. **PM acceptance checks** — what the PM verifies by **using the product** (preview URL and running app): **rendered screens** against the approved mockups and `${CLAUDE_PLUGIN_ROOT}/references/design-spec.md` (including 1440 and 375 and states the mockups omit); **accessibility a user hits** in the live UI (keyboard, focus, targets, labels — contrast ships as authored); **multi-screen flows** to walk; and **running the app** to see it behave. Optional: name `skills/visual-review/SKILL.md`, `skills/accessibility-review/SKILL.md`, or `skills/ux-review/SKILL.md` if the PM wants the team to run those passes explicitly — the lead does not dispatch them by default.
4. **Known gaps** — named gaps, held product calls, in-build review findings the PM chose to defer, and anything a seat flagged that still needs a PM decision.
