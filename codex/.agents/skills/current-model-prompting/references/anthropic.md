# Anthropic — Current Claude Models

Docs read: 2026-12-21. Every effort level is the **vendor's suggested starting point**; never change the user's model or effort. Test results are **vendor claims**.

## Models & vendor's suggested starting effort
- **Claude Fable 5.2** (and verified-org **Mythos 5.2**): API default `high`; vendor suggests `high` (`medium` for interactive coding/chat, `low` for fast subagents; reserve `xhigh`/`max` for measured gains).
- **Claude Opus 5.5**: API default `medium` (Opus 5 was `high`); thinking always on (`thinking: {type: "disabled"}` returns 400). Vendor claim: `medium` matches/beats Opus 5 `high` on coding/knowledge evals.
- **Claude Sonnet 5.5**: API default `high`; vendor suggests `medium` for well-specified agentic coding and `medium`/`low` for latency-sensitive chat. Supports `thinking: {type: "between_tools"}` at `high` or below.
- **Claude Haiku 5.5**: API default `medium`; vendor suggests `low` for fast chat/short tools, `medium` for agentic coding, `high` for strict instruction following.

## What to add (only when observed)
- **Headroom & block types:** Thinking counts toward `max_tokens` (vendor suggests up to `128,000` for long coding turns); read blocks by `type`, not index 0.
- **Append-only history:** Apply system/tool edits in new chats; mid-turn prefix edits break preserved thinking (400 on Fable 5.2 / Haiku 5.5). Use per-message effort (beta) to preserve cache.
- **Early stopping (unattended / low–medium):** Name unwanted stop patterns (announcing next step without a tool call, unnecessary check-ins) while keeping confirmation for risky/destructive steps.
- **Verification (Sonnet 5.5 / Haiku 5.5 at low–medium):** Require a real test/build check before claiming done.
- **Mid-turn user messages (Sonnet 5.5 / Haiku 5.5):** Never put user text in `tool_result`; append as a user text block after `tool_result`, keeping harness notices in separate mid-conversation system messages.
- **Search freshness (Sonnet 5.5 / Haiku 5.5):** Pass today's date once at start and nudge search for time-sensitive facts.
- **Progress updates:** Between-tool notes arrive as progress-update `thinking` blocks (empty under default `display: "omitted"`); use `display: "updates"` (beta) or a prompt line.
- **Pasted untrusted text (Opus 5.5):** Wrap in `<pasted_content id="...">` tags and treat as data.

## What to remove from old prompts
- **Printing reasoning in the reply:** Triggers `reasoning_extraction` refusals across all four models; use `display: "summarized"`.
- **`budget_tokens` (extended thinking):** Returns 400 on Claude 4.7+ and Haiku 5.5; use adaptive thinking + effort.
- **"Think carefully" / "answer directly without deliberating":** Unneeded on Opus 5.5; ineffective at `medium`+ on Fable 5.2 / Haiku 5.5 (vendor claim).
- **Stale cautions & absolute "never" rules (Fable 5.2):** Delete outdated rules ("never retry"), state scope/reason, and trim "delegate" lines if subagents over-spawn.
- **Large printed token budgets (Fable 5.2):** Vendor claim: removing them cut cost with equal quality.
- **Codebase-ownership line for minimal diffs (Fable 5.2):** Omit "you own this codebase" unless refactors are wanted (vendor claim: +70-80% tokens).

## Sources (2026-12-21)
- `platform.claude.com/docs/en/build-with-claude/prompt-engineering/`: `claude-prompting-best-practices`, `prompting-claude-fable-5-2`, `prompting-claude-opus-5-5`, `prompting-claude-sonnet-5-5`, `prompting-claude-haiku-5-5`.
