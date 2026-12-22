# GPT-6.2 Sol — Codex

**Optional profile:** Read only when this model is active. Vendor claims remain claims, not local measurements.

## Vendor documented behavior
- Go-to model for everyday coding and agent-scale work.
- Text/image input and text output.
- Supports tools and subagent delegation through the Responses API.
- API context is 1,050,000 tokens with 922,000 max input and 128,000 max output.

## Adaptation
- Start with medium/high only if the selected task is complex; do not raise effort on this profile's behalf.
- Prefer concise, complete task decomposition and a final real check.
- Keep tool calls bounded and verify after every consequential edit.

Source: OpenAI model page `https://developers.openai.com/api/docs/models/gpt-6.2-sol`, private-browser fetch human mode 2026-12-21.
