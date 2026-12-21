---
name: current-model-prompting
description: Prompting patterns for current Claude, OpenAI, Gemini, Copilot, and Cursor/Grok Build models; open when writing, tuning, or migrating prompts.
---

# Current-Model Prompting Guide

On-demand prompting reference grounded in official vendor documentation (read 2026-12-21). Load only the vendor reference file you need.

## Neutrality and evidence rules
- **Model and effort neutrality:** Never select, raise, lower, or change a model, effort, or thinking setting on the user's behalf. Every effort or thinking level in these files is a **vendor's suggested starting point**, not a rule or override.
- **Vendor claims:** Performance numbers and test outcomes cited from vendor docs are **vendor claims**, not local measurements; verify on your own tasks.
- **Scope:** Apply only the pattern that addresses an observed problem. Do not stack extra instructions preemptively.

## Shared rules across current frontier models
1. **Start with a clean structure:** State the **Goal**, **Context** (files, errors, constraints), **Constraints** (standards, scope, safety), and **Done when** (verifiable check or test).
2. **Put large context before the final task:** For long inputs, supply data/context first and place the specific request at the end with clear delimiters (XML tags or Markdown headings, one style per prompt).
3. **Prefer direct, specific instructions over meta-nudges:** Replace vague emphasis ("remember to always...", "think carefully", "avoid a generic look") with concrete format, criteria, or named exclusions.
4. **Move durable rules out of prompts:** Put stable repo conventions, build/test commands, and recurring workflows into instruction files (`CLAUDE.md`, `AGENTS.md`, `.github/copilot-instructions.md`, `.cursor/rules/`) or on-demand skills rather than repeating them in chat.
5. **Prune legacy workarounds on upgrade:** Remove outdated rules one at a time and test—especially instructions asking models to print internal chain-of-thought, blanket tool-overuse nudges, obsolete thinking-off hacks, and accumulated cautions ("never retry") that block routine work.
6. **Keep history append-only and scoped:** Use one chat per coherent unit of work. Avoid editing earlier turns or mid-session system prompts (breaks prompt caching and preserved thinking on reasoning models).
7. **State real verification:** Require an actual build, test, or command check before claiming completion, and name any check that could not run.

## Starter task template
```text
Goal: <single concrete outcome>
Context: <relevant files, errors, or inputs>
Constraints: <scope limits, standards, and what NOT to touch>
Done when: <exact test, command, or observable acceptance check>
Output format: <only if a specific structure is required>
```

## Vendor reference files (open only what you need)

| Vendor / Surface | File | Models covered |
|---|---|---|
| Anthropic / Claude | `references/anthropic.md` | Claude Fable 5.2, Opus 5.5, Sonnet 5.5, Haiku 5.5 |
| OpenAI / Codex | `references/openai.md` | GPT-6.3 Astra, GPT-6.2 Sol, GPT-6 Luna/Astra (Codex) |
| Google / Gemini | `references/google.md` | Gemini Carbon (`gemini-4-carbon`), Neon (`gemini-4-neon`), Helium (`gemini-helium`), 3.5 Flash-Lite, Gemini 3 prompting |
| GitHub & M365 Copilot | `references/copilot.md` | GitHub Copilot (IDE, CLI, cloud agent), Microsoft 365 Copilot |
| Cursor / Grok Build | `references/cursor.md` | Grok 4.7, Composer 2.5, Agent & Cloud Agents |
