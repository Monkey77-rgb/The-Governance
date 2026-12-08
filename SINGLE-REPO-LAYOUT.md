# Single-repo layout and collision resolution

The top-level model directories (`claude-code/`, `codex/`, `copilot/`, `antigravity/`, `cursor/`) are **alternative install profiles**, not folders to concatenate. Do not merge them blindly: Codex and Antigravity share `.agents/skills/`; Copilot also reads `.agents/skills/`, `.claude/skills/`, and root `AGENTS.md`.

For one repository used by multiple tools:
1. Place the exact R16 kernel once in each tool's native always-loaded entry (`claude-code/.claude/rules/00-kernel.md`, `codex/AGENTS.md`, `copilot/.github/copilot-instructions.md`, `antigravity/.agents/rules/universal-doctrine.md`, `cursor/.cursor/rules/universal-doctrine.mdc`).
2. Keep `smart-caveman/SKILL.md` (v3, starts off until the user says "Smart Caveman") and `copy-ready-prompt-cards/SKILL.md` (used whenever asked for a prompt to paste elsewhere) byte-identical across `.claude/skills/`, `.agents/skills/`, `.github/skills/`, and `.cursor/skills/`.
3. Keep distinct continuity skill names: `session-continuity` (Claude Code), `doctrine-continuity` (Codex, Copilot, and Cursor), and `universal-doctrine-antigravity-continuity` (Antigravity).
5. The nine procedure skills (`diagnostics`, `change-control`, `context-lifecycle`, `peer-collaboration`, `shell-environment`, `autonomy-privilege`, `invocation-economy`, `outcome-verification`, `approval-efficiency`) ship as tool-neutral ports in `codex/.agents/skills/`, `copilot/.github/skills/`, `antigravity/.agents/skills/`, and `cursor/.cursor/skills/`, byte-identical across those four (Claude-only mechanics marked **tool-specific**). Claude Code keeps its own native versions under `claude-code/.claude/skills/`, which are NOT byte-identical to the ports and must not be overwritten by them.
4. Optional status-bar scripts (e.g. `claude-code/statusline/statusbar.sh`) are opt-in and not installed by `install.sh`.
