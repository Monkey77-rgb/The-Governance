# GPT-6.3 Astra — Codex

**Optional profile:** Read only when this model is active. It adapts methods; it does not select a model or effort.
**Source status:** Official OpenAI model documentation, read 2026-12-21. Vendor claim.

## Vendor documented behavior
- Flagship model for coding, visual design, and professional work; OpenAI describes it as solving harder problems with less back-and-forth.
- Migrating from GPT-6.2 Astra: switch the model ID to `gpt-6.3-astra`, keep compatible API settings, and remove unsupported Pro/Ultrafast mode fields.
- Supports text and image input, text output, persistent reasoning, audio/video understanding, tools, function calling, structured outputs, and the Responses API.
- 1,050,000 context; 922,000 max input; 128,000 max output for the API model page.

## Adaptation
- Use the broad, auditable planning and verification style this doctrine already requires.
- Keep exact scope, parallelize independent reads, and verify diffs/tests before completion.
- Do not infer persistent-reasoning or ultrafast availability in a surface that does not document it.
- Preserve the selected effort/reasoning setting; these are vendor starting points, not overrides.

Source: https://developers.openai.com/api/docs/guides/latest-model/gpt-6.3-astra (read 2026-12-21).
