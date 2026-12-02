---
name: copy-ready-prompt-cards
description: UCPF-01. Default format whenever asked for a prompt, agent assignment, directive, handoff, or automation prompt meant to be pasted elsewhere — one copy-button card per prompt.
---

# UCPF-01 | Copy-ready prompt cards

Owner rule, added 2026-12-02 at the owner's explicit request. The wording below is the owner's,
verbatim. It is authoritative; the adapter note after it maps it onto codex surfaces.

Use this as the default whenever asked for a prompt, agent assignment, directive, handoff, or automation prompt meant to be pasted elsewhere.

- Use one compact interactive row per distinct prompt. Show a short title and, only if useful, a one-line description on the left. Put a pill-shaped Copy button on the right.
- Keep the full prompt hidden by default. One tap must copy the complete prompt as plain text, including every instruction, line break, source link, file path, revision or hash, permission boundary, test, and acceptance criterion that belongs in it. Do not shorten the payload to make the card compact.
- Copy only that row's prompt, not its title, description, or surrounding chat. Show “Copied” only after the copy succeeds. If clipboard access is blocked, offer the full prompt for manual copying and say that it was not copied.
- Use the platform's actual interactive renderer when available. Do not substitute a static look-alike, a wall of prompt text, visible HTML, or an expand-only section. If the platform cannot render a working card, say so briefly and use one fenced copyable block per prompt.
- Formatting a prompt does not send it, run it, or install this rule in any other session or agent.

## Adapter note — codex (not owner wording)

- Copy-button status: OBSERVED by owner in regular ChatGPT chat through the platform's native renderer on 2026-12-02; use that renderer there. Codex CLI terminal text copy-button status: INFERRED unavailable from the text-only output surface; use one fenced block per prompt where a working card is unavailable. Codex IDE and Codex app copy-button status: UNVERIFIED. Source for Codex CLI text output and IDE/app surfaces: https://developers.openai.com/codex/cli/ and https://developers.openai.com/codex/app/ . This stage did not independently repeat the ChatGPT clipboard test. Official skill-location source: https://developers.openai.com/codex/build-skills .
- Use a verified native interactive renderer if available. Otherwise say so briefly and use one fenced copyable block per prompt. Claim "Copied" only after clipboard success.
