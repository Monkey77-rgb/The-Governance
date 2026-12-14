# Profile: Instructions Only (`cap-instructions-only.md`)

Use when the chat surface supports persistent system/project instructions (e.g., Custom Instructions, API `system`/`system_instruction` slot) but has **no** attached file store or retrieval tool.

1. **Always loaded:** Canonical R16 kernel (`claude-code/.claude/rules/00-kernel.md`) + `universal-chat/BOOTSTRAP.md` (assembled mechanically at package time, never hand-forked).
2. **On-demand skills:** Because skill files are not attached, rely on the compact rules in `BOOTSTRAP.md` (Smart Caveman v3, UCPF-01, UCSC-01 precedence/fallback, degraded fallback). If a task needs full detail from a specific skill in `REGISTRY.yaml`, ask the user to paste that skill file rather than inventing its clauses.
3. **Degraded defaults:** Assume no live context `%` telemetry (`context_pct: UNKNOWN`), no interactive copy-button cards (one fenced block per prompt), and no local repo verification (`UNVERIFIED`) unless the user or caller explicitly supplies them.
4. **API note:** For Gemini API stateful Interactions chains (`previous_interaction_id`), persistence of top-level `system_instruction` is `U (UNKNOWN)` due to conflicting official docs; verify target API version behavior live before relying on it.
