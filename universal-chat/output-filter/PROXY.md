# Optional Phase 2 localhost HTTP response gate

This optional proxy supports a **narrow plain-text** subset of llama.cpp build 9766 (`035cd8f9a6dda9cd0224b07d3df2dc95f7a3a31e`) `POST /v1/chat/completions`: one choice, non-streaming JSON or streaming SSE. Its binary is the same Go command as Phase 1, invoked with `proxy --listen 127.0.0.1:PORT --upstream http://127.0.0.1:PORT --audit-file PATH`. The `proxy` entry point is guarded by the exact first argument; existing CLI source files and all adapters remain unchanged. The proxy reuses Phase 1's `scan` detector directly.

The proxy holds the entire bounded upstream response until the plain-text assistant completion is parsed, scanned, and its audit record is synced. It constructs fresh JSON or fresh SSE with sanitized content. No upstream response header, raw JSON object, prompt, or delta is passed through. A split secret across SSE events is scanned after assembly. Unknown JSON keys, duplicate keys, bad UTF-8, non-200 status, malformed or unterminated SSE, unexpected content type or content encoding, unsupported tool/reasoning/logprobs/multimodal/multi-choice shapes, timeouts, limits, and audit failures return HTTP 502 with only `<REDACTED:FILTER_BLOCKED>` inside a fixed JSON error envelope. The next request is independent. A broken client write is not retried.

The listener and upstream must be literal `127.0.0.1`; the proxy has no remote endpoint mode. Only the one endpoint is routed. It forwards the bounded request body to the fixed upstream without Authorization or cookies and does not log prompts or captured output. A caller with local host access may still reach a loopback listener; this is **not local-user isolation**. Do not place this on a production inference path without a separate deployment review. The installed server binary version and hash must be checked before a live compatibility test. The current parser profile does not support tool calls, reasoning fields, multi-choice, non-text messages, or response extensions.

The audit file follows Phase 1 custody rules: owner-owned 0700 directory, regular single-link 0600 file opened no-follow, bounded size, synced before safe output. Each row contains only fixed category, original completion byte offsets, and a monotonic local response ordinal. No values, excerpts, hashes, paths, prompts, URLs, headers, or raw bodies are logged.

## Source/fake checks

```sh
cd universal-chat/output-filter
go test -race ./...
go vet ./...
go build -o /private/artifact/r16-output-filter .
```

Tests use fake local HTTP upstreams and synthetic strings assembled at runtime. They cover ordinary pass-through, JSON/SSE redaction, split-event secrets, refusal paths, next-request recovery, audit custody failure, client write failure, and concurrent audit ordinals. No test starts `llama-server` or invokes a model. The later Desktop live check is separately authorized and run by CC MOC; server/proxy installation is held.

This is pattern-based **defense in depth**. A scanner only validates the patterns it knows. Encoded, transformed, and semantic secrets remain **KNOWN GAPS**. Full-response buffering also costs token streaming latency and can block long benign answers at the configured limits.

Pinned source: [llama.cpp server README at 035cd8f9a6](https://github.com/ggml-org/llama.cpp/blob/035cd8f9a6/tools/server/README.md), [server-task.cpp at 035cd8f9a6](https://github.com/ggml-org/llama.cpp/blob/035cd8f9a6/tools/server/server-task.cpp), [server test utility at 035cd8f9a6](https://github.com/ggml-org/llama.cpp/blob/035cd8f9a6/tools/server/tests/utils.py). These describe the supported response subset; compatibility with other versions is untested.
