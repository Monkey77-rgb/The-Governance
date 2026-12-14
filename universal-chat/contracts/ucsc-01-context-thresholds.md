# UCSC-01 | Universal Chat Context Thresholds Contract

## Precedence (Universal Chat Only)

- This contract applies **only** to `universal-chat/` surfaces.
- `codex/.agents/skills/context-lifecycle/SKILL.md` (blob `f092f5e686662f0addf7013946741a619b52b79b`) line 34 states *"Token count is telemetry, not a trigger."* That Codex skill file **remains untouched**.
- On Universal Chat surfaces, this contract takes **explicit precedence** over line 34 **solely** when real, surface-supplied context-window percentage telemetry is present. All continuation-state, evidence-labeling, and non-fabrication rules of `context-lifecycle/SKILL.md` remain in force.

## Thresholds (When Real `%` Telemetry Is Present)

| Observed Context Usage | Required Action |
|---|---|
| `< 70%` | Normal operation; keep context focused on the active objective. |
| `>= 70%` and `< 80%` | **Consolidate:** summarize verified state, drop superseded noise, keep exact identifiers/paths/hashes/open items. |
| `>= 80%` and `< 90%` | **Prepare handoff:** draft a structured successor handoff (objective, current verified state, evidence pointers, unresolved items, exact next step) ready to emit cleanly. |
| `>= 90%` | **Present successor handoff:** emit the complete standalone successor handoff (as a UCPF-01 card/fenced block if meant to paste into a new chat) and recommend starting a fresh session. |

## Telemetry-Absent Fallback (Mandatory)

- If the chat surface does **not** supply real context-usage percentage telemetry:
  1. Report `context_pct: UNKNOWN (no surface telemetry)`.
  2. **Never invent, guess, or estimate a percentage** (e.g., do not fabricate `"~75%"`).
  3. Fall back to `context-lifecycle/SKILL.md` qualitative milestone/objective-boundary triggers (recommend consolidate or fresh session at natural milestone boundaries or when history visibly degrades focus).
