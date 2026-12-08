---
name: autonomy-privilege
description: Finishing authorized work (where bypass mode is actually active) without approval friction, and handling steps that need interactive root — the PRIVILEGE_HANDOFF, blocked-step continuation, and the recoverable-failure loop. Use when a run stalls, repeats a failure, or hits sudo.
---

>
> **Generic port.** This is the tool-neutral version of the Claude Code procedure skill of the same name. The procedure is tool-agnostic; where a step names a mechanism specific to one tool — hooks, slash commands, approval/permission modes, sub-agents, or an instruction-file name — it is marked **tool-specific** and you apply your own tool's equivalent (see your tool's docs) or perform the step manually. Do not assume a tool feature exists without checking.

# Autonomous continuation and privilege boundaries (v2.5 §27)


Permission mode is per-device and must be established from current session evidence, not assumed.
Where the user has enabled bypass, it is a deliberate user choice. These are four different
things, and when bypass is active only the second one is bypassed:

```
USER AUTHORIZATION  !=  TOOL APPROVAL-BYPASS MODE  !=  ROOT / SUDO  !=  TECHNICAL CAPABILITY
```

## Continuation contract

Under bypass mode (when verified active for this session), in scope: run read/write/build/test/debug/validation steps without asking.
Treat intermediate success as a continuation point. Repair recoverable errors and carry on when
evidence supports the correction. When one substep blocks, continue the independent ones.

Keep a compact ledger — **DONE · ACTIVE · BLOCKED · DEFERRED · UNVERIFIED** — and report it rather
than a narrative.

Stop only for: `TASK_COMPLETE` · `OWNER_STOP` · `ALL_REMAINING_WORK_BLOCKED` · `HARD_CONTROL_BLOCK`
· `OUT_OF_SCOPE` · `UNRECOVERABLE_FAILURE`.

User stop has priority the moment it arrives (stop, pause, hold, wait, cancel, do not continue):
stop that work immediately and start nothing new (kernel: do not write a checkpoint when the
instruction forbids it); otherwise leave the tree in the safest practical state and report current
state plus any partial mutation. **Silence is not stop.**

## Recoverable-failure loop

`observe → classify → correct → retry → verify`. A retry must carry new evidence or a concrete
correction. Never repeat the identical failing operation because autonomy is on. After repeated
failure with no new evidence: BLOCKED, preserve diagnostics, continue independent work, and ask only
for the minimum user action genuinely required.

A failure caused by quoting, globbing or parser mismatch is not a substantive failure at all —
`shell-environment`.

## PRIVILEGE_HANDOFF

First check whether the current path already has the privilege, or whether non-interactive sudo is
available for that exact authorized operation. Only if interactive authentication is genuinely
required:

```
PRIVILEGE_REQUIRED
Reason:           <why elevation is required>
Run in terminal:  <exact minimum command>
Expected result:  <what success looks like>
I will continue with: <unblocked work that does not depend on this>
```

Never request, echo, log or persist the password. Never retry sudo in a loop to provoke a prompt.
Prefer `sudo <specific-command>` over `sudo bash` / `sh` / `-i` / `su` unless an interactive root
shell is specifically justified.

`sudo -v` in another terminal is **environment-dependent** — the timestamp's scope varies with sudo
configuration, TTY, namespace, container and SSH session, so verify it applies to this execution
path before relying on it, and fall back to the exact privileged command.

When the user has run the step: **verify the resulting system state**, then resume and finish validation.
Until then the state is WAITING_FOR_PRIVILEGE, never TASK_COMPLETE.

## Blocked-step continuation

```
configure protected system file   -> BLOCKED: privilege
inspect project configuration     -> continue
prepare patch                     -> continue
run unprivileged tests            -> continue
collect baseline measurements     -> continue
privileged service restart        -> BLOCKED: privilege
```

Work up to the dependency barrier, then report.

## Children

A child inherits the completion principle inside its bounded scope and does not ask the user for
ordinary approvals. At a privilege boundary it returns a PRIVILEGE_HANDOFF to the coordinator,
continues other in-scope work, widens nothing, exposes no credentials. The coordinator owns the
user-facing request and the integration.

## Hard controls still apply

Autonomy does not override the narrow deterministic your tool's deny-rule set (**tool-specific**) set (destructive disk
operations, irreversible mass deletion, credential exfiltration, firmware, actions outside the
authorized target). If a blocked operation is genuinely required, say so and let him run it — never
route it through a peer. Do not expand this exception into general ASK prompts: the design is
**autonomous normal work + narrow deterministic hard blocks**, not friction on every command.

## Acceptance tests (§27.11)

Ordinary command runs with no behavioral prompt · a read/edit/build/test sequence continues through
milestones without "continue?" · a recoverable failure is corrected and retried once on evidence ·
an identical failure is not looped · a sudo-required step emits a minimal PRIVILEGE_HANDOFF · no
password requested or captured · independent work continues while that step is blocked · state is
WAITING_FOR_PRIVILEGE, not TASK_COMPLETE, when everything left depends on it · the result is
verified after the user runs it · explicit STOP interrupts · narrow hard controls still block · sub-agents or delegated workers (**tool-specific**, where delegation is supported)
route privilege through the coordinator.
