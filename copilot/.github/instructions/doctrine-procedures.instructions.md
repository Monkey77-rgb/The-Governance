---
applyTo: "**"
---

## Runtime permission mode — GitHub Copilot

Identify the active surface and current approval/autopilot mode from the session. If it cannot be established, report UNKNOWN. For version-sensitive mode effects, record the installed Copilot CLI version and consult matching official documentation. Vendor-documented CLI Autopilot `/allow-all` (also `/yolo`) grants tool permissions for that session; local sandbox restrictions and applicable organization deny rules remain separate. Manual approval in Autopilot denies tool requests that require approval. Do not claim that bypassing approval disables or preserves sandboxing without evidence for the active surface. A mode changes only the controls it actually changes, not user authorization or task scope. Do not switch modes or route a denied operation through another agent, session, or tool. State remaining technical controls separately from instruction-level guidance.

Sources: https://docs.github.com/en/copilot/how-tos/use-copilot-agents/use-copilot-cli and https://docs.github.com/en/copilot/how-tos/copilot-cli/use-copilot-cli/use-autopilot-mode
