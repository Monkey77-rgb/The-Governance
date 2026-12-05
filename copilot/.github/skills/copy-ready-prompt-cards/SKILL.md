---
name: copy-ready-prompt-cards
description: UCPF-01. Default format whenever asked for a prompt, agent assignment, directive, handoff, or automation prompt meant to be pasted elsewhere — one copy-button card per prompt.
---

# UCPF-01 | Copy-ready prompt cards

Use this as the default whenever asked for a prompt, agent assignment, directive, handoff, or automation prompt meant to be pasted elsewhere.

- Use one compact interactive row per distinct prompt. Show a short title and, only if useful, a one-line description on the left. Put a pill-shaped Copy button on the right.
- Keep the full prompt hidden by default. One tap must copy the complete prompt as plain text, including every instruction, line break, source link, file path, revision or hash, permission boundary, test, and acceptance criterion that belongs in it. Do not shorten the payload to make the card compact.
- Copy only that row's prompt, not its title, description, or surrounding chat. Show “Copied” only after the copy succeeds. If clipboard access is blocked, offer the full prompt for manual copying and say that it was not copied.
- Use the platform's actual interactive renderer when available. Do not substitute a static look-alike, a wall of prompt text, visible HTML, or an expand-only section. If the platform cannot render a working card, say so briefly and use one fenced copyable block per prompt.
- Formatting a prompt does not send it, run it, or install this rule in any other session or agent.

## Surface notes

- Web and mobile chat apps (claude.ai, ChatGPT): use the platform's native copy-button card renderer when available.
- Terminal / CLI / Remote Control surfaces cannot render interactive buttons directly. When an interactive Artifact tool is available, publish a private Artifact page whose rows use `navigator.clipboard.writeText` with the exact payload, show "Copied" only on promise resolution, and fall back to a selectable full-text view on rejection; provide the link plus one line saying what is on it. Without an interactive renderer, say the card cannot be rendered here and give one fenced block per prompt.
- Never shorten, summarize or redact a prompt payload to fit a card; secrets never go into a payload at all (kernel: Trust and secrets).
