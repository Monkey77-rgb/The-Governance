---
name: invocation-economy
description: Size agentic work by evidence per expensive model invocation - checkpoint oversized milestones, choose which tests to rerun, gate delegated-agent spawns. Use when a milestone prompt carries dozens of items, before spawning agents, or when deciding which suites to rerun.
---

>
> **Generic port.** This is the tool-neutral version of the Claude Code procedure skill of the same name. The procedure is tool-agnostic; where a step names a mechanism specific to one tool — hooks, slash commands, approval/permission modes, sub-agents, or an instruction-file name — it is marked **tool-specific** and you apply your own tool's equivalent (see your tool's docs) or perform the step manually. Do not assume a tool feature exists without checking.

# Invocation economy and checkpointing

Kernel carries the invariant only. This is the procedure.

**The objective is decision-relevant evidence per expensive invocation — not maximum activity per
prompt, and not minimum usage.** Cheapness that costs a defect is not economy. Nothing here lowers
the evidence standard, weakens mutation controls, or excuses an unrun test whose result is claimed.

## Checkpoint size

Roughly **5–8 meaningful objectives per lead prompt** is a starting heuristic, not a hard limit.
Split at real boundaries — foundation, subsystem, integration — never mid-mechanism.

A 40–50 item milestone prompt is **not** an execution block. Reframe it into checkpoints and
preserve the user's complete requirements: **do not silently drop a requirement when decomposing.**
Keep one durable checklist mapping every original requirement to its checkpoint and its final
validation state, and carry it across sessions (it outlives the transcript).
Keep it as inert structure
only: requirement rows with immutable IDs, checkpoint table, evidence ledger, spawn log, closeout.

A multi-phase hardening milestone decomposes along this pattern:

```
L1  foundation / identity / supervisor
L2  CPU / RAM / process / descriptor enforcement
L3  environment / credential / isolation
L4  GPU / VRAM / pressure response
L5  final integration / hostile fixtures / full historical proof
```

## Validation ladder

```
TARGETED      the tests and mutations the change is responsible for
INTEGRATION   the seams the change actually crosses
MILESTONE     full historical regression + mutation battery, hostile fixtures, live proof
```

**Intermediate checkpoint:** affected tests + affected mutations + the integration genuinely needed.
**Final checkpoint:** full historical regression/mutation battery, final hostile fixtures, final
live-model proof, final security/integration review, report and documentation.

Run the full battery earlier than stabilization only when evidence shows prior results were
invalidated — not as reassurance.

## Localized failures do not reset a milestone

A test finding a localized bug: **fix → add a narrow regression → rerun the affected suite →
continue.** Restart the milestone only when evidence shows the defect invalidated broad prior
results. Ask which earlier results the defect could actually have falsified; that set is the rerun
scope.

## Evidence ledger

Expensive proof is an asset. Record each one:

| claim | responsible code/config | test or measurement | validated state | invalidation conditions | status |

**Reuse a measurement while it is valid. Revalidate when the responsible state changes** — not on a
schedule, and not because a new session feels uncertain. The kernel still governs what may be
claimed: a ledger row is `LAST_KNOWN_STATE` for mutable external state, and consequential
continuation re-establishes current state.

## Delegation (sub-agent) gate

Before every non-trivial spawn, classify it as exactly one of:

```
INDEPENDENT_BLOCKER · CONTEXT_ISOLATION · SPECIALIST_CAPABILITY
PARALLEL_CRITICAL_PATH · INDEPENDENT_VERIFICATION
```

**If none applies, do not spawn.** Delegation calibration (how freely) stays in the active model
profile (Layer A), but the gate applies regardless of model. A reassurance
verifier is not INDEPENDENT_VERIFICATION.

## Live proofs

Run expensive real-model / live-system proof when implementation has stabilized, when the changed
behavior specifically requires it, when synthetic evidence is insufficient, or when final
acceptance requires it. **Do not rerun unchanged live proof.** Record the proof in the ledger with
the conditions that would invalidate it.

## Model effort

Model and effort are the user's or active runtime's settings; this skill does not prescribe,
raise, lower or change them (kernel "Model and effort neutrality"). If the task seems to need a
different setting, say so and let the user decide — **do not hardcode model or effort from a usage
audit.**

## Narration

Keep progress narration concise and decision-relevant. Brevity in narration is never brevity in
caveats, failures or uncertainty.

## Reasoning telemetry

Baseline telemetry audits are **COLD, source-only.
Never load those statistics into ordinary turns.** They are observational baselines and do not
establish any provider behavior or motive.

Re-running the analyzer: compare like model to like on comparable work, compare
effort settings, preserve MISSING telemetry as MISSING rather than zero, record responses per human
turn, keep response-level and complete-turn metrics distinct, and **infer no motive**.

## Parallel work in isolated worktrees

When multiple agents or sessions work simultaneously on related files, isolation prevents
conflicting writes from silently overwriting each other.

**Before assigning parallel work:**
1. Verify **writer ownership** — confirm no other running agent or session holds write access to
   the same paths. A worktree conflict does not always produce an error; it may produce a silent
   overwrite or a corrupted working tree.
2. Identify **shared resources** — shared config files, migrations, lock files, generated outputs.
   Parallel writers to a shared resource must coordinate through a review/merge gate, not a
   direct overwrite.
3. Name the **integration gate** explicitly in the assignment: which session is responsible for
   merging, which branch/worktree is canonical, and what merge criteria apply.

**Integration:** changes produced in parallel worktrees merge through a controlled review/merge
gate — not a force-push, not a silent overwrite. The lead integrates and owns the final
conclusion.

**Spawn classification:** parallel worktrees are justified under `PARALLEL_CRITICAL_PATH` only
when the work is genuinely independent (disjoint paths, no shared writes). Overlap requires
coordination, not parallel spawning.

## How this is judged

Measure on a real milestone: lead calls · sub-agent / delegated worker (**tool-specific**) calls and count · checkpoint sizes · targeted
test runs · full-battery count · live-proof count · repeated measurements avoided · usage change ·
defects and rework · escaped regressions.

**Do not call the policy successful merely because usage fell.** Falling usage with rising rework
or an escaped regression is a failed policy.
