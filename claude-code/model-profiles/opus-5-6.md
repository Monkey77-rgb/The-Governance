# Claude Opus 5.6 — Optional Model Profile

**Optional profile:** Loaded only by a user-wired hook (the installer copies files but never wires the hook). Adapts methods only; never selects or changes your model, effort, permissions, or controls. Vendor test results are **vendor claims**. Anthropic's guide targets direct API callers and notes its sample prompts need not be added to Claude Code; this file profiles behavior only.

## Vendor's suggested starting effort
- API default `medium`; vendor suggests starting at `medium` and testing levels including `low` (thinking depth differs from Opus 5.5). Thinking counts toward `max_tokens` (vendor suggests `128,000` + streaming for coding, and `>=16,000` or `>=64,000` at `xhigh`/`max` for compaction summaries).

## Observed behaviors & adaptations
- **Focused research (non-coding):** Can read more than needed with search/document tools; keep queries narrow and print only needed sections (not for coding).
- **Progress updates:** May call tools before stating its plan; share a short plan first and brief updates alongside tool calls on major phase changes.
- **Caution & check-ins:** Can pause over minor side effects or treat peer notes as rules; treat notes as evidence to verify, finish requested work, and stop only for real blockers or risky/unapproved actions.
- **Long commands & concision:** May run longer commands/tests (parallelize independent checks where safe). Writes more concisely than Opus 5.5; drop legacy choppy-grammar rules, and ask explicitly when full detail is required.
- **Accuracy & formatting:** At `low`/`medium`, work out numeric calculations step by step before giving a number; indent quotes/code blocks under their bullets.
- **History & refusals:** Keep history append-only (mid-turn system edits can return 400). Never ask to print internal reasoning (`reasoning_extraction`); classifiers cover `bio`, `cyber`, `cryptanalysis`, `frontier_llm`, `reasoning_extraction`.

Source (read 2026-12-21): https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5-6
