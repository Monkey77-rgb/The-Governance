---
name: outcome-verification
description: Project-level verification patterns - lightweight validation checks, completion checks, monitors, constraint veto lists, acceptance templates. Use when configuring hooks or a monitor for a project, or defining measurable acceptance for a risky deliverable.
---

>
> **Generic port.** This is the tool-neutral version of the Claude Code procedure skill of the same name. The procedure is tool-agnostic; where a step names a mechanism specific to one tool — hooks, slash commands, approval/permission modes, sub-agents, or an instruction-file name — it is marked **tool-specific** and you apply your own tool's equivalent (see your tool's docs) or perform the step manually. Do not assume a tool feature exists without checking.

# Outcome verification

Kernel carries completion integrity and the claim-vs-probe standard. This skill carries the
project-level mechanisms that operationalize those principles.

**Nothing here lowers the evidence standard or substitutes for required verification.** A hook
that runs is a mechanism check; it confirms the hook fired, not that the work is correct. Passing
tests establish results; hook output is telemetry, not proof.

---

## Lightweight post-change validation (Claude Code: PostToolUse hook)

*Mechanism is **tool-specific**; run it however your tool fires after a change, or manually.*


PostToolUse fires after every tool call. Use it for **lightweight, fast, project-appropriate**
validation — a linter, a syntax check, a targeted unit test, a file-exists assertion.

**Do not run expensive suites on every edit.** Expensive runs belong at checkpoint boundaries
(invocation-economy skill, validation ladder).

### Design invariants for a PostToolUse validator

| Invariant | Why |
|---|---|
| Fast (< 5 s) | Does not stall every tool call |
| Bounded scope | Tests only what the previous tool could have broken |
| Idempotent | Re-running produces the same result |
| Loud failure | Exits non-zero and prints the reason; never swallows errors |
| Does not mutate | Read-only diagnostic; never modifies files or state |

### Example wiring — **tool-specific example (Claude Code `settings.json` hooks)**

This block is a concrete Claude Code hook example. If your tool has a hook/automation mechanism (**tool-specific**), adapt it; if it does not, run the equivalent check manually at the same boundary. The principle — a fast, bounded, idempotent, loud, read-only check — is tool-neutral.

```json
"PostToolUse": [
  {
    "matcher": "Edit|Write",
    "hooks": [
      {
        "type": "command",
        "command": "bash -c 'f=$(jq -r .tool_input.file_path); case \"$f\" in *.py) python3 -m py_compile \"$f\" || exit 2;; esac'",
        "timeout": 5000
      }
    ]
  }
]
```

Substitute the project's own fast check. The example reads the tool metadata as JSON on stdin
(`jq` required), filters to `.py` files, and exits non-zero on failure (no `|| echo`, which would
reset the exit status to 0). Consult the your tool's hook/automation documentation (**tool-specific**) for the current input
fields and exit-code semantics — do not assume a field exists without verifying it in the
installed version.

### Positive/negative control before declaring the hook live

1. **Positive control:** introduce a known syntax error; confirm the hook reports it.
2. **Negative control:** restore the file; confirm the hook reports no error.
3. Record CLI version, hook event, matcher pattern, and both control results.

A hook that cannot produce a non-zero exit on a known-bad input proves nothing.

---

## End-of-task completion checks (Claude Code: Stop hook)

*Mechanism is **tool-specific**; apply at your tool's end-of-task boundary, or as a manual gate.*


Stop fires when a session or task ends. Use it for **mandatory, deterministic** completion
checks — a required artifact exists, a test file was updated, a changelog entry was written.

### When Stop hooks are appropriate

Only when the check is:
- **Deterministic:** the same input always produces the same pass/fail
- **Justified:** a recurring consequential failure motivates it (not precautionary boilerplate)
- **Narrow:** targets exactly the required artifact or condition, not a broad suite

### Retry-loop and blocked-state safeguards

A Stop hook that blocks indefinitely or loops on the same failure is a process hazard.
Build in:
- A **maximum retry count** (default: 1 — alert and exit, do not loop)
- A **blocked-state exit code** distinct from a content failure (e.g., 2 = hook failed to run,
  1 = content failed)
- A **human-readable failure message** naming exactly what is missing and why it is required

Never use a Stop hook to run a full test battery. Use checkpoint validation at phase boundaries
(invocation-economy skill) instead.

---

## Component monitor structure

A monitor assigned without scope is noise. Before deploying any monitor, specify all of:

| Field | Requirement |
|---|---|
| **Subsystem** | One bounded component: name, owning service, responsible port or path |
| **Telemetry** | Named metric or log pattern; measurable, not vague ("high CPU" → "cpu_percent > 85 for 60s") |
| **Baseline** | The normal range, measured — not estimated |
| **Trigger** | The exact condition that fires an alert, as a testable expression |
| **Alert deduplication** | How repeat alerts are suppressed (e.g., 5-minute cooldown) |
| **Escalation path** | Where the alert goes and what action is expected |
| **Execution location** | Which host, service, or agent evaluates the monitor |
| **Lifetime** | When the monitor expires or is reviewed (date or milestone) |

Do not deploy a monitor without a measured baseline and a tested trigger. A trigger that cannot
fire in the absence of the condition being monitored proves nothing.

---

## Constraint veto list (project-local)

A veto list is a concise project-local record of material prohibited behaviors — actions that
have caused recurring, consequential failures in this project.

**Promote an item to the veto list only after:**
1. A recurring consequential failure is identified (not a theoretical risk)
2. The failure is attributed to a specific behavior (not a vague category)
3. The prohibition is narrow enough to be actionable and testable

**Format (project a project rules file — e.g. `.claude/rules/`, `.agents/rules/`, `.cursor/rules/`, or `.github/` (**tool-specific**)):**

```markdown
## Veto list — <project>

| ID | Prohibited behavior | Motivating failure | Added |
|---|---|---|---|
| V-01 | Direct `rm -rf` on the working tree outside an explicit cleanup task | <commit or incident reference> | YYYY-MM-DD |
```

Keep the list short. A veto list longer than 10 items suggests either a broad prohibition that
should be a settings deny-rule, or imprecise attribution. Hard controls (a tool-enforced deny rule, **tool-specific**) are preferable for behaviors that can be enforced deterministically.

---

## Acceptance template

Before starting high-risk or externally visible deliverables, define acceptance in terms the
outcome either satisfies or does not.

```markdown
## Acceptance — <deliverable>

**Objective:** <one sentence: what must be true when this is done>
**Measurable criteria:**
  - [ ] <test name or artifact that proves criterion 1>
  - [ ] <test name or artifact that proves criterion 2>
**Scope:** <what is in>
**Exclusions:** <what is explicitly out — prevents silent scope expansion>
**Recovery conditions:** <what triggers rollback and how rollback is executed>
**Independent evidence:** <what a reviewer who did not write this code would inspect>
```

The acceptance template is a claim about the future. It becomes evidence only when each criterion
is marked with a pointer to the actual measurement or artifact (not "✓ done" — "PASSED:
`pytest tests/test_auth.py` output at `diagnostics/2026-11-01-auth-run.txt`").

### Independent reviewer invariant

An independent reviewer — whether a human or a new-context sub-agent / delegated worker (**tool-specific**) — must inspect the **exact
current source**, not the implementer's summary of it. A summary is a document; only a
probe of the live artifact establishes the state. When spawning a review agent, pass the file
paths and commit SHA, not a narrative. The reviewer reads; it does not trust.

---

## How this is judged

A PostToolUse hook is working when positive and negative controls both pass in the installed CLI
version. A Stop hook is working when it blocks a known-failing state and passes a known-good state.
A veto list is working when items have observable enforcement (a hook, a deny rule, or a recurring
audit). An acceptance template is working when every criterion has been closed by a named
measurement or artifact, not by a self-report.
