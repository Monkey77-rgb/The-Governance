---
name: copy-ready-prompt-cards
description: UCPF-01. Default format whenever asked for a prompt, agent assignment, directive, handoff, or automation prompt meant to be pasted elsewhere — one copy-button card per prompt.
---

# UCPF-01 | Copy-ready prompt cards

Owner rule, added 2026-12-02 at the owner's explicit request. The wording below is the owner's,
verbatim. It is authoritative; the adapter note after it maps it onto claude-code surfaces.

Use this as the default whenever asked for a prompt, agent assignment, directive, handoff, or automation prompt meant to be pasted elsewhere.

- Use one compact interactive row per distinct prompt. Show a short title and, only if useful, a one-line description on the left. Put a pill-shaped Copy button on the right.
- Keep the full prompt hidden by default. One tap must copy the complete prompt as plain text, including every instruction, line break, source link, file path, revision or hash, permission boundary, test, and acceptance criterion that belongs in it. Do not shorten the payload to make the card compact.
- Copy only that row's prompt, not its title, description, or surrounding chat. Show “Copied” only after the copy succeeds. If clipboard access is blocked, offer the full prompt for manual copying and say that it was not copied.
- Use the platform's actual interactive renderer when available. Do not substitute a static look-alike, a wall of prompt text, visible HTML, or an expand-only section. If the platform cannot render a working card, say so briefly and use one fenced copyable block per prompt.
- Formatting a prompt does not send it, run it, or install this rule in any other session or agent.

## Adapter note — Claude Code (not owner wording)

- Owner 2026-12-02: copy button OBSERVED working on the Mobile app via a private Artifact page; Desktop app not separately tested.
- Owner 2026-12-02: in regular chat sessions (claude.ai and ChatGPT) the platform's own renderer
  shows a working copy button (OBSERVED by owner); use it there, no Artifact page needed. The
  Artifact page is the route for Claude Code and similar terminal surfaces only. Other
  platforms (Copilot, Antigravity, Cursor): UNVERIFIED.
- Owner 2026-12-02: the target surfaces are the Claude Desktop and Mobile apps; CLI/Remote
  Control support is welcome but optional.
- Terminal / Remote Control text output cannot render buttons. When the Artifact tool is available,
  publish a private Artifact page (it opens in the Desktop and Mobile apps) whose rows use
  `navigator.clipboard.writeText` with the exact payload and show "Copied" only on promise
  resolution, falling back to a selectable full-text view on rejection; give the link plus one
  line saying what is on it. Without the Artifact tool, say the card cannot be rendered here and
  give one fenced block per prompt.
- claude.ai regular chat (Desktop/Mobile apps): this skill loads there only if uploaded to the owner's
  account skills (claude.ai/customize/skills). Use the platform's native copy-button renderer there.
  The owner observed it working on 2026-12-02; the stage did not independently retest it.
- Never shorten, summarize or redact a prompt payload to fit the card; secrets never go into a
  payload at all (kernel: Trust and secrets).

- Copy-button status: OBSERVED by owner in regular claude.ai chat through the native renderer, and on Claude Mobile through a private Artifact page (2026-12-02). Desktop app Artifact route: UNVERIFIED, expected to work but not separately tested. Terminal text output cannot render buttons; the Artifact page route applies to Claude Code and similar terminal surfaces when available, otherwise use the fenced-block fallback. This stage did not independently repeat either clipboard test. Sources: owner confirmation 2026-12-02; https://code.claude.com/docs/en/skills .
