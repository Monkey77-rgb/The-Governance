---
name: shell-environment
description: Establish the real execution environment before shell work - OS, host, command parser vs login shell, privilege - and handle commands that failed on quoting, globbing or parser mismatch. Use on a new host, container, interpreter, or when a shell failure may invalidate a result.
---

>
> **Generic port.** This is the tool-neutral version of the Claude Code procedure skill of the same name. The procedure is tool-agnostic; where a step names a mechanism specific to one tool — hooks, slash commands, approval/permission modes, sub-agents, or an instruction-file name — it is marked **tool-specific** and you apply your own tool's equivalent (see your tool's docs) or perform the step manually. Do not assume a tool feature exists without checking.

# Environment and command-parser discipline (v2.5 §26)


## ENVIRONMENT_CONTRACT — establish once, cache, invalidate on change

Record only what was observed. `UNKNOWN` beats an invented fact.

| Field | How it is actually established |
|---|---|
| OS_FAMILY / OS_DETAIL | `. /etc/os-release`, `uname -r -m` |
| EXECUTION_HOST | local / SSH / container / VM / WSL — `hostname`, and know which one you are on |
| APPLICATION_PLATFORM | your tool's version command (**tool-specific**), invocation context |
| TERMINAL_PLATFORM | only when reliably detectable; otherwise UNKNOWN. Terminal identity is not the parser |
| LOGIN_SHELL | `getent passwd "$(id -un)"`, `$SHELL` — a *claim* about preference, not about parsing |
| **COMMAND_PARSER** | `ps -o comm= -p $$`, `readlink -f /proc/$$/exe`, `$BASH_VERSION` / `$ZSH_VERSION` / `$FISH_VERSION` |
| COMMAND_WRAPPER | shell snapshot, launcher, `bash -s`, tool adapter, nested interpreter |
| WORKING_DIRECTORY | `pwd`, `git rev-parse --show-toplevel` |
| PATH_STYLE / PRIVILEGE_CONTEXT | POSIX / Windows / WSL-translated · `id -un`, effective uid |

**Example (re-probe, do not trust it):** on one Linux desktop the tool's parser was **zsh** while the
harness environment banner reported fish; a second host's interactive shell was **fish**, so bash
scripts were piped over SSH: `ssh h 'bash -s' < script.sh`. The two hosts did not share a parser.

Re-probe on: SSH to another host · entering/leaving a container · WSL/native transition · explicit
interpreter change · wrapper change · privilege transition that changes syntax · contradictory
evidence. A plain `cd` does not require a re-probe.

## The quoting invariant

Patterns owned by the *program* must reach the program:

```
grep -R --include='*.py' 'pattern' .
rg -g '*.rs' 'symbol' .
find . -name '*.md' -print
tar --exclude='*.jsonl' -czf out.tgz dir
```

Unquoted wildcards are for shell expansion you actually want. When intent is ambiguous, quote.
This is portable and avoids the whole fish-vs-bash-vs-zsh failure class — prefer it over
shell-specific workarounds.

Before using arrays, process substitution, brace expansion, `source` equivalents, glob qualifiers or
shell-specific conditionals and pipeline semantics, confirm the parser supports them, or invoke the
right interpreter deliberately: `bash -c '...'`, `fish -c '...'`, `pwsh -NoProfile -Command '...'`.

## INVALID_EVIDENCE_ENVIRONMENT_MISMATCH

A command that failed on parsing, quoting, globbing, shell mismatch or wrapper behavior **tested
nothing**. Its empty output is not absence. Classify it, then:

1. detect the failure; 2. identify the parser/environment cause; 3. repair the argument boundary;
4. rerun intentionally under the known parser; 5. only then interpret the result.

Retrying in a different shell is not the fix. **No shell ping-pong** — diagnose once and issue one
corrected command; repeated interpreter switching is shotgun troubleshooting (Layer F).

This compounds the kernel rule against concluding absence from a truncated or malformed search.

**Isolate negative controls.** A control that is expected to fail parsing or execution runs in its
own tool call, so it cannot suppress later validation steps. Observed: under a
zsh parser an unquoted no-match glob raised `no matches found` and
**aborted the rest of the command list** — a test queued after it in the same call never ran and
produced no output at all.

## Validation classes — keep apart

`ENVIRONMENT_CONTRACT_VALIDATED` (the OS/parser/host facts were observed) ·
`COMMAND_SYNTAX_VALIDATED` (it parsed and ran under the intended interpreter) ·
`COMMAND_RESULT_VALIDATED` (output and exit status support the substantive claim).

Success under one interpreter does not prove portability; success on one host does not prove
another. Do not claim the failure class "can never happen again" because representative tests passed
— the goal is that it is structurally difficult and immediately detectable.

## Children and peers

A child does not inherit your contract. Put execution host, OS family, command parser, project root
and any required explicit interpreter **in the brief** (constraints cannot be delivered mid-task), or
require the child to establish them. Environment facts from another agent are PEER_REPORT until
local runtime evidence confirms them where consequential.

## Acceptance tests (§26.11)

OS family and real parser detected · LOGIN_SHELL distinguished from COMMAND_PARSER · quoted
`--include` glob runs · an unquoted program-owned glob is caught before it can produce a false
negative · a bash-only construct runs only under bash · a fish-only construct only under fish ·
host change invalidates and re-probes the contract · a malformed search cannot be reported as
substantive evidence · sub-agents or delegated workers (**tool-specific**, where delegation is supported) receive or establish the environment instead of inheriting an
unverified assumption.

## Kernel procedure
- **Close unused background processes.** Force shut down a background process that was left open
  after its work finished, or that has not been used for more than 10 minutes, so it does not hold
  memory. Never close an open chat or session under this rule, however long it sits idle. This
  covers processes you or your helpers started, and others the user asked you to clean up. Check
  your own at each milestone and before you finish. In use means: doing work, serving or being
  waited on by something that is, or a service or timer meant to stay on. Low CPU alone does not
  prove a process is unused. Before closing one, confirm its exact identity (process number, start
  time, command, owner) and that no unsaved work depends on it. Ask it to stop, wait a few seconds,
  recheck the identity, then force it. Use the service manager for services. If use or ownership is
  unclear, leave it running and report it. Afterwards confirm it is gone and that what should run
  still does. This rule does not allow deleting files, or stopping production services or another
  person's processes.
