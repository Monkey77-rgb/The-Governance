package main

import (
	"bytes"
	"encoding/json"
	"fmt"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"testing"
	"time"
)

func fakeRequest(stream bool) []byte {
	b, _ := json.Marshal(map[string]any{"model": "local", "stream": stream, "messages": []any{map[string]any{"role": "user", "content": "a synthetic test"}}, "max_tokens": 64})
	return b
}
func fakeFull(content string) []byte {
	b, _ := json.Marshal(map[string]any{"id": "fake-id", "object": "chat.completion", "model": "local", "choices": []any{map[string]any{"index": 0, "finish_reason": "stop", "message": map[string]any{"role": "assistant", "content": content}}}})
	return b
}
func fakeChunk(id, content string, finish any) string {
	delta := map[string]any{}
	if content != "" {
		delta["content"] = content
	}
	b, _ := json.Marshal(map[string]any{"id": id, "object": "chat.completion.chunk", "choices": []any{map[string]any{"index": 0, "finish_reason": finish, "delta": delta}}})
	return "data: " + string(b) + "\n\n"
}
func fakeSSE(content string) []byte {
	return []byte(fakeChunk("fake-id", content[:len(content)/2], nil) + fakeChunk("fake-id", content[len(content)/2:], nil) + fakeChunk("fake-id", "", "stop") + "data: [DONE]\n\n")
}
func makeGate(t *testing.T, handler http.HandlerFunc) (*proxyGate, string) {
	t.Helper()
	up := httptest.NewServer(handler)
	t.Cleanup(up.Close)
	d := t.TempDir()
	if e := os.Chmod(d, 0700); e != nil {
		t.Fatal(e)
	}
	audit := filepath.Join(d, "audit.jsonl")
	p, e := newProxy(up.URL, audit)
	if e != nil {
		t.Fatal(e)
	}
	return p, audit
}
func invokeGate(p *proxyGate, stream bool) *httptest.ResponseRecorder {
	r := httptest.NewRequest("POST", "http://127.0.0.1/v1/chat/completions", bytes.NewReader(fakeRequest(stream)))
	r.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	p.ServeHTTP(w, r)
	return w
}
func auditRows(t *testing.T, path string) []map[string]any {
	t.Helper()
	b, e := os.ReadFile(path)
	if e != nil {
		t.Fatal("audit absent")
	}
	var rows []map[string]any
	for _, line := range bytes.Split(bytes.TrimSpace(b), []byte{'\n'}) {
		if len(line) == 0 {
			continue
		}
		var m map[string]any
		if json.Unmarshal(line, &m) != nil {
			t.Fatal("audit malformed")
		}
		if len(m) != 4 {
			t.Fatal("audit has extra fields")
		}
		rows = append(rows, m)
	}
	return rows
}
func TestProxyFullAndStream(t *testing.T) {
	for _, stream := range []bool{false, true} {
		t.Run(fmt.Sprint(stream), func(t *testing.T) {
			secret := fakePEM()
			content := "before " + secret + " after"
			p, audit := makeGate(t, func(w http.ResponseWriter, r *http.Request) {
				if r.Header.Get("Authorization") != "" {
					t.Error("authorization forwarded")
				}
				if stream {
					w.Header().Set("Content-Type", "text/event-stream")
					_, _ = w.Write(fakeSSE(content))
				} else {
					w.Header().Set("Content-Type", "application/json")
					_, _ = w.Write(fakeFull(content))
				}
			})
			w := invokeGate(p, stream)
			if w.Code != 200 || strings.Contains(w.Body.String(), secret) || !strings.Contains(w.Body.String(), redacted) {
				t.Fatalf("proxy output not redacted: status=%d length=%d raw_present=%v placeholder_present=%v", w.Code, w.Body.Len(), strings.Contains(w.Body.String(), secret), strings.Contains(w.Body.String(), redacted))
			}
			if stream {
				got, _, e := parseStream(w.Body.Bytes())
				if e != nil || got != "before "+redacted {
					t.Fatal("rebuilt stream invalid")
				}
			} else {
				got, _, e := parseFull(w.Body.Bytes())
				if e != nil || got != "before "+redacted {
					t.Fatal("rebuilt JSON invalid")
				}
			}
			rows := auditRows(t, audit)
			if len(rows) != 1 || rows[0]["category"] != "FAKE_SENTINEL" || rows[0]["response"] != float64(1) {
				t.Fatal("audit category/ordinal")
			}
		})
	}
}
func TestProxyOrdinaryUnchanged(t *testing.T) {
	content := "  ordinary text  "
	p, audit := makeGate(t, func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		_, _ = w.Write(fakeFull(content))
	})
	w := invokeGate(p, false)
	got, _, e := parseFull(w.Body.Bytes())
	if e != nil || w.Code != 200 || got != content {
		t.Fatal("ordinary response changed")
	}
	if len(auditRows(t, audit)) != 0 {
		t.Fatal("unneeded audit rows")
	}
}
func TestProxyRefusalsAndRecovery(t *testing.T) {
	secret := fakeKey()
	cases := []struct {
		name, ctype, encoding string
		status                int
		body                  []byte
		stream                bool
	}{
		{"upstream status", "application/json", "", 503, fakeFull(secret), false},
		{"wrong content type", "text/plain", "", 200, fakeFull(secret), false},
		{"gzip", "application/json", "gzip", 200, fakeFull(secret), false},
		{"duplicate key", "application/json", "", 200, []byte(`{"object":"chat.completion","object":"x"}`), false},
		{"invalid UTF8", "application/json", "", 200, []byte{0xff, 0xfe}, false},
		{"oversize", "application/json", "", 200, bytes.Repeat([]byte{'x'}, maxProxyResponse+1), false},
		{"missing done", "text/event-stream", "", 200, []byte(fakeChunk("id", secret, nil) + fakeChunk("id", "", "stop")), true},
		{"wrong stream type", "application/json", "", 200, fakeFull(secret), true},
		{"unknown field", "application/json", "", 200, []byte(`{"object":"chat.completion","choices":[],"raw_secret":"x"}`), false},
		{"other content field", "application/json", "", 200, []byte(`{"object":"chat.completion","choices":[{"index":0,"finish_reason":"stop","message":{"role":"assistant","content":"ok","reasoning_content":"hidden"}}]}`), false},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			p, _ := makeGate(t, func(w http.ResponseWriter, r *http.Request) {
				w.Header().Set("Content-Type", tc.ctype)
				if tc.encoding != "" {
					w.Header().Set("Content-Encoding", tc.encoding)
				}
				w.WriteHeader(tc.status)
				_, _ = w.Write(tc.body)
			})
			w := invokeGate(p, tc.stream)
			if w.Code != 502 || w.Body.String() != fixedBlockJSON || strings.Contains(w.Body.String(), secret) {
				t.Fatal("refusal leaked or wrong status")
			}
		})
	}
	good := false
	p, _ := makeGate(t, func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		if !good {
			_, _ = w.Write([]byte("invalid"))
		} else {
			_, _ = w.Write(fakeFull("safe"))
		}
	})
	if w := invokeGate(p, false); w.Code != 502 {
		t.Fatal("bad response allowed")
	}
	good = true
	if w := invokeGate(p, false); w.Code != 200 {
		t.Fatal("next response stayed blocked")
	}
}
func TestProxyAuditFailure(t *testing.T) {
	p, _ := makeGate(t, func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		_, _ = w.Write(fakeFull(fakeKey()))
	})
	p.auditPath = filepath.Join(t.TempDir(), "missing", "audit")
	w := invokeGate(p, false)
	if w.Code != 502 || w.Body.String() != fixedBlockJSON {
		t.Fatal("audit failure passed response")
	}
}
func TestProxyConcurrentOrdinals(t *testing.T) {
	p, audit := makeGate(t, func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		_, _ = w.Write(fakeFull(fakeKey()))
	})
	var wg sync.WaitGroup
	results := make([]int, 4)
	for i := range results {
		wg.Add(1)
		go func(i int) { defer wg.Done(); results[i] = invokeGate(p, false).Code }(i)
	}
	wg.Wait()
	for _, code := range results {
		if code != 200 {
			t.Fatal("concurrent request refused")
		}
	}
	rows := auditRows(t, audit)
	if len(rows) != 4 {
		t.Fatal("audit row count")
	}
	seen := map[float64]bool{}
	for _, row := range rows {
		n := row["response"].(float64)
		if seen[n] {
			t.Fatal("duplicate ordinal")
		}
		seen[n] = true
	}
}

func TestProxyRejectRequestAndLoopback(t *testing.T) {
	for _, u := range []string{"http://0.0.0.0:8080", "http://localhost:8080", "https://127.0.0.1:8080", "http://127.0.0.1:8080/path", "http://127.0.0.1:99999"} {
		if _, e := validateLoopback(u); e == nil {
			t.Fatal("unsafe URL accepted")
		}
	}
	p, _ := makeGate(t, func(w http.ResponseWriter, r *http.Request) { t.Error("invalid request reached upstream") })
	cases := [][]byte{[]byte(`{"model":"local","messages":[],"stream":false}`), []byte(`{"model":"local","model":"other","messages":[]}`), []byte(`{"model":"local","messages":[{"role":"user","content":"safe"}],"tool_choice":"auto"}`), []byte(`{"model":"local","messages":[{"role":"user","content":"safe"}],"stream":null}`), bytes.Repeat([]byte{'x'}, maxProxyRequest+1)}
	for _, body := range cases {
		r := httptest.NewRequest("POST", "http://127.0.0.1/v1/chat/completions", bytes.NewReader(body))
		r.Header.Set("Content-Type", "application/json")
		w := httptest.NewRecorder()
		p.ServeHTTP(w, r)
		if w.Code != 502 || w.Body.String() != fixedBlockJSON {
			t.Fatal("invalid request not blocked")
		}
	}
}

type failingResponseWriter struct {
	writes int
	header http.Header
	status int
}

func (w *failingResponseWriter) Header() http.Header {
	if w.header == nil {
		w.header = make(http.Header)
	}
	return w.header
}
func (w *failingResponseWriter) WriteHeader(code int) { w.status = code }
func (w *failingResponseWriter) Write(p []byte) (int, error) {
	w.writes++
	return 0, fmt.Errorf("closed")
}
func TestProxyClientWriteFailureAndTimeout(t *testing.T) {
	p, _ := makeGate(t, func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		_, _ = w.Write(fakeFull("safe"))
	})
	r := httptest.NewRequest("POST", "http://127.0.0.1/v1/chat/completions", bytes.NewReader(fakeRequest(false)))
	r.Header.Set("Content-Type", "application/json")
	w := &failingResponseWriter{}
	p.ServeHTTP(w, r)
	if w.writes != 1 || w.status != 200 {
		t.Fatal("client failure retried")
	}
	slow, _ := makeGate(t, func(w http.ResponseWriter, r *http.Request) {
		time.Sleep(50 * time.Millisecond)
		w.Header().Set("Content-Type", "application/json")
		_, _ = w.Write(fakeFull("safe"))
	})
	slow.client.Timeout = 5 * time.Millisecond
	if result := invokeGate(slow, false); result.Code != 502 || result.Body.String() != fixedBlockJSON {
		t.Fatal("timeout passed raw response")
	}
}

func TestPinnedStreamUsageAndMalformed(t *testing.T) {
	usage := `data: {"id":"fake-id","object":"chat.completion.chunk","choices":[],"usage":{"completion_tokens":1,"prompt_tokens":2,"total_tokens":3}}` + "\n\n"
	good := []byte(fakeChunk("fake-id", "safe", nil) + fakeChunk("fake-id", "", "stop") + usage + "data: [DONE]\n\n")
	content, finish, e := parseStream(good)
	if e != nil || content != "safe" || finish != "stop" {
		t.Fatal("pinned usage chunk refused")
	}
	bad := []string{
		fakeChunk("fake-id", "safe", nil) + fakeChunk("different", "", "stop") + "data: [DONE]\n\n",
		fakeChunk("fake-id", "safe", nil) + fakeChunk("fake-id", "", "stop") + usage + usage + "data: [DONE]\n\n",
		fakeChunk("fake-id", "safe", nil) + fakeChunk("fake-id", "", "stop") + "data: [DONE]\n\ndata: [DONE]\n\n",
		`data: {"id":"fake-id","object":"chat.completion.chunk","choices":[],"usage":null}` + "\n\ndata: [DONE]\n\n",
		`data: {"id":"fake-id","id":"other","object":"chat.completion.chunk","choices":[]}` + "\n\ndata: [DONE]\n\n",
	}
	for _, s := range bad {
		if _, _, e := parseStream([]byte(s)); e == nil {
			t.Fatal("malformed stream accepted")
		}
	}
}
