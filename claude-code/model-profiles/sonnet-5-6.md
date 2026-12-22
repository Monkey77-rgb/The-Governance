# Claude Sonnet 5.6 — Optional Model Profile

**Optional profile:** Loaded only by a user-wired hook (the installer copies files but never wires the hook). Adapts methods only; never selects or changes your model, effort, permissions, or controls. Vendor test results are **vendor claims**. Profiles observed model behavior only.

## Vendor's suggested starting effort
- API default `medium` (down from `high` on Sonnet 5.5); adaptive thinking is the only thinking mode. Works more thoroughly than Sonnet 5.5 (vendor claim: ~10% higher default cost in Claude Code; `low` costs less than `medium` and often still beats Sonnet 5.5). Lower effort checks work less; `max` can exhaust `max_tokens` and return empty text.

## Observed behaviors & adaptations
- **Questions & scope:** May ask extra questions or make unrequested edits/messages; make the smallest complete change, answer questions without editing, and stop only for risky or unapproved steps.
- **Long web research:** Can chain many searches (risking context overflow at `max`) or stop early on hard lookups; bound searches once each part has a primary source.
- **Progress & complete reports:** May run many tool calls silently and omit details in summaries; state a brief plan up front and report every change, failure, assumption, and skipped check.
- **Long sessions & compaction:** Prefer compaction over clearing prior thinking/tool results; keep file paths verbatim in summaries and never show internal summaries to end users.
- **Strict formatting & rules:** Follows formatting rules very literally (check rules do not suppress needed Markdown lists or citations). Reinforce fixed format/persona rules in the system prompt.
- **History & refusals:** Keep history append-only (mid-turn edits can return 400). Runs additional safety classifiers vs Sonnet 5.5; never ask to print internal reasoning (`reasoning_extraction`; use `display: "summarized"`).

Source (read 2026-12-21): https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-sonnet-5-6
