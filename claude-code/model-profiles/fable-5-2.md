# Claude Fable 5.2 — Optional Model Profile

**Optional profile:** Loaded only by a user-wired hook (the installer copies files but never wires the hook). Adapts methods only; never selects or changes your model, effort, permissions, or controls. Vendor test results below are **vendor claims**.

## Vendor's suggested starting effort
- API default `high`; vendor suggests `high` for hard coding/research/unattended runs, `medium` for interactive coding/chat, `low` for fast subagents; reserve `xhigh`/`max` for measured gains.

## Observed behaviors & adaptations
- **Avoid early stops (especially at `low`/`medium`):** Proceed through ordinary obstacles (timeouts, failing tools, locked files) by diagnosing and retrying within scope; stop only when user input is required, a deliberate guardrail blocks progress, or a risky/destructive action needs confirmation.
- **Keep caution from piling up:** Delete stale notes ("never retry") from memory/rules; rewrite absolute "never" lines with scope and reason; be explicit about which routine steps need no approval.
- **Minimal diffs vs ownership:** Do not assume codebase ownership unless asked; vendor claim: ownership prompts raised output tokens ~70–80% and triggered unasked refactors even alongside scope limits.
- **Subagents:** Delegate only when parallel work justifies the added token cost; review standing "delegate" instructions if subagents over-spawn (especially at `xhigh`/`max`).
- **Clear standalone reports:** Write final summaries for a low-context reader—key points first, plain full sentences, no undefined abbreviations.
- **History & refusals:** Keep conversation history append-only (mid-turn prefix edits can trigger 400 on preserved thinking). Never ask to print internal reasoning (`reasoning_extraction` refusal); use `display: "summarized"`.

Source (read 2026-12-21): https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5-2
