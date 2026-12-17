# Repo layout — one source of truth across harnesses

Step 5 of `${CLAUDE_PLUGIN_ROOT}/skills/setup/SKILL.md`.

Every harness — Claude Code, Codex, and Antigravity — runs locally and in fresh cloud sandboxes with no machine-local wiring. Setup writes one committed layout regardless of which harness ran it, so any harness can pick up the repo next without breaking the others or churning the diff.

## Canonical committed files

```text
<repo>/
├── AGENTS.md                       # repo guide + 1-line pointer to .agents/rules/kru.md
├── .agents/
│   ├── rules/kru.md                # Kru sheet (seats, skills, MCP names, gates, stamp)
│   └── skills/<name>/SKILL.md      # repo skills (including setup's verify skill)
├── .claude/
│   ├── CLAUDE.md                   # entry pointer: @../AGENTS.md + @../.agents/rules/kru.md
│   └── skills -> ../.agents/skills # relative symlink (when .agents/skills/ exists)
└── .codex/config.toml              # optional — omitted unless a trigger below holds
```

- **`.agents/rules/kru.md`** holds the Kru sheet (`sheet.md`). Keep it harness-neutral: list required MCP server names and why, never harness CLI commands (`claude mcp list`, `codex mcp list`, `mcp_config.json`) or machine-local scopes.
- **`.agents/skills/<name>/SKILL.md`** holds every repo-local skill (`verify` included).
- **`AGENTS.md`** carries repo-authored rules and the fixed pointer line from `sheet.md` → *Fixed wording* (`Read .agents/rules/kru.md for Kru seats, skills, MCPs, and verify gates.`). Codex auto-loads `AGENTS.md` and `.agents/skills/` but not `.agents/rules/`, so that line gives Codex the sheet on fresh cloud clones.
- **`.claude/CLAUDE.md`** holds only entry imports: `@../AGENTS.md` (when root `AGENTS.md` exists) and `@../.agents/rules/kru.md`.
- **`.claude/skills`** is a relative symlink to `../.agents/skills` whenever `.agents/skills/` exists, so Claude Code loads the same repo skills without duplicating files.
- **`.codex/config.toml`** is **optional and omitted by default**. Commit it only when the repo actually needs a Codex project override:
  - `project_doc_max_bytes = 65536` when combined `AGENTS.md` docs along a path exceed Codex's 32 KiB default.
  - `project_doc_fallback_filenames = ["CLAUDE.md"]` when nested member `CLAUDE.md` files exist that are not `AGENTS.md`.
- **No plugins or local settings in VCS.** Keep `.agents/plugins.json`, `.claude/settings.local.json`, MCP secrets, and user/workspace harness configs out of version control.

## The 24,000-byte per-file cap

Antigravity truncates any rule file or skill body past **24,000 bytes** silently. Every harness running setup checks `.agents/rules/*.md`, `AGENTS.md`, and every `.agents/skills/*/SKILL.md` against 24,000 bytes. Trim over-cap files during step 3 (within step 5's human-rule bound) or report each remaining over-cap path and its byte size in step 6.

## The three setup scenarios

1. **Fresh repo (no Kru stamp anywhere):** write `.agents/rules/kru.md`, create `.agents/skills/verify/SKILL.md` (when `verify` is derived and absent), add the pointer line to root `AGENTS.md` (creating it if absent), write thin `.claude/CLAUDE.md` (`@../AGENTS.md` and `@../.agents/rules/kru.md`), and symlink `.claude/skills` to `../.agents/skills` when `.agents/skills/` exists.
2. **Already migrated repo (stamp in `.agents/rules/kru.md`, thin `.claude/CLAUDE.md`):** update `.agents/rules/kru.md` (and `.agents/skills/verify/SKILL.md` if still setup-owned) in place; leave `AGENTS.md` and `.claude/CLAUDE.md` untouched, creating the `.claude/skills` symlink to `../.agents/skills` if `.agents/skills/` was newly added.
3. **Legacy repo (stamp or repo notes in `.claude/CLAUDE.md`, or real files in `.claude/skills/`):** migrate losslessly regardless of which harness runs setup:
   - Write the derived Kru sheet into `.agents/rules/kru.md`.
   - Move any non-Kru repo-authored rules (such as `## Design system` or product conventions) from `.claude/CLAUDE.md` into `AGENTS.md`, merging cleanly if `AGENTS.md` already exists and never dropping a human-authored rule without returning one question per step 5.
   - Ensure `AGENTS.md` carries the one-line pointer to `.agents/rules/kru.md`.
   - Replace `.claude/CLAUDE.md` with the thin `@../AGENTS.md` and `@../.agents/rules/kru.md` imports.
   - Move real skill directories from `.claude/skills/*` into `.agents/skills/*` and replace `.claude/skills` with a relative symlink to `../.agents/skills`.
   - Apply the 24,000-byte cap check and optional `.codex/config.toml` check above.
