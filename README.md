# Universal Doctrine (R16) — Setup Guide

Ready-to-copy instruction files and shared skills for Claude Code, Codex, GitHub Copilot, Antigravity, Cursor, cloud sessions, and phone/web chat:
- **Adapter + R16 Kernel**: rules for evidence, safety, scope, and permissions.
- **Continuity skill**: resume and handoff notes.
- **Procedure skills** (all tools): `diagnostics`, `change-control`, `context-lifecycle`, `peer-collaboration`, `shell-environment`, `autonomy-privilege`, `invocation-economy`, `outcome-verification`, `approval-efficiency`. Claude Code ships the native versions (routing table in `01-claude-code.md`); Codex, Copilot, Antigravity and Cursor ship tool-neutral ports of the same nine, byte-identical across those four, with Claude-only mechanics (hooks, slash commands, permission modes, sub-agents, instruction-file names) marked **tool-specific**. They load on demand by their `description`.
- **Smart Caveman (v3)**: starts when you say `Smart Caveman`, stays on until `Smart Caveman off`, starts off in every new chat.
- **Copy-ready prompt cards (UCPF-01)**: default whenever you ask for a prompt, assignment, directive, or handoff to paste elsewhere.
- **Current-model prompting (`current-model-prompting`)**: on-demand skill (all five tools) with shared prompting rules and per-vendor references (`anthropic`, `openai`, `google`, `copilot`, `cursor`) grounded in official vendor docs; never selects or changes your model or effort setting.

These files are instructions only; they do not change permission modes, sandboxes, models, or billing. Optional Claude model profiles in `claude-code/model-profiles/` load only via a hook you wire yourself: the installer copies the loader (`.claude/hooks/model-profile-loader.sh`) but never enables it. An optional Claude Code status bar is in `claude-code/statusline/README.md` (not installed by default).

**Installer (`install.sh`):** never creates or removes your project folder, never overwrites or moves your files, names every conflict so you can merge it yourself, safely resumes if interrupted, and on `remove` deletes only byte-identical files and then-empty package folders. Use `--user` instead of `<project>` for official user-wide home folders.

## Pick your tool

### 1. Claude Code
- Check: `sh install.sh check claude-code "/path/to/project"` (or `--user` for `~/.claude/`)
- Install: `sh install.sh install claude-code "/path/to/project"` (remove: `sh install.sh remove claude-code "/path/to/project"`)
- Verify: start a new Claude Code session in the project and run `/context all` to see `CLAUDE.md` and `.claude/rules/`.
- By hand: copy `claude-code/CLAUDE.md` and `claude-code/.claude/` into your project only if you have no files of those names.

### 2. Codex
- Check: `sh install.sh check codex "/path/to/project"` (or `--user` for `~/.codex/AGENTS.md` and `~/.agents/skills/`; `.agents/skills/` confirmed in official Codex skills docs)
- Install: `sh install.sh install codex "/path/to/project"` (remove: `sh install.sh remove codex "/path/to/project"`)
- Verify: start a new Codex session in the project and confirm `AGENTS.md` and `.agents/skills/` are loaded.
- By hand: copy `codex/AGENTS.md` and `codex/.agents/` into your project only if you have no files of those names.

### 3. GitHub Copilot
- Check: `sh install.sh check copilot "/path/to/project"` (or `--user` for `~/.copilot/skills/`; `.github/skills/`, `.claude/skills/`, `.agents/skills/`, `~/.copilot/skills/` confirmed in official GitHub Docs)
- Install: `sh install.sh install copilot "/path/to/project"` (remove: `sh install.sh remove copilot "/path/to/project"`)
- Verify: open a new Copilot chat in the repository and check that `.github/copilot-instructions.md` is active.
- By hand: copy `copilot/.github/` into your project only if you have no files of those names.

### 4. Antigravity
- Check: `sh install.sh check antigravity "/path/to/project"` (note: `.agents/skills/` is **confirmed in official Antigravity docs** — workspace skills load from `<workspace-root>/.agents/skills/<skill>/SKILL.md`, read up each parent folder to the repo root; `.agents/rules/` remains unconfirmed on opened official pages; no `--user` mode)
- Install: `sh install.sh install antigravity "/path/to/project"` (remove: `sh install.sh remove antigravity "/path/to/project"`)
- Verify: start a new Antigravity session in the workspace and check that `.agents/rules/universal-doctrine.md` is loaded.
- By hand: copy `antigravity/.agents/` into your project only if you have no files of those names.

### 5. Cursor
- Check: `sh install.sh check cursor "/path/to/project"` (no `--user` mode)
- Install: `sh install.sh install cursor "/path/to/project"` (uninstall: `sh install.sh remove cursor "/path/to/project"`)
- Verify: open the project in Cursor and confirm `.cursor/rules/universal-doctrine.mdc` is loaded. Skills under `.cursor/skills/<name>/SKILL.md` are **documented-only**: Cursor 2.3.x is observed in-product to create/read them and community guides document it (2026-12), but this is not yet confirmed on an official cursor.com docs page — verify in your installed version.
- By hand: copy `cursor/.cursor/` into your project only if you have no files of those names.

### Local and cloud models in your own program

Short texts for a model that no program above runs, for example a local model behind a small tool. No installer: read [`local-models/README.md`](local-models/README.md) and load the texts by their SHA-256. Draft; not yet tested with a real model.

### 6. Uninstall
Run `sh install.sh remove <tool> "/path/to/project"` (or `--user` for user-wide installs). Only files byte-identical to this repository and their then-empty package directories are removed; any file you edited is kept and reported.

### 7. Windows
Run `sh install.sh ...` in WSL or Git Bash, or copy the listed files by hand if you have none of those names. (Not run on Windows in this test environment.)

### 8. Cloud sessions, Phone, and Web Chat
- **Claude Code Web / Cloud**: commit `claude-code/CLAUDE.md`, `claude-code/.claude/rules/`, and `claude-code/.claude/skills/` to your repo root. See `claude-code/CLOUD-SETUP.md` and `claude-code/personal-setup.example.sh`.
- **Phone / Web Chat**: upload `smart-caveman/SKILL.md` and `copy-ready-prompt-cards/SKILL.md` in custom skills (for Claude: `claude.ai/customize/skills`, **unconfirmed on opened official web pages**), or paste `00-kernel.md` into Project instructions.
