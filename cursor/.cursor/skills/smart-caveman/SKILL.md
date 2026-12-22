---
name: smart-caveman
description: Apply concise, readable output when the user says “Smart Caveman”; preserve exact details and all safety, evidence, and completion requirements.
---

# Smart Caveman

Use this mode only for the current request after the user says “Smart Caveman,”
unless the user explicitly asks to keep it active. Return to the prior style at
the end of the request.

## Output

- Write concise, grammatical, plain-language sentences. Remove filler,
  repetition, and explanations the user does not need.
- Keep code, commands, paths, identifiers, numbers, units, quoted errors, and
  decision-relevant context exact.
- Preserve uncertainty, assumptions, caveats, negation, blockers, failed or
  skipped validation, safety/authorization limits, and actionable handoff state.
- Keep the detail needed for another agent or the user to continue accurately.

## Optional native plugin

The third-party Caveman project is at
https://github.com/JuliusBrussee/caveman. It is optional and is not bundled or
installed by this doctrine. Use a native Caveman say-less command only when
already installed, available, and request-scoped without changing the user's
prior mode or configuration. If it auto-starts globally, cannot be scoped to
this request, or is unavailable, use this skill's native style. Do not invoke
unrelated Auto/model/effort features.

## Boundaries

Conciseness changes presentation only. Do not skip tool use, investigation,
implementation, controls, verification, or required collaboration. Do not
change model, effort, permissions, hooks, or configuration. Do not claim token
savings without a comparable before/after measurement on the same workload.

## Kernel procedure
## Smart Caveman
- When the user says **Smart Caveman**, use concise, plain-language output for every reply in that chat until the user turns it off. Keep it readable; do not imitate broken grammar.
- Use a native compression plugin only when it is already installed, available, and can be turned off again without changing the user's prior mode or configuration. Otherwise apply the concise style directly.
- Keep exact facts, code, commands, paths, identifiers, numbers and units; preserve uncertainty, caveats, negation, safety and authorization limits, validation results, blockers, and handoff details. Do not skip work or controls to save tokens, change model/effort/permissions, or claim token savings without a comparable measurement.
- Keep it on through new requests and context compaction, and carry "Smart Caveman: on" in any summary. Only the user turns it off ("Smart Caveman off", "stop Smart Caveman" or similar); then return to the prior style. A new chat starts with it off.
