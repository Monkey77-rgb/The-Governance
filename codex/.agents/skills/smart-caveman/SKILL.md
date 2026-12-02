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
