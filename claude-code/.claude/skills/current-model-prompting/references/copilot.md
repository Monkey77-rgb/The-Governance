# GitHub Copilot & Microsoft 365 Copilot

Docs read: 2026-12-21. These guides do not prescribe a single model or effort setting; follow the user's selected model and surface.

## Surfaces covered
- **GitHub Copilot**: IDE (VS Code, Visual Studio, JetBrains, Eclipse, Xcode), Copilot CLI, Copilot app, GitHub web, and **Copilot cloud agent** (async task/PR agent).
- **Microsoft 365 Copilot**: Office apps (Word, etc., Microsoft365.com).

## What to add
- **General-to-specific order (GitHub Copilot):** State the broad goal first, then specific requirements; place top requirements at the beginning and end (Copilot weights both ends more heavily).
- **Examples and tests:** Give concrete input/output examples, or ask Copilot to write unit tests first and then implement the code to satisfy them.
- **Break down complex tasks:** Split large jobs into small sequential steps.
- **Surface-specific context:**
  - *IDE completions:* Open relevant files; close irrelevant ones.
  - *IDE / web chat:* Highlight code, attach `@` context (files, issues, PRs, repos), or use slash commands (`/fix`, `/tests`).
  - *Copilot CLI:* Attach `@path` and `#number`; rewind with `/undo` or `/rewind`.
  - *Cloud agent:* Write the issue like a prompt—clear problem, acceptance criteria (e.g., unit tests), and relevant files (semantic code search also helps). Research, plan, and iterate on a branch before opening a PR; batch PR review comments ("Start a review") instead of single `@copilot` comments.
- **Repo custom instructions:** Put build, test, lint, and coding standards in `/.github/copilot-instructions.md`, path-specific `/.github/instructions/**/*.instructions.md` (`applyTo` globs), `**/AGENTS.md`, `/CLAUDE.md`, or `/GEMINI.md`, plus custom agent profiles and MCP servers where needed.
- **Microsoft 365 Copilot:** Include goal, context, response format, and specific files/emails; put specific sources/instructions at the end (M365 notes later parts are emphasized more); prefer positive ("to do" / if-then) instructions over negative ones.
- **Review and verify:** Validate generated output like a colleague's work.

## What to remove from old prompts
- **Ambiguous references and unnamed libraries:** Replace "what does this do?" with the exact function/file name; set imports or explain uncommon libraries.
- **Meta-instructions:** Write "Return the result as JSON" instead of "Remember to always return JSON."
- **Stale history and unrelated tabs:** Start a fresh session for a new task (or `/undo`/`/rewind` in CLI) and close irrelevant IDE files.
- **Poorly suited cloud-agent tasks:** Keep broad cross-repo refactors, production-critical/security/PII/auth incidents, ambiguous open-ended tasks, and learning tasks interactive.

## Sources (2026-12-21)
- https://docs.github.com/en/copilot/using-github-copilot/copilot-chat/prompt-engineering-for-copilot-chat
- https://docs.github.com/en/copilot/using-github-copilot/coding-agent/best-practices-for-using-copilot-to-work-on-tasks
- https://support.microsoft.com/en-us/topic/get-better-copilot-responses-with-great-prompting (updated Feb 2026)
