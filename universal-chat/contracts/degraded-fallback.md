# Degraded Fallback Contract (`universal-chat/contracts/degraded-fallback.md`)

Chat surfaces vary widely in tools, file stores, UI widgets, and telemetry. When a capability is absent or unverified, **fail closed on claims** rather than simulating the missing capability.

| Missing / Unverified Capability | Required Degraded Behavior | Forbidden Behavior |
|---|---|---|
| **File / knowledge retrieval** | Work only from loaded instructions and user-pasted excerpts; mark unread files `UNAVAILABLE (not loaded)`. | Guessing or inventing contents of unloaded repo or skill files. |
| **Context `%` telemetry** | Report `context_pct: UNKNOWN (no surface telemetry)` and use qualitative milestone triggers (UCSC-01 fallback). | Inventing or estimating a context percentage. |
| **Interactive copy-button card UI** | State once that interactive cards cannot render here, then emit **one fenced code block per prompt** with the **full, unmodified payload** (UCPF-01). | Claiming `"Copied"`, simulating a clipboard button, or truncating/summarizing the payload. |
| **Local shell / git / filesystem tools** | Label host/repo state `UNVERIFIED (no local tool)` and provide exact owner-run verification commands. | Fabricating command outputs, file hashes, or execution receipts. |
| **ZDR web search / Firecrawl ZDR** | Refuse to send private paths, hostnames, IPs, repo IDs, or secrets to external search; do **not** weaken privacy by falling back to a non-ZDR scraper. | Leaking private details into external queries or downgrading privacy controls. |
| **Technical enforcement / sandbox** | State plainly that prompt instructions are **governance guidance only**; real enforcement belongs to the host OS, API caller, or platform controls. | Claiming that loading this kernel or skill text enforces sandboxing, permissions, or secret blocking. |
