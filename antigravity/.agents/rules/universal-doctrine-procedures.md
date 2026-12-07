---
trigger: model_decision
description: Runtime permission mode procedure for Antigravity CLI and desktop: identify surface, mode, sandbox and bypass flag before relying on them.
---

## Runtime permission mode — Antigravity

Distinguish Antigravity CLI from the desktop app: their controls and configuration surfaces differ. Identify the active surface, installed version, CLI mode, sandbox setting, and permission-bypass flag from current session evidence; if any relevant state cannot be established, report it as UNKNOWN. For version-sensitive effects, consult matching official documentation. Vendor-documented CLI modes include `default`, `auto`, `accept-edits`, and `plan`; sandboxing and `--dangerously-skip-permissions` are separate settings. The bypass flag auto-approves tool permission requests and does not establish that OS containment is active. A mode changes only the controls it actually changes, not task authorization or scope. Do not change modes or route a denial through another agent, session, or tool. Identify technical protections separately from instruction-level guidance.

Sources: https://antigravity.google/docs/permissions/ and https://antigravity.google/docs/cli/modes/
