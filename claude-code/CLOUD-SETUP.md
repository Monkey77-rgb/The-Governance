# Claude Code cloud setup — staged guide

This directory is a repository layout for a future, separately authorized install:

```text
CLAUDE.md
.claude/rules/00-kernel.md
.claude/rules/01-claude-code.md
.claude/skills/session-continuity/SKILL.md
.claude/skills/smart-caveman/SKILL.md
.claude/skills/copy-ready-prompt-cards/SKILL.md
.claude/agents/<name>.md (if agents are supplied)
```

The root `CLAUDE.md` is the project entry. Claude Code discovers project rules under `.claude/rules/` and project skills under `.claude/skills/`. Cloud sessions use a fresh repository clone; user files from a local machine, including `~/.claude/CLAUDE.md` and personal skills, do not arrive automatically. Sources: https://code.claude.com/docs/en/memory , https://code.claude.com/docs/en/skills , https://code.claude.com/docs/en/cloud-environments .

If a separate owner-approved cloud setup needs personal instructions, adapt the staged `personal-setup.example.sh` into the cloud environment setup script. It contains a self-contained heredoc, exits 0 if `~/.claude/CLAUDE.md` already exists, and has no personal-file argument or uncommitted-file dependency. Replace the example text before any future use. It is not run by this stage. Source: https://code.claude.com/docs/en/cloud-environments#setup-scripts .

If future project hooks are approved, refer to scripts through `${CLAUDE_PROJECT_DIR}/.claude/hooks/<name>` in `.claude/settings.json`. This stage has no hook settings and activates no hooks. Claude Code project threads start without repository `.claude/settings.json` hooks or permission rules; do not rely on hooks in those threads. Other cloud sessions may load them according to the cloud-environment contract. Sources: https://code.claude.com/docs/en/hooks , https://code.claude.com/docs/en/cloud-environments , https://code.claude.com/docs/en/claude-projects#what-threads-pick-up-from-your-repositories .

After a future install, start a fresh Claude Code session in that repository and run `/context all`; check **Memory files** for the project instructions. Inspect skill discovery separately. Cloud sessions may also load skills enabled in claude.ai. Project threads can skip repository skills; check thread behavior before relying on them. Repository `.claude/agents/` provides custom subagents when present; this stage ships none. This stage does not establish cloud activation or a working copy button. Source: https://code.claude.com/docs/en/memory .
