# Portable agent doctrine

Portable operating doctrine for AI coding agents. Each top-level folder is a separate install
profile for one tool. Copy only the profile you need into your own project or home configuration:

| Folder | Tool | What it holds |
|---|---|---|
| `claude-code/` | Claude Code | `CLAUDE.md`, `.claude/rules/`, `.claude/skills/`, a cloud setup guide and an example personal setup script |
| `codex/` | Codex | `AGENTS.md` and `.agents/skills/` |
| `copilot/` | GitHub Copilot | `.github/copilot-instructions.md` and `.github/skills/` |
| `antigravity/` | Antigravity | `.agents/rules/`, `.agents/doctrine/` and `.agents/skills/` |
| `cursor/` | Cursor | `.cursor/rules/` and `.cursor/skills/` (native loading not yet verified) |

Every profile carries the same four parts: the shared kernel plus a tool adapter, a continuity
skill, the Smart Caveman concise-output skill, and the copy-ready prompt cards skill.

Do not merge the folders by copying them all into one root: some paths collide. See
`SINGLE-REPO-LAYOUT.md` for how to build a single combined profile.

Every path in these files is written in a generic form, such as `~/.claude` or `$CLAUDE_PROJECT_DIR/.claude`. Nothing here
grants permissions; each tool's own permission settings still apply.
