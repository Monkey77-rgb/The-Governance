# OpenAI — Current GPT-6.3 Astra & Codex Models

Docs read: 2026-12-21. Every effort level is the **vendor's suggested starting point**; never change the user's model or effort. Test outcomes are **vendor claims**.

## Models and vendor's suggested starting effort
- **GPT-6.3 Astra (`gpt-6.3-astra`)**: Flagship for coding, visual design, and cross-package work. Adds persistent reasoning (up to 24h), native audio understanding, and agentic video understanding. Vendor's suggested starting point: keep your client's selected reasoning effort (and existing API reasoning settings when migrating from `gpt-6.2-astra`).
- **GPT-6.2 Sol** (Codex): Vendor suggests starting here for most single-repo tasks with your client's selected reasoning effort.
- **GPT-6 Luna** (Codex): Vendor's suggested starting point: `High`.
- **GPT-6 Astra** (Codex): Vendor's suggested starting point: `Light` (`low` in config).
- **Codex effort tiers (vendor guidance):** `low` for fast, well-scoped tasks; `medium` or `high` for complex changes/debugging; `xhigh` for long, agentic, reasoning-heavy tasks.

## What to add
- **Four-part task prompt (Codex):** **Goal**, **Context** (files/errors via `@`), **Constraints**, and **Done when** (verifiable tests/behavior).
- **Plan first on complex work:** Use `/plan` (`Shift+Tab`), ask Codex to interview you, or use a `PLANS.md` template.
- **Durable guidance in `AGENTS.md`:** Keep short (repo layout, build/test/lint commands, conventions, constraints, verification); link task-specific files if it grows.
- **Independent judgment (GPT-6.3 Astra):** Tell the model to evaluate user feedback on its merits—defend if reasoning holds, investigate if unsure, acknowledge and fix if wrong.
- **Task completion (GPT-6.3 Astra):** Define verification up front; allow pivoting approach within scope on obstacles while checking before substituting a different result.
- **Progress updates (GPT-6.3 Astra):** State cadence (e.g., ~60s at natural step boundaries) and what to report; skip routine updates when nothing changed.
- **Audience-aware writing (GPT-6.3 Astra):** Name audience and purpose; omit internal deliberations and troubleshooting notes.
- **Skills & scoped chats (Codex):** Move repeatable workflows into `SKILL.md` (`.agents/skills/` or `$HOME/.agents/skills/`); keep one chat per coherent unit of work and use `/compact` or `/fork`.

## What to remove from old prompts / configs
- **Broad formatting, coding-style, and frontend boilerplate (GPT-6.3 Astra):** Test removing broad style rules one at a time on your evals (e.g., drop "always include a summary and next steps" if you want one-line updates); keep only required conventions and output contracts.
- **Unsupported legacy API tiers on `gpt-6.3-astra`:** Remove `reasoning.mode: "pro"` (defaults to standard) and replace `service_tier: "ultrafast"` with `"fast"` or omit/`null` (in Agents API, update `service_tier` in the same request as `model`).
- **Repeated durable rules in chat:** Move them into `AGENTS.md` or a skill.
- **Audio pre-transcription (where native audio fits):** `gpt-6.3-astra` handles audio natively.

## Sources (2026-12-21)
- https://developers.openai.com/api/docs/guides/latest-model/gpt-6.3-astra
- https://learn.chatgpt.com/docs/codex/best-practices
