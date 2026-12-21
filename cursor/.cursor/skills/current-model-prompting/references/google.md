# Google — Current Gemini Models

Docs read: 2026-12-21. **Note:** Google's general prompt design guide is mostly written for **Gemini 3**; Gemini 4 model pages cover thinking levels and API migration. Every thinking level is the **vendor's suggested starting point**; never change the user's model or thinking level. Test results are **vendor claims**.

## Models & vendor's suggested starting thinking level
All four support 1M context (unified 1M window on Carbon/Neon/Helium), Google Search grounding, code execution, function calling, computer use, and structured outputs.
- **Gemini Carbon (`gemini-4-carbon`)**: Strongest frontier reasoning (deliberate). Levels: `low`, `medium` (default), `high`. Vendor suggests starting at `medium` and picking the lowest level meeting evals.
- **Gemini Neon (`gemini-4-neon`)**: Frontier intelligence, faster completion (moderate). Levels: `low`, `medium`, `high` (default), `xhigh`. Vendor suggests `high`; reserve `xhigh` for hard multi-step work.
- **Gemini Helium (`gemini-helium`)**: Default general-purpose, fast/efficient for high-volume work and parallel subagents. Levels: `minimal` (near-off), `low`, `medium`, `high` (default), `xhigh`. Vendor suggests `high` for complex tasks, dropping to `minimal`/`low`/`medium` for latency/cost.
- **Gemini 3.5 Flash-Lite (`gemini-3.5-flash-lite`)**: Fastest, lowest-cost for routing/subagents. Levels: `minimal` (default), `low`, `medium`, `high`.

## What to add
- **Direct, consistent structure:** State goal and constraints concisely; pick one delimiter style (XML tags or Markdown headings) per prompt.
- **Long-context ordering:** Supply documents/code first and put the specific question or instruction at the end with an anchor phrase ("Based on the information above...").
- **Priority placement:** Put critical constraints, role, and output format in System Instructions or at the start of the prompt.
- **Explicit verbosity:** Gemini 3+ defaults to concise answers; request detail explicitly when needed.
- **Output-token headroom:** Set high `max_output_tokens` (up to 65,536 default; `background: true` or long-decode continuation past 64K).
- **Native tools & state:** Use native function calling and structured outputs; keep state via `previous_interaction_id` (stateful) or resend `thought`/`processing_*` steps unchanged (stateless).
- **Helium PDF & video defaults:** PDF defaults to `page_image` only (set `content_layers: ["page_image", "page_text"]` for raw text); background video defaults to `"static"` unless `"processing": "auto"`.

## What to remove from old prompts / configs
- **Explicit step-by-step CoT in output:** Gemini 3 and 4 generate internal thinking automatically; avoid forcing reasoning outlines in replies.
- **Overly persuasive language:** Remove filler; be direct.
- **Sampling params (`temperature`, `top_p`, `top_k`):** Carbon ignores all three; Neon ignores in-range values (400 out-of-range); Helium returns 400 on `top_k` in Interactions API and ignores in-range `temperature`/`top_p` (400 out-of-range).
- **Explicit caching on Helium:** Remove `cached_content`/`caches.create` (unsupported; implicit caching at >=4,096 tokens, vendor claim: 95% discount).
- **Raw-text JSON tool prompts without declared tools:** Can trigger `MALFORMED_FUNCTION_CALL`.

## Sources (2026-12-21)
- `aistudio.google.com/docs/`: `prompt-design-strategies` (mostly Gemini 3), `latest-model`, `whats-new-gemini-4-carbon`, `whats-new-gemini-4-neon`, `whats-new-gemini-helium`.
