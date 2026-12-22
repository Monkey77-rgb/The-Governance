# GPT-6 Sol — Optional Model Profile

**Optional profile:** Read on demand when the active Codex/OpenAI model is `gpt-6-sol`. Adapts methods only; never selects or changes your model, effort, permissions, or controls.

## Vendor's suggested starting effort & limits
- Model ID: `gpt-6-sol` (built for complex coding and agentic workflows; OpenAI notes `gpt-6.1-sol` is a newer Sol model).
- Supported `reasoning.effort`: `none`, `low`, `medium` (default), `high`, `xhigh`, `max`.
- Context window: `1,050,000` tokens (`922,000` max input, `128,000` max output); knowledge cutoff April 20, 2026; supports text + image input and text output.

## Documented API & tool behavior
- **Endpoint for tools:** Use the Responses API for built-in tools (`web_search`, `file_search`, `image_generation`, `code_interpreter`, `hosted_shell`, `apply_patch`, `skills`, `computer_use`, `mcp`, `tool_search`) and function calling with reasoning enabled.
- **Chat Completions constraint:** Chat Completions supports function calling ONLY when `reasoning_effort` is set to `none`.
- **Long-context cost boundary:** Vendor documents higher rates above `272K` input tokens (2x input/cache, 1.5x output); keep prompts and context scoped when possible.
- **Prompting discipline:** Keep durable repo rules in `AGENTS.md`, provide clear Goal / Context / Constraints / Done-when criteria, and verify changes with real builds/tests.

Source (read 2026-12-21): https://developers.openai.com/api/docs/models/gpt-6-sol
