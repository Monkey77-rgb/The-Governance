# Single-repo layout and collision resolution

The top-level model directories (`claude-code/`, `codex/`, `copilot/`, `antigravity/`, `cursor/`) are **alternative install profiles**, not folders to concatenate. Do not merge them blindly: Codex and Antigravity share `.agents/skills/`; Copilot also reads `.agents/skills/`, `.claude/skills/`, and root `AGENTS.md`.

For one repository used by multiple tools:
1. Place the exact R14 kernel once in each tool's native always-loaded entry (`claude-code/.claude/rules/00-kernel.md`, `codex/AGENTS.md`, `copilot/.github/copilot-instructions.md`, `antigravity/.agents/rules/universal-doctrine.md`, `cursor/.cursor/rules/universal-doctrine.mdc`).
2. Keep `smart-caveman/SKILL.md` (v3, starts off until the user says "Smart Caveman") and `copy-ready-prompt-cards/SKILL.md` (used whenever asked for a prompt to paste elsewhere) byte-identical across `.claude/skills/`, `.agents/skills/`, `.github/skills/`, and `.cursor/skills/`.
3. Keep distinct continuity skill names: `session-continuity` (Claude Code), `doctrine-continuity` (Codex, Copilot, and Cursor), and `universal-doctrine-antigravity-continuity` (Antigravity).
4. Optional status-bar scripts (e.g. `claude-code/statusline/statusbar.sh`) are opt-in and not installed by `install.sh`.
