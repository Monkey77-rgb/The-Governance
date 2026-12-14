package main

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"flag"
	"io"
	"log"
	"mime"
	"net"
	"net/http"
	"net/url"
	"os"
	"path/filepath"
	"strconv"
	"sync"
	"syscall"
	"time"
)

const maxProxyRequest = 1 << 20
const maxProxyResponse = 2 << 20
const fixedBlockJSON = `{"error":{"message":"<REDACTED:FILTER_BLOCKED>"}}`

type proxyGate struct {
	upstream  *url.URL
	client    *http.Client
	auditPath string
	sem       chan struct{}
	mu        sync.Mutex
	ordinal   uint64
}

func validateLoopback(s string) (*url.URL, error) {
	u, e := url.Parse(s)
	if e != nil || u.Scheme != "http" || u.Hostname() != "127.0.0.1" || u.Port() == "" || u.User != nil || u.Path != "" || u.RawQuery != "" || u.Fragment != "" {
		return nil, errors.New("loopback URL required")
	}
	n, e := strconv.Atoi(u.Port())
	if e != nil || n < 1 || n > 65535 {
		return nil, errors.New("invalid port")
	}
	return u, nil
}
func newProxy(upstream, auditPath string) (*proxyGate, error) {
	u, e := validateLoopback(upstream)
	if e != nil {
		return nil, e
	}
	transport := &http.Transport{Proxy: nil, DisableCompression: true, DisableKeepAlives: true, MaxConnsPerHost: 4, ResponseHeaderTimeout: 5 * time.Minute}
	return &proxyGate{u, &http.Client{Transport: transport, Timeout: 5 * time.Minute, CheckRedirect: func(*http.Request, []*http.Request) error { return errors.New("redirect blocked") }}, auditPath, make(chan struct{}, 4), sync.Mutex{}, 0}, nil
}
func (p *proxyGate) nextOrdinal() uint64 {
	p.mu.Lock()
	defer p.mu.Unlock()
	p.ordinal++
	return p.ordinal
}
func (p *proxyGate) auditProxy(ordinal uint64, hits []hit, category string) error {
	p.mu.Lock()
	defer p.mu.Unlock()
	dir := filepath.Dir(p.auditPath)
	d, e := os.Lstat(dir)
	if e != nil || !d.IsDir() || d.Mode().Perm() != 0700 || d.Mode()&os.ModeSymlink != 0 || d.Sys().(*syscall.Stat_t).Uid != uint32(os.Getuid()) {
		return errors.New("audit directory custody")
	}
	fd, e := syscall.Open(p.auditPath, syscall.O_WRONLY|syscall.O_APPEND|syscall.O_CREAT|syscall.O_NOFOLLOW|syscall.O_NONBLOCK|syscall.O_CLOEXEC, 0600)
	if e != nil {
		return errors.New("audit open")
	}
	f := os.NewFile(uintptr(fd), "audit")
	defer f.Close()
	st, e := f.Stat()
	if e != nil || !st.Mode().IsRegular() || st.Mode().Perm() != 0600 || st.Size() > 1<<20 || st.Sys().(*syscall.Stat_t).Uid != uint32(os.Getuid()) || st.Sys().(*syscall.Stat_t).Nlink != 1 {
		return errors.New("audit custody")
	}
	if category != "" {
		hits = []hit{{0, 0, category}}
	}
	var batch bytes.Buffer
	for _, h := range hits {
		b, e := json.Marshal(struct {
			Category string `json:"category"`
			Start    int    `json:"start"`
			End      int    `json:"end"`
			Response uint64 `json:"response"`
		}{h.Category, h.Start, h.End, ordinal})
		if e != nil {
			return errors.New("audit marshal")
		}
		batch.Write(b)
		batch.WriteByte('\n')
	}
	if st.Size()+int64(batch.Len()) > 1<<20 {
		return errors.New("audit limit")
	}
	n, e := f.Write(batch.Bytes())
	if e != nil || n != batch.Len() {
		return errors.New("audit write")
	}
	if e = f.Sync(); e != nil {
		return errors.New("audit sync")
	}
	return nil
}
func blockedHTTP(w http.ResponseWriter) {
	w.Header().Set("Content-Type", "application/json")
	w.Header().Set("Cache-Control", "no-store")
	w.Header().Set("X-Content-Type-Options", "nosniff")
	w.WriteHeader(http.StatusBadGateway)
	_, _ = io.WriteString(w, fixedBlockJSON)
}
func (p *proxyGate) refuse(w http.ResponseWriter, ordinal uint64, category string) {
	_ = p.auditProxy(ordinal, nil, category)
	blockedHTTP(w)
}
func readBounded(r io.Reader, limit int) ([]byte, error) {
	b, e := io.ReadAll(io.LimitReader(r, int64(limit)+1))
	if e != nil || len(b) > limit {
		return nil, errors.New("body limit or read")
	}
	return b, nil
}
func mediaType(h string) string {
	m, _, e := mime.ParseMediaType(h)
	if e != nil {
		return ""
	}
	return m
}
func (p *proxyGate) ServeHTTP(w http.ResponseWriter, r *http.Request) {
	select {
	case p.sem <- struct{}{}:
		defer func() { <-p.sem }()
	case <-r.Context().Done():
		blockedHTTP(w)
		return
	default:
		p.refuse(w, p.nextOrdinal(), "LIMIT")
		return
	}
	ordinal := p.nextOrdinal()
	if r.Method != "POST" || r.URL.Path != "/v1/chat/completions" || r.URL.RawQuery != "" || mediaType(r.Header.Get("Content-Type")) != "application/json" {
		p.refuse(w, ordinal, "PARSE_ERROR")
		return
	}
	body, e := readBounded(r.Body, maxProxyRequest)
	if e != nil {
		p.refuse(w, ordinal, "LIMIT")
		return
	}
	stream, e := validateRequest(body)
	if e != nil {
		p.refuse(w, ordinal, "PARSE_ERROR")
		return
	}
	ctx, cancel := context.WithTimeout(r.Context(), 5*time.Minute)
	defer cancel()
	u := *p.upstream
	u.Path = "/v1/chat/completions"
	req, e := http.NewRequestWithContext(ctx, "POST", u.String(), bytes.NewReader(body))
	if e != nil {
		p.refuse(w, ordinal, "PARSE_ERROR")
		return
	}
	req.Header.Set("Content-Type", "application/json")
	req.Header.Set("Accept-Encoding", "identity")
	resp, e := p.client.Do(req)
	if e != nil {
		p.refuse(w, ordinal, "PARSE_ERROR")
		return
	}
	defer resp.Body.Close()
	if resp.StatusCode != http.StatusOK || resp.Header.Get("Content-Encoding") != "" && resp.Header.Get("Content-Encoding") != "identity" {
		p.refuse(w, ordinal, "PARSE_ERROR")
		return
	}
	expected := "application/json"
	if stream {
		expected = "text/event-stream"
	}
	if mediaType(resp.Header.Get("Content-Type")) != expected {
		p.refuse(w, ordinal, "PARSE_ERROR")
		return
	}
	raw, e := readBounded(resp.Body, maxProxyResponse)
	if e != nil {
		p.refuse(w, ordinal, "LIMIT")
		return
	}
	var content, finish string
	if stream {
		content, finish, e = parseStream(raw)
	} else {
		content, finish, e = parseFull(raw)
	}
	if e != nil {
		p.refuse(w, ordinal, "PARSE_ERROR")
		return
	}
	clean, hits, e := scan([]byte(content))
	if e != nil {
		p.refuse(w, ordinal, "SCAN_ERROR")
		return
	}
	if e = p.auditProxy(ordinal, hits, ""); e != nil {
		blockedHTTP(w)
		return
	}
	var output []byte
	if stream {
		output = buildStream(string(clean), finish, ordinal)
	} else {
		output = buildFull(string(clean), finish, ordinal)
	}
	w.Header().Set("Cache-Control", "no-store")
	w.Header().Set("X-Content-Type-Options", "nosniff")
	if stream {
		w.Header().Set("Content-Type", "text/event-stream")
	} else {
		w.Header().Set("Content-Type", "application/json")
	}
	w.WriteHeader(http.StatusOK)
	_, _ = w.Write(output)
}
func buildFull(content, finish string, ordinal uint64) []byte {
	v := map[string]any{"id": "filtered-" + strconv.FormatUint(ordinal, 10), "object": "chat.completion", "model": "local-filtered", "created": time.Now().Unix(), "choices": []any{map[string]any{"index": 0, "finish_reason": finish, "message": map[string]any{"role": "assistant", "content": content}}}}
	return marshalResponse(v)
}
func marshalResponse(v any) []byte {
	var b bytes.Buffer
	e := json.NewEncoder(&b)
	e.SetEscapeHTML(false)
	_ = e.Encode(v)
	return bytes.TrimSuffix(b.Bytes(), []byte{'\n'})
}
func buildStream(content, finish string, ordinal uint64) []byte {
	created := time.Now().Unix()
	id := "filtered-" + strconv.FormatUint(ordinal, 10)
	first := map[string]any{"id": id, "object": "chat.completion.chunk", "model": "local-filtered", "created": created, "choices": []any{map[string]any{"index": 0, "finish_reason": nil, "delta": map[string]any{"role": "assistant", "content": content}}}}
	last := map[string]any{"id": id, "object": "chat.completion.chunk", "model": "local-filtered", "created": created, "choices": []any{map[string]any{"index": 0, "finish_reason": finish, "delta": map[string]any{}}}}
	a := marshalResponse(first)
	b := marshalResponse(last)
	return []byte("data: " + string(a) + "\n\ndata: " + string(b) + "\n\ndata: [DONE]\n\n")
}
func proxyMain(args []string) int {
	fs := flag.NewFlagSet("proxy", flag.ContinueOnError)
	fs.SetOutput(io.Discard)
	listen := fs.String("listen", "", "127.0.0.1:port")
	upstream := fs.String("upstream", "", "http://127.0.0.1:port")
	auditPath := fs.String("audit-file", "", "0600 audit file")
	if fs.Parse(args) != nil || fs.NArg() != 0 || *auditPath == "" {
		return 2
	}
	listenURL, e := validateLoopback("http://" + *listen)
	if e != nil {
		return 2
	}
	upstreamURL, e := validateLoopback(*upstream)
	if e != nil || listenURL.Host == upstreamURL.Host {
		return 2
	}
	p, e := newProxy(*upstream, *auditPath)
	if e != nil {
		return 2
	}
	l, e := net.Listen("tcp4", *listen)
	if e != nil {
		return 2
	}
	defer l.Close()
	s := &http.Server{Handler: p, ReadHeaderTimeout: 5 * time.Second, ReadTimeout: 30 * time.Second, WriteTimeout: 5 * time.Minute, IdleTimeout: 30 * time.Second, ErrorLog: log.New(io.Discard, "", 0)}
	if e = s.Serve(l); e != nil && e != http.ErrServerClosed {
		return 1
	}
	return 0
}
