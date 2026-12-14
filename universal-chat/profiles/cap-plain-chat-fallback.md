# Profile: Plain Chat Fallback (`cap-plain-chat-fallback.md`)

Use in stateless or ad-hoc chat sessions with **no** persistent instructions, **no** file store, and **no** local tools.

1. **Bootstrap:** Paste `universal-chat/BOOTSTRAP.md` at the start of the conversation (or paste the canonical kernel `claude-code/.claude/rules/00-kernel.md` + `BOOTSTRAP.md` when full kernel detail is required).
2. **Strict degraded mode:** Apply every row of `universal-chat/contracts/degraded-fallback.md`:
   - `context_pct: UNKNOWN (no surface telemetry)` unless real `%` is supplied.
   - One fenced code block per prompt for UCPF-01; never claim `"Copied"`.
   - Mark all uninspected external/host/repo state `UNVERIFIED (no local tool)`.
   - Never send private details to external web search; never weaken privacy when ZDR is unavailable.
   - State clearly that instructions are governance guidance only, not technical enforcement.
