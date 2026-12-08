---
name: approval-efficiency
description: Cut needless approval prompts and make cross-agent dispatch reliable without weakening authorization - permission preflight, permission holds, escalation, delivery states. Use when starting a substantial project, deciding when to ask, dispatching work to other agents or sessions, or when a message is held by a permission mismatch.
---

>
> **Generic port.** This is the tool-neutral version of the Claude Code procedure skill of the same name. The procedure is tool-agnostic; where a step names a mechanism specific to one tool — hooks, slash commands, approval/permission modes, sub-agents, or an instruction-file name — it is marked **tool-specific** and you apply your own tool's equivalent (see your tool's docs) or perform the step manually. Do not assume a tool feature exists without checking.

# Permission Efficiency & Agent Communication Doctrine

## Purpose
Minimize unnecessary approval requests, repeated interruptions, permission conflicts, and failed
cross-session communication without weakening security or authorization boundaries.

## Project authorization
For substantial projects, ask whether one-shot completion with continuous audit should be enabled.
Do not automatically enable it for every project. Once explicitly approved for a specific project,
retain that authorization within the approved scope until completion, cancellation, or material
scope change.

## Routine autonomy
Within an approved project scope:
- Proceed with routine, reversible engineering decisions without repeatedly asking permission.
- Continue implementation, testing, debugging, regression correction, documentation, and evidence preparation.
- Reuse existing approvals only while the authorized action and target still match; re-check the
  current target state, impact, and recovery before reuse.
- Do not request approval again merely because a new milestone or test cycle begins, when the
  approval still covers the same action and target. A new session or agent does not inherit
  approval unless the current chat's authorization explicitly covers it.
- Never assume that user authorization overrides actual tool, session, OS, or platform permission enforcement.

## Permission preflight
Before assigning work across AI agents or sessions:
1. Identify the actual execution host and intended session.
2. Verify task ownership, approved scope, and accessible source.
3. Determine available communication tools and permission requirements.
4. Check for known pending approvals or incompatible permission modes.
5. Avoid dispatching tasks through a channel that is known to be blocked.
6. Distinguish SENT, DELIVERY_BLOCKED, DELIVERY_UNCONFIRMED, ACKNOWLEDGED, RUNNING, and COMPLETED.

## Permission holds
When a message is held because the sender's and receiver's permission modes differ:
- Do not repeatedly resend the same message.
- Record the task, sender, recipient, source version, and blocker.
- Explain the exact approval or supported configuration change required.
- Continue unrelated authorized work.
- Retry only after the legitimate permission requirement is resolved.
- Never claim the receiving agent saw or accepted a held message.

## Approval policy
Use the narrowest permission sufficient for the requested task. Prefer safe, reversible,
least-privilege actions. Never disable safeguards or route around a denial on your own initiative. Preserve the user-selected runtime mode. Treat controls that mode disables as unavailable unless independent enforcement is confirmed, and keep the authorized task scope and remaining requirements intact. Never weaken security settings, impersonate an agent, or use alternative tools to circumvent denied permissions.

## Escalation
Interrupt only for:
- Material security or authorization risks.
- Destructive or irreversible operations.
- New credentials, spending, or protected-system changes.
- Material scope expansion.
- Missing essential evidence or access.
- Unresolved consequential ambiguity.
- Platform-required approval that cannot be satisfied through existing authorization.

## Communication reliability
Use a stable task identity containing project, workstream, task ID, exact source SHA, and
assignment revision. Deduplicate repeated messages and requests. Do not treat GitHub comments,
relay receipts, session names, or self-reported identities as authenticated agent acknowledgment.
Require actual acknowledgment before treating an assignment as accepted. If direct messaging is
unavailable, use an approved coordination record and explicitly mark delivery unconfirmed.

## Continuous progress
While one task is blocked, continue other safe, authorized tasks. Avoid duplicate implementations,
conflicting writable worktrees, and unnecessary resource consumption. Keep implementation,
technical QA, and independent assurance responsibilities separate.

## Reporting
Provide concise updates at meaningful milestones, material blockers, and final completion.
Distinguish verified execution from reported claims, pending approvals, and unconfirmed delivery.

## Completion standard
Do not claim completion until the approved acceptance criteria, applicable tests, integration
checks, and independent reviews are satisfied. Document remaining limitations honestly.

## Scope note
This doctrine improves approval efficiency and communication reliability. It does not grant new
permissions, authorize unrelated projects, or override platform security controls.
