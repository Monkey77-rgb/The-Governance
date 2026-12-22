# Claude Sonnet 5.5 — Optional Model Profile

**Optional profile:** Loaded only by a user-wired hook (the installer copies files but never wires the hook). Adapts methods only; never selects or changes your model, effort, permissions, or controls. Vendor test results below are **vendor claims**.

## Vendor's suggested starting effort
- API default `high`; vendor suggests `medium` for well-specified agentic coding and `medium`/`low` for latency-sensitive chat. Supports `thinking: {type: "between_tools"}` at `high` or below (400 at `xhigh`/`max`).

## Observed behaviors & adaptations
- **Initiative & scope:** At `low`/`medium`, keep working until requested items are done and verified without unnecessary check-ins. When done and checked, stop and report—do not add unrequested files/docs/refactors or self-started reviewer subagent rounds (vendor claim: scoping at `max` cut session cost ~1/3 with equal quality). On open-ended requests ("ideas"/"plan"), give options and stop before building.
- **Coding verification:** Especially at `low` effort, run a real test, type-check, build, or command exercising the change before claiming done; if none can run, state which check was skipped and why.
- **Search & current facts:** Remove prompts that discourage tool use; search for facts that may have changed since training rather than answering from memory.
- **JSON & structured outputs:** Use adaptive thinking (not `between_tools`) for reasoning tasks returning JSON; treat `stop_reason: "max_tokens"` as failed.
- **Mid-turn user messages:** Never put user text inside `tool_result`; append as a user text block after `tool_result`, keeping harness notices in separate mid-conversation system messages.
- **Tool calls & refusals:** Handle tool-name case mismatches gracefully; remove prompts asking to print internal reasoning (`reasoning_extraction`).

Source (read 2026-12-21): https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-sonnet-5-5
