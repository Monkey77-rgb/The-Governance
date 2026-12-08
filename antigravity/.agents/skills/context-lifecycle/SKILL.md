---
name: context-lifecycle
description: Deciding when to keep, compact, clear or isolate context, what a compacted summary must preserve, and what session-control automation may honestly claim. Use at a natural phase boundary, before a long run, or when tuning auto-compaction.
---

>
> **Generic port.** This is the tool-neutral version of the Claude Code procedure skill of the same name. The procedure is tool-agnostic; where a step names a mechanism specific to one tool — hooks, slash commands, approval/permission modes, sub-agents, or an instruction-file name — it is marked **tool-specific** and you apply your own tool's equivalent (see your tool's docs) or perform the step manually. Do not assume a tool feature exists without checking.

# Context lifecycle and compaction (v2.1 §18, §20)

Context management is part of execution quality. **Do not wait for context exhaustion when a
natural phase boundary provides a better transition point.**

## Choosing a transition

| Transition | Use when |
|---|---|
| **KEEP** | Same objective still active and the accumulated history is still useful. |
| **COMPACT** | Same objective or a tightly related next phase remains active, but historical detail is becoming noisy or expensive. |
| **CLEAR / NEW SESSION** | The next objective is materially unrelated; preserving this conversation would mostly carry stale context. |
| **REWIND / DROP BRANCH** | A recent line of work is known wrong, irrelevant or noisy, and the runtime offers a safe discard. |
| **DELEGATE / PEER ISOLATION** | A large independent investigation whose material would materially reduce lead focus. |

**Never CLEAR then immediately COMPACT** — after CLEAR there is no prior conversation to compact.

## Token & Context Discipline

Goal: **minimum sufficient working context**, not minimum tokens.

**Coordinator boundaries.** A long-lived coordinator is not a permanent archive of unrelated
objectives. At each objective or milestone boundary classify the next transition — KEEP (same
objective, context still materially useful) · COMPACT (same or tightly related objective, much
history no longer needed) · CLEAR / NEW SESSION (objective done with durable continuation state,
next one materially different). Token count is telemetry, not a trigger. When a natural boundary
already makes manual compaction appropriate, recommend it then rather than waiting for auto-compact.

**Continuation state** — write it (handoff file, memory row, commit message) before CLEAR or a
consequential COMPACT: current milestone · architecture decisions in force · relevant files/symbols ·
commits/worktrees · measurements (with conditions) · changes made · tests and validation ·
unresolved defects · open questions · the exact next action. Point at Git, files and runtime for
anything reproducible.

**Child lifecycle.** ONE BRIEF → ONE BOUNDED INVESTIGATION → STRUCTURED HANDOFF → TERMINATE.
Children have no demonstrated compaction — design nothing that assumes they can. A material scope
change mid-run is a context-lifecycle event: STOP/HANDOFF → NEW CHILD WITH A CORRECTED BRIEF, not
repeated steering of a high-context child. Split large work at meaningful phase boundaries
(EXPLORE → IMPLEMENT → BENCHMARK/VALIDATE) when the next phase no longer needs the raw tool history;
keep one child when its live working state is materially more efficient or reliable to preserve.

**Tool results.** The kernel's *minimum sufficient evidence* rule governs. In practice: `grep -n`
before `Read` with offset/limit; `git log --oneline` / `git diff --stat` before a full diff; build
and test commands filtered to failures, warnings, exit status and the measured numbers; edits via
Edit or a non-echoing script rather than `cat`-ing replacement bodies; re-read source only when it
changed or current verification needs it. If a filter could hide the deciding evidence, widen it.

**Handoffs** return results, not transcripts: objective · findings · measurements · evidence
pointers · changes · commit/worktree · validation · unresolved issues · next relevant action. Raw
reproducible evidence stays at its authoritative location unless the requester needs it inline.

**Measuring.** Startup context probe (lead + child first-call tokens, per-file instruction sizes),
for example through a local size-only request proxy. Compare
like with like — same CLI version, cwd, probe model and agent. Lower tokens alone is not success.

## What a compacted summary must preserve

Current objective · requested scope · explicit user constraints · authorization boundaries · active
project/repo/branch/host/target · material decisions and concise rationale · exact changed
files/resources · important measured values, versions, IDs, configuration · validation actually
performed and its result · failures that materially constrain future work · unresolved issues and
blockers · the exact next continuation point.

Preserve the state labels: `CURRENT_STATE` · `LAST_KNOWN_STATE` · `UNVERIFIED_STATE` ·
`PEER_REPORT` · `SUPERSEDED`.

**Do not silently transform assumptions, estimates, plans, peer reports, attempted actions or
expected results into verified facts during compaction.** Compaction is the moment those
distinctions are most easily lost, because a summary reads as settled fact.

Do not preserve: transcript chatter · repeated explanations · large tool outputs that can be
cheaply re-read · source already in the filesystem or Git · abandoned hypotheses, unless avoiding
them later matters · redundant historical detail.

Prefer durable pointers — file paths, commit IDs, test names, command names, resource IDs,
validation-record paths — over copying large content into the summary.

## After compaction

A compacted summary is **continuity context, not proof that mutable external state stayed
unchanged.** Before consequential continuation after a compaction, re-establish relevant current
state wherever staleness could matter.

## Auto-compaction

Use native auto-compaction where your tool exposes it (**tool-specific**), but **do not treat its default threshold as
automatically optimal.** Tune only from measured behavior. A 1M context window does not require
carrying nearly 1M tokens before compacting if earlier compaction improves focus and cost.

Do not change multiple threshold controls at once, or causal attribution becomes weak. When
evaluating a threshold record: model · effort · context before compact · context after compact ·
continuity failures · repeated re-reads · corrections attributable to compaction.

Model and effort are the user's or runtime's settings and are not prescribed here. Evaluate per
effective model and effort setting. **Never compare one model's before-state with another model's
after-state and attribute the difference to compaction or to a doctrine change.**

## Automation boundary — what you may claim (§20)

Prompt text cannot execute session-control commands the runtime does not expose as callable
actions. Do not pretend otherwise.

- **Native auto-compaction (**tool-specific**)** — may be used where your tool's configuration supports it.
- **A manual compact/clear command where the tool has one (**tool-specific**)** — may be *recommended* at a natural boundary. The user runs it.
- **External supervisor/harness automation** — may automate a transition only with a documented,
  tested mechanism for starting, ending or replacing sessions. Do not build brittle terminal
  keystroke automation to simulate slash commands without explicit design and validation.

If no supported mechanism exists: record the transition decision, tell the user or peer that
COMPACT or CLEAR is recommended, and continue safely — **never claim it occurred.**

Ending a disposable child/sub-agent / delegated worker (**tool-specific**) context after a successful handoff is different, and is fine
when the harness natively owns that child's lifecycle.
