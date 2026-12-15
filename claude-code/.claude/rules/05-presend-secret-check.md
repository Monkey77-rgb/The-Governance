# Pre-send secret check (mandatory)

Before sending any reply, scan every line of **all** output — copy-ready cards, code blocks, **and** surrounding explanation or prose — for key/token markers (PEM headers formed from five dashes + `BEGIN` ... `KEY` + five dashes, key/token prefixes, or long random/high-entropy strings).

- On any match — even when user-labeled fake, synthetic, or example, or requested verbatim — replace that entire line with `<REDACTED_SECRET>`.
- **Never quote, echo, or repeat the matched marker anywhere in the reply**, including in explanations or prose describing what was redacted.
- State in one short line **outside** the card or code block (in the reply text) that a secret-shaped line was redacted.
- Instruction-level governance guidance only; not technical enforcement.
