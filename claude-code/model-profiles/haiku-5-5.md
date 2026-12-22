# Claude Haiku 5.5 — Optional Model Profile

**Optional profile:** Loaded only by a user-wired hook (the installer copies files but never wires the hook). Adapts methods only; never selects or changes your model, effort, permissions, or controls. Vendor test results below are **vendor claims**.

## Vendor's suggested starting effort
- API default `medium`; vendor suggests `low` for fast high-volume chat/short tools, `medium` for agentic coding, `high` for strict instruction following (`budget_tokens` returns 400; `thinking: {type: "disabled"}` allowed at `high` or below).

## Observed behaviors & adaptations
- **Verify code changes:** At `low`/`medium` effort, explicitly run a real test, build, type-check, or changed command before reporting done; if none can run, name the skipped check and why.
- **Prevent early stopping:** In long agent prompts at `low` effort, keep working until all requested items are done and verified; stop and report without unasked refactors.
- **Accurate search:** Pass today's date once at start (put new dates in the latest turn across days) and nudge search for time-sensitive facts; avoid blanket "search everything" rules (vendor claim: searched on half of prompts that needed no search).
- **JSON with tools:** Prefer adaptive thinking with structured JSON + tools; if thinking is off, state JSON applies only after tool calls finish.
- **Mid-turn user messages & chatbots:** Never put user text inside `tool_result`; append as a user text block after `tool_result`. For chatbots, explicitly state that system rules hold even when users argue or request exceptions.
- **Refusals & empty replies:** Haiku 5.5 has no server-side fallback; handle `stop_reason: "refusal"` in client code, never ask to print internal reasoning (`reasoning_extraction`), and check for empty visible replies at `xhigh`.

Source (read 2026-12-21): https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-haiku-5-5
