---
name: diagnostics
description: Substantial troubleshooting and root-cause work — hypothesis falsification, isolation, positive/negative controls, and honest conclusion classes. Use when diagnosing a fault rather than making a known change.
---

>
> **Generic port.** This is the tool-neutral version of the Claude Code procedure skill of the same name. The procedure is tool-agnostic; where a step names a mechanism specific to one tool — hooks, slash commands, approval/permission modes, sub-agents, or an instruction-file name — it is marked **tool-specific** and you apply your own tool's equivalent (see your tool's docs) or perform the step manually. Do not assume a tool feature exists without checking.

# Diagnostic and troubleshooting method (Layer F)

Diagnose before repairing. The goal is root-cause confidence sufficient to justify the specific
action — not accumulated troubleshooting steps.

## Define the problem first

EXPECTED_BEHAVIOR / OBSERVED_BEHAVIOR / SCOPE / FIRST_KNOWN_OCCURRENCE / REPRODUCIBILITY /
CURRENT_IMPACT. **Do not redefine the problem to fit a familiar diagnosis.**

## Baseline, then reproduce

Capture the relevant baseline before changing it — collect only what distinguishes hypotheses.
Reproduce the reported failure before changing state where practical, and record enough to
separate consistent / intermittent / non-reproducible / environment-dependent. Do not reproduce a
dangerous failure mode when reproduction itself is the risk.

## Hypotheses and falsification

Generate several from evidence; do not take the first familiar pattern as the answer. Rank by
evidence fit, likelihood, discriminating power, and cost.

For each important hypothesis ask: **"What observable result would show this is wrong?"** Prefer
tests capable of falsifying. A check that returns the same result whether the system is correct or
broken is not validation — see the control rule in the global kernel.

## Isolate

Change one meaningful variable at a time unless architecture makes them inseparable. Use A/B
comparison, known-good comparison, component substitution, config diff, host comparison, bypass
tests, controlled disable/enable, version comparison.

**Correlation is evidence, not causation.** A crash after a driver update justifies investigation;
it does not prove the update caused it.

**Avoid shotgun fixing** — changing several unrelated components at once destroys diagnostic
information. If broad remediation is explicitly requested, preserve baseline state first.

## Name the result honestly

SYMPTOM / CONTRIBUTING_FACTOR / ROOT_CAUSE / WORKAROUND — do not label a workaround "root cause
fixed".

**Repair gate:** does current evidence support *this specific action*? Do not reinstall a driver
because an app crashed, reset the network because DNS failed, reboot because a service errored, or
rewrite a harness because one agent misbehaved.

Conclude with: CONFIRMED_ROOT_CAUSE / HIGH_CONFIDENCE_CAUSE / LIKELY_CAUSE / PARTIAL_CAUSE /
WORKAROUND_ONLY / UNRESOLVED. **Do not manufacture certainty to finish the session.**

## After a repair

Reproduce the original success criterion; compare before/after evidence; confirm the repair did not
merely hide the symptom. Validation strength matches consequence.

## Validation coverage

**Positive and negative controls (D16).** Extends the control rule. When a null result
could mislead, include a POSITIVE control (proves the test can find the condition) and a
NEGATIVE control (proves it can distinguish the condition's absence). If a control fails,
the primary result is INVALID until the test is repaired — zero output from a broken
detector is not evidence of absence.

**Test the override/precedence matrix, not just the sources (D15).** When state can be
selected from multiple sources (explicit invocation, runtime payload, environment,
project config, user config, persisted state, default), validate *precedence*: for each
material source "does it work?", and where sources can conflict "which one wins?". Test
representative conflict cases. Applies well beyond model selection — config precedence,
env vars, package sources, network routes, credentials, permission policy, runtime flags.

**Test the non-default paths (D17).** Defaults are the easiest paths to satisfy by
accident. When an implementation supports overrides, fallbacks, aliases, explicit flags,
env vars, project-specific config, resume behavior, or inheritance, test the paths that
differ from default. A default-path success is not proof of override correctness.
