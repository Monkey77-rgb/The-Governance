# Cursor / Grok Build

Docs read: 2026-12-21. **Notes:** Cursor docs are now branded **Grok Build**. **No Composer-specific prompting guide was found** in the fetched official docs (only the Composer 2.5 model overview). Every effort level is the **vendor's suggested starting point**; never change the user's model or effort.

## Models and vendor's suggested starting effort
- **Grok 4.7** (first-party, 256k standard / 500k long context): For harder, longer multi-step agent sessions and stronger self-verification. Levels: `low`, `medium`, `high`, `xhigh`. Vendor's suggested starting point / named-model default: **`high`** (also default under Auto; fixed at `medium` on Plus / legacy Start plans).
- **Composer 2.5 (`composer-2.5`)** (200k context, default Fast variant): Everyday coding tuned for speed, cost, tool use, file edits, and terminal ops inside Grok Build. No model-specific prompting guide found.

## What to add
- **Plan before coding on complex tasks:** Toggle Plan Mode (`Shift+Tab`) to research, answer clarifying questions, and edit a Markdown plan (optionally saved in `.cursor/plans/`). If output drifts, revert and refine the plan rather than patching via follow-ups.
- **Let the agent search; `@`-mention known targets only:** Use `@` for exact files/folders, `@Terminals`, `@Chats`, `@Commit`, `@Branch`, or `@Browser`; skip manual tagging when unsure so instant grep and semantic search pull relevant files.
- **Short static rules (`.cursor/rules/*.mdc` or `AGENTS.md`):** Keep to build/test/typecheck commands, core patterns, and pointers to canonical files. Add rules only after repeated mistakes.
- **Skills (`SKILL.md`) and Custom Modes:** Put dynamic workflows in skills (loaded on demand via `/` or description). Use **Custom Mode** (`Option+Enter` / `Alt+Enter` on a `/` skill) to keep a playbook (e.g., review checklist, `/tdd`) active across long sessions.
- **Test-driven loops & visual debugging:** Write failing tests first (no implementation), confirm failure, then implement until tests pass without modifying tests. Paste screenshots or use the built-in browser for UI debugging.
- **Cloud Agents:** Configure environment setup, secrets (prefer OIDC over long-lived keys), egress allowlists, and local testability first; wrap noisy dev/build commands in small CLIs.
- **Context hygiene:** Check the context ring breakdown; start a new chat per logical unit of work or when focus drops, and reference prior chats with `@Chats`.

## What to remove from old prompts / rules
- **Entire style guides in rules:** Use a linter/formatter instead.
- **Obvious command lists and rare edge cases in rules:** Keep rules concise.
- **Copying file contents or old transcripts:** Reference canonical files or `@Chats` instead.
- **Tagging irrelevant files:** Extra `@` files dilute focus.

## Sources (2026-12-21)
- Cursor / Grok Build docs (fetched 2026-12-21): Prompting agents (`/build/agents-window/agent/prompting`), Rules (`/build/agents-window/rules`), Composer 2.5 (`/build/agents-window/models/composer-2-5`), Grok 4.7 (`/build/agents-window/help/models-and-usage/grok-4-7`), Cloud Agents Best Practices (`/build/agents-window/cloud-agent/best-practices`), and `cursor.com/blog/agent-best-practices`.
