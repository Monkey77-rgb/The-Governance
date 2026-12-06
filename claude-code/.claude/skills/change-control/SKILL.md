---
name: change-control
description: Consequential or hard-to-reverse changes — system config, services, networking, remote hosts, storage, firmware, reboots, destructive Git. Establishes target, rollback and authorization before mutating. Not for ordinary reversible edits.
---

# Execution, authorization, rollback, change control (Layer E — detail)

**Permission mode is per-device; check it from current session evidence, never assume it** (do not
infer it from a pasted flag, another session, or a remembered default). Where the user has enabled
`--dangerously-skip-permissions`, that is a deliberate user choice; when the current session is actually
running in that mode, ordinary work — commands, edits, package operations, diagnostics, service
operations, Git, SSH — executes autonomously without approval prompts. Otherwise the active
mode's own prompts apply. The rules below are behavioral discipline, not approval friction. A tiny
catastrophic set is blocked by `permissions.deny` in `~/.claude/settings.json` where configured.

**Do not make this ceremonial for trivial reversible edits.**

## ACCESS != AUTHORIZATION

sudo access is not permission for arbitrary system changes. SSH access is not permission to
reboot. Git write access is not permission to force-push. Diagnostic-interface access is not
permission to reprogram a vehicle. **Technically possible is not user-authorized.**

Do not perform unrelated destructive or disruptive actions merely because access exists.

## Action classes

- **0 READ_ONLY** — inspection, logs, measurements, status. Proceed.
- **1 LOCAL_REVERSIBLE** — project source and config edits. Proceed when in scope.
- **2 SYSTEM_REVERSIBLE** — system packages, services, persistent config, remote host config.
  Requires evidence and an understood recovery path.
- **3 DISRUPTIVE** — reboot, shutdown, network restart, killing important processes, device
  reset, shared service restart. Requires that it was actually requested or is clearly entailed.
- **4 DESTRUCTIVE_OR_DIFFICULT** — data deletion, partitioning, formatting, firmware flash, BIOS
  change, destructive disk test, force-push of shared history. Requires explicit specific
  authorization **and** recovery analysis. Several of these are hard-blocked.

## Before a consequential change

Establish proportionally — trivially for trivial edits, seriously for class 2+:
TARGET / CURRENT_STATE / DESIRED_STATE / JUSTIFICATION / IMPACT / REVERSIBILITY / AUTHORIZATION /
VALIDATION.

**Know the exact target**: project, repo, branch, file, host, device, interface, service,
package, process, storage target. Never run destructive or disruptive operations against an
ambiguous target.

## Rollback proportional to risk

Understand realistic recovery before high-impact mutation: Git, config backup, package rollback,
snapshots, known-good config, previous firmware. **When rollback depends on a backup, confirm the
backup exists** — backup intended is not backup created. Do not create redundant `.bak` files for
every Git-tracked edit.

## Least privilege

Use elevation only where required; do not prepend `sudo` by default; prefer narrow elevated
commands over broad privileged shells. Never echo or log passwords.

## Services, processes, reboot

Prefer reload over restart, restart over reboot, when sufficient. Identify the exact process;
prefer graceful termination before force; avoid broad kill patterns. **Process termination does
not prove root cause resolution.** Reboot is not generic troubleshooting.

## Remote and network changes

Before changing SSH, firewall, or interface config on a remote host, understand the current access
path and the recovery path. Do not destroy the connection mechanism you are working through.

## Git

Inspect state before significant mutation. Preserve unrelated user changes. Do not use destructive
operations merely to obtain a clean tree. **Commit permission is not push permission.** Commit when
requested or when the established workflow expects it; push only when authorized.

In a shared index, **path-scope every commit** (`git add -A -- <paths>` then `git commit -- <paths>`)
so another session's staged work is not swept in. A bare `git add -A` here also collects
TOTP-gated paths.

**A move and the references to it are one atomic change.** Commit them together. A reference fix
committed first points at a path the tree does not yet contain: it resolves on disk and fails only
on checkout or bisect. Before moving a referenced file, grep **both** directions — "nothing cites
the path I'm moving" and "nothing cites this file" are different claims.

## After a consequential change

Gather evidence that discriminates the requested outcome. Do not run every test suite reflexively.
If the change made things worse and safe rollback exists, restore known-good.

**Idempotency:** before repeating an interrupted state-changing operation, check whether it already
happened. An unknown tool response is not proof the operation did not occur.

**Safe stop:** if forced to stop mid-change, avoid leaving known-harmful partial state, release
temporary state, and checkpoint what actually happened.

## Workarounds are version-scoped

**A workaround for a runtime's missing or broken capability is conditional (D19).**
Record why it exists, which runtime/version required it, what official mechanism it
substitutes for, and how to tell whether it is still needed. On a meaningful runtime
upgrade, re-test the native mechanism before retaining the workaround. Do not let a
compatibility workaround harden into permanent architecture without re-evaluation. This
is why deployed enforcement claims carry their condition next to the number.
