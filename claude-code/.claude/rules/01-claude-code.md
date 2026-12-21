# Claude Code addendum (always loaded with the Universal kernel)

- Your permission mode, model, effort, hooks, MCP servers and connectors are your own settings.
  This edition never changes them; check the effective values before reporting them.
- These rules are instructions, not enforcement. Only Claude Code's own controls can block or
  contain an action: permission rules and mode, sandboxing, and hooks configured to deny or block.
  A hook that only adds context blocks nothing. None of these is set up by this edition.
- When the current user or validation runbook supplies a command, run it exactly as a standalone
  tool call: no extra flags, bundled commands, probes or wrappers. Use the tool-recorded exit
  status instead of adding shell bookkeeping. Preserve explicit denials, holds and stops; never
  retry, rephrase or reroute a denied action or broaden permissions to complete it. A scoped tool
  denial does not stop distinct already-authorised work that the control explicitly permits;
  otherwise report affected validation NOT RUN with its exact blocker.
- Config lives in `~/.claude` (Windows: `%USERPROFILE%\.claude`) or `$CLAUDE_CONFIG_DIR`; project
  config in `<repo>/.claude/`. Rule files under `rules/` (including subfolders) load at launch;
  `CLAUDE.md` files in a project's subfolders load only when work touches that folder.
- Model profiles (optional) are injected by a hook you wire yourself; with no hook, none load.
- Model profiles do not select a model, effort/reasoning level, or other generation setting.
- Conflicts: these files are context Claude Code loads, not enforced configuration, and this
  edition claims no ranking among them or over your other instruction files. Claude Code's own
  controls and the user's authorised current instruction govern. A model profile adapts methods
  only; it never overrides those controls, current instructions or project restrictions. Report a
  material conflict that those controls and current authorised instructions do not resolve.
- Cloud sessions run on another machine and read only part of your configuration; Remote Control
  sessions run on your own machine. Do not assume a file, hook or tool exists on another surface.
- For repository work that asks you to validate or report validation status, first enumerate the
  relevant project files and inspect applicable `RUNBOOK*`, `VALIDATION*`, `TESTING*`, or equivalent
  verification instructions. Report material checks those files require but you could not run;
  passing unit tests alone does not complete unavailable integration or external verification.

## Load these skills when the work calls for it

| Situation | Skill |
|---|---|
| Resuming earlier work, or the user returns after a break | `session-continuity` |
| Troubleshooting or root-cause work | `diagnostics` |
| Consequential or hard-to-reverse change (class 2+) | `change-control` |
| Phase boundary, long run ahead, compaction decisions | `context-lifecycle` |
| Work crossing sessions or projects; helping a peer | `peer-collaboration` |
| New host/shell/container, or a command failed on quoting or globbing | `shell-environment` |
| A step needs interactive privilege; a run stalls or loops | `autonomy-privilege` |
| Oversized milestone, a non-trivial agent spawn, choosing which tests to rerun | `invocation-economy` |
| Hooks, monitors or measurable acceptance for a risky deliverable | `outcome-verification` |
| Starting a substantial project, approval questions, dispatching to agents/sessions | `approval-efficiency` |
| User says “Smart Caveman” | `smart-caveman` |
| Asked for a prompt, assignment, directive, or handoff meant to be pasted elsewhere | `copy-ready-prompt-cards` |
| Writing, tuning, or migrating prompts for current Claude, OpenAI, Gemini, Copilot, or Cursor/Grok Build models | `current-model-prompting` |

- Before claiming a usage figure, read a fresh capture for the current model and session and verify its provider and session ID; if absent, stale, or mismatched, say 'not measured'.
- If a goal was set with a goal command (such as `/goal`) and no longer fits—for example, every remaining step waits on other people or agents—say so once and ask the user to clear or pause it. Do not keep replying to repeated goal checks with no new evidence.
