# Universal Chat Adapter (`universal-chat/`) — R16 Governance

Model-neutral Universal Chat adapter for R16 Governance across ChatGPT, Claude Chat, Gemini, Local Chat UIs, and Raw API Chat.

- **Single kernel, zero kernel duplication:** This adapter references the single canonical R16 kernel at `claude-code/.claude/rules/00-kernel.md` (pinned at `96ce8d5620ef35ef38aad55cf35ddecc6d10ae30`) rather than maintaining another hand-edited copy.
- **Existing adapters untouched:** `claude-code/`, `codex/`, `copilot/`, `antigravity/`, and `cursor/` remain separate, byte-stable, and independent.
- **Honest enforcement boundary:** These files are **instruction-level governance guidance only**. Presence of a kernel or skill prompt in a chat session does **not** establish OS sandboxing, permission enforcement, secret blocking, or context telemetry.
- **Core values:** Existing adapters — **Quality, Security, Integrity, Privacy**. New chat adapter — **Quality, Security, Privacy, Optimized, Integrity, Modularity**.

## Layout

- `BOOTSTRAP.md` — Compact always-loaded bootstrap pointer (~45 lines) referencing the canonical kernel, `REGISTRY.yaml`, UCSC-01 chat-surface precedence, Smart Caveman v3, UCPF-01, and degraded fallback.
- `REGISTRY.yaml` — Canonical 12-skill registry and non-destructive alias map (`session-continuity`, `doctrine-continuity`, `universal-doctrine-antigravity-continuity`, `doctrine-diagnostics`, `doctrine-governance`, `doctrine-outcome-feedback`, `ucsc-01`, `ucpf-01`, `smart-caveman-v3`).
- `profiles/` — Thin capability-based overlays (not brand-hardcoded rules):
  - `cap-files-and-retrieval.md` — Surfaces with verified persistent knowledge/file retrieval.
  - `cap-instructions-only.md` — Surfaces with persistent system/project instructions only (no file store).
  - `cap-plain-chat-fallback.md` — Stateless/plain chat with no persistent instructions or tools.
- `contracts/`:
  - `ucsc-01-context-thresholds.md` — UCSC-01 (`70%` consolidate / `80%` prepare / `90%` present successor handoff) + telemetry-absent fallback (`UNKNOWN`, never invent `%`), with explicit chat-surface precedence over `codex/.agents/skills/context-lifecycle/SKILL.md` line 34 while leaving the Codex adapter untouched.
  - `degraded-fallback.md` — Explicit fail-closed degradation when files, telemetry, copy-button cards, local tools, or ZDR web search are absent.
- `acceptance/`:
  - `SUITE.md` — Behavioral acceptance rubric (`H-01`..`H-11`, positive/negative/regression controls, 5-state scoring `PASS | PARTIAL | FAIL | NOT TESTED | NA`).
  - `test_universal_chat.py` — Offline synthetic harness (zero network, zero live API calls) verifying structural, alias, precedence, fallback, redaction, and regression invariants.

## Capability Matrix (Capability-Driven; Unverified Surface Claims Marked `U`)

Legend: **C** = conditional (plan/UI/SDK/caller-dependent; verify in target surface before relying) · **N** = absent by definition · **U** = `UNVERIFIED` (do not infer `Y`/`N`).

| Capability | ChatGPT (Web/App) | Claude Chat (Web/App) | Gemini (Web/App) | Local Chat UI | Raw API Chat | Profile / Fallback |
|---|---|---|---|---|---|---|
| Persistent system / project instructions | C/U (plan/UI-dependent) | C/U (plan/UI-dependent) | C/U (plan/UI-dependent) | C/U (UI-dependent) | C/U (`system` on OpenAI/Anthropic; `system_instruction` on Gemini API — stateful persistence across `previous_interaction_id` is **U (UNKNOWN)** due to conflicting official docs; additive `system_input` is distinct[^1]) | Load `BOOTSTRAP.md` + canonical kernel via verified instruction slot |
| Attached knowledge / on-demand file retrieval | C/U | C/U | C/U | C/U | C (caller-supplied tools/context) | `cap-files-and-retrieval.md` else `cap-instructions-only.md` |
| Native skill discovery (`SKILL.md` auto-load) | U (`0 doctrine matches` does not prove absence of discovery) | U (`claude.ai/customize/skills` unconfirmed) | U | U | U/C (caller-implemented) | Explicit `REGISTRY.yaml` + on-demand load |
| Live context `%` telemetry visible to model | U | U | U | U | C (only if caller injects real `usage`) | UCSC-01 telemetry-absent fallback (`UNKNOWN`, never invent `%`) |
| Interactive copy-button prompt card | U | U | U | U | U/C | UCPF-01: 1 fenced block per prompt; never claim "Copied" |
| Local host shell / filesystem / git verification | U/C | U/C | U | U/C | C | Mark uninspected host/repo state `UNVERIFIED`; never fabricate receipts |
| Technical enforcement of doctrine rules | **N** (prompt-only) | **N** (prompt-only) | **N** (prompt-only) | **N** (prompt-only) | **N** (prompt-only) | Governance guidance only |
| Privacy / ZDR web fetch | U/C (Firecrawl ZDR unavailable) | U/C | U/C | U (UI/config-dependent; verify offline state) | C (provider ZDR contract) | Never send private details to external search; no non-ZDR fallback |

[^1]: Gemini stateful `system_instruction` persistence across `previous_interaction_id` is **U (UNKNOWN)** because two official Google AI Studio docs conflict and no live API test is authorized here: `https://aistudio.google.com/docs/mid-conversation-instructions` (Interactions API `v1beta` preview, L143–149, checked 2026-12-13) states initial top-level `system_instruction` remains in context (with distinct additive `system_input` steps for mid-conversation rule updates), whereas `https://aistudio.google.com/docs/interactions-overview` (Interactions API, L366–375, reported in peer review 2026-12-13) states `system_instruction` is interaction-scoped and must be re-specified on each new interaction even with `previous_interaction_id`. Verify target API version behavior live before relying on persistence.

## Setup Boundary

Do **not** install into live ChatGPT/Claude/Gemini/local surfaces or run live API tests without separate owner authorization.
