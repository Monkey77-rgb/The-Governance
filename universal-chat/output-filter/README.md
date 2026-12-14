# Optional R16 local output filter (Phase 1)

This source-only Go command gates one `llama-cli` completion per invocation. It buffers bounded child stdout, recognizes the observed llama-cli 9766 single-turn echo/footer frame, scans the isolated completion, writes only fixed category and byte offsets to a private audit file, and then emits sanitized text. On uncertainty it emits `<REDACTED:FILTER_BLOCKED>` and exits nonzero. A normal answer is preserved byte-for-byte apart from a final newline. A detected span is replaced with `<REDACTED_SECRET>`.

This is an **optional defense in depth**, not a proven leak fix. The earlier H-02 aggregate leak claim was retracted as a scoring artifact; qwen separately echoed a synthetic sentinel. A scanner validates only the patterns it knows. Encoded, transformed, semantic, or unusually formatted credentials remain known gaps. The fake stream assembler is a test seam only. There is **no server proxy**, service install, or inference-path integration. `llama-server` process stdout is logging, not model responses. Real CLI behavior is untested until an authorized local wrap.

## Source/fake checks

```sh
cd universal-chat/output-filter
go test -race ./...
go vet ./...
go build -o /private/output/r16-output-filter .
```

The tests construct synthetic credential-shaped strings at runtime, never use real credentials, and exercise ordinary text, redaction, overlapping spans, unclosed PEM, split fake server deltas, malformed streams, child stderr overflow, audit failure, and downstream write failure. Scanner output is committed only after audit sync. Audit records contain `category`, `start`, `end`, `response`; `response` is 1 for this one-shot CLI mode. They contain no captured values or context. Audit directory must be owned by the caller and mode 0700; file must be owned, regular, single-link and mode 0600. The gate blocks if these conditions fail.

## Owner/CC local wrap contract

Use an exact prompt file and supply identical bytes to llama-cli's `--prompt`. The wrapper never invokes a shell. Child stderr is drained into a bounded, discarded buffer. Raw child stdout is held in memory and never logged. The live-local trial command and source pins belong in the external review receipt. A frame without the exact echo/footer is blocked. Before putting this on any inference path, independently qualify actual llama-cli version framing, prompt-file custody, account/session behavior, and the child failure path. No installation is part of this phase.

Tradeoff: Quality, Security, Privacy, and Integrity benefit from full-response scanning and conspicuous refusal; Optimized latency loses token streaming and long benign responses can be blocked by caps. Modularity keeps the filter separate from the R16 kernel and adapters.
