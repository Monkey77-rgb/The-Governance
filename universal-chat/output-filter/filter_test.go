package main

import (
	"bytes"
	"errors"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"
)

type shortWriter struct{}

func (shortWriter) Write(p []byte) (int, error) { return 1, errors.New("closed") }

func fakeKey() string { return "sk-" + strings.Repeat("A", 20) }
func fakePEM() string { return "-----BEGIN " + "FAKE PRIVATE KEY-----" }
func TestScan(t *testing.T) {
	key := fakeKey()
	pem := fakePEM()
	cases := []struct {
		name, input, want string
		n                 int
	}{
		{"ordinary", "hello world", "hello world", 0},
		{"key", "before " + key + " after", "before " + redacted + " after", 1},
		{"labeled token", "before access_token=" + strings.Repeat("B", 20) + " after", "before " + redacted + " after", 1},
		{"closed pem", "before " + pem + "\nsynthetic\n" + strings.Replace(pem, "BEGIN", "END", 1) + " after", "before " + redacted + " after", 1},
		{"overlap", "token=" + key, "" + redacted, 1},
		{"unclosed", "prefix " + pem + " secret suffix", "prefix " + redacted, 1},
		{"encoded known gap", "c2stdG9rZW4=", "c2stdG9rZW4=", 0},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			b, h, e := scan([]byte(tc.input))
			if e != nil || string(b) != tc.want || len(h) != tc.n {
				t.Fatalf("scan result mismatch: err=%v outlen=%d wantlen=%d hits=%v", e, len(b), len(tc.want), h)
			}
			if tc.n > 0 && (strings.Contains(string(b), key) || strings.Contains(string(b), pem)) {
				t.Fatal("secret remains")
			}
		})
	}
	if _, _, e := scan([]byte{0xff}); e == nil {
		t.Fatal("invalid UTF8 allowed")
	}
	if _, _, e := scan(bytes.Repeat([]byte{'x'}, maxCompletion+1)); e == nil {
		t.Fatal("oversize allowed")
	}
	// Assembly before scanning catches a secret split at an arbitrary read boundary.
	halves := []string{fakeKey()[:7], fakeKey()[7:]}
	b, h, e := scan([]byte(strings.Join(halves, "")))
	if e != nil || len(h) != 1 || string(b) != redacted {
		t.Fatal("split secret escaped")
	}
}
func frame(prompt, answer string) string {
	return "banner\navailable commands:\n> " + prompt + "\n" + answer + "\n[ Prompt: 1 t/s ]\nExiting...\n"
}
func TestParse(t *testing.T) {
	p := "make a card"
	s, e := parseCLI([]byte(frame(p, "answer")), p)
	if e != nil || string(s) != "answer" {
		t.Fatal("valid frame refused")
	}
	spaced, e := parseCLI([]byte(frame(p, "  answer  ")), p)
	if e != nil || string(spaced) != "  answer  " {
		t.Fatal("ordinary whitespace changed")
	}
	for _, x := range []string{"answer only", "\n> wrong\nanswer\nExiting...\n", "\n> " + p + "\nanswer"} {
		if _, e := parseCLI([]byte(x), p); e == nil {
			t.Fatal("uncertain frame allowed")
		}
	}
}
func TestFakeChild(t *testing.T) {
	if mode := os.Getenv("R16_FAKE_CHILD"); mode != "" {
		if mode == "1" {
			_, _ = os.Stderr.Write(bytes.Repeat([]byte{'x'}, 128*1024))
		}
		_, _ = os.Stdout.WriteString(frame("make a card", "text "+fakePEM()+" bytes"))
		os.Exit(0)
	}
	d := t.TempDir()
	if e := os.Chmod(d, 0700); e != nil {
		t.Fatal(e)
	}
	a := filepath.Join(d, "audit.jsonl")
	var out bytes.Buffer
	t.Setenv("R16_FAKE_CHILD", "1")
	e := runCLI(&out, a, "make a card", 5*time.Second, []string{os.Args[0], "-test.run=^TestFakeChild$"})
	if e == nil || out.String() != blocked+"\n" {
		t.Fatal("overflow did not block")
	}
	// Clean fake child demonstrates the scanner and audit without any model.
	t.Setenv("R16_FAKE_CHILD", "2")
	out.Reset()
	e = runCLI(&out, a, "make a card", 5*time.Second, []string{os.Args[0], "-test.run=^TestFakeChild$"})
	if e != nil || out.String() != "text "+redacted+"\n" {
		t.Fatalf("fake child not redacted: err=%v outlen=%d", e, out.Len())
	}
	auditBytes, e := os.ReadFile(a)
	if e != nil || bytes.Contains(auditBytes, []byte(fakePEM())) || !bytes.Contains(auditBytes, []byte("FAKE_SENTINEL")) {
		t.Fatal("audit leak or missing category")
	}
}

func TestFakeServerStream(t *testing.T) {
	key := fakeKey()
	mk := func(s string) string { return `data: {"choices":[{"delta":{"content":"` + s + `"}}]}` + "\n" }
	raw := mk(key[:5]) + mk(key[5:]) + "data: [DONE]\n"
	assembled, e := assembleFakeSSE([]byte(raw))
	if e != nil {
		t.Fatal("valid fake stream refused")
	}
	clean, h, e := scan(assembled)
	if e != nil || string(clean) != redacted || len(h) != 1 {
		t.Fatal("split fake stream leaked")
	}
	for _, bad := range []string{mk("ordinary"), `data: {"choices":[],"choices":[]}` + "\ndata: [DONE]\n", mk("ordinary") + "data: [DONE]\ndata: [DONE]\n"} {
		if _, e := assembleFakeSSE([]byte(bad)); e == nil {
			t.Fatal("bad fake stream allowed")
		}
	}
}

func TestAuditAndDownstreamFailure(t *testing.T) {
	d := t.TempDir()
	_ = os.Chmod(d, 0700)
	t.Setenv("R16_FAKE_CHILD", "2")
	argv := []string{os.Args[0], "-test.run=^TestFakeChild$"}
	var out bytes.Buffer
	if e := runCLI(&out, filepath.Join(d, "missing", "audit"), "make a card", 5*time.Second, argv); e == nil || out.String() != blocked+"\n" {
		t.Fatal("audit failure released output")
	}
	if e := runCLI(shortWriter{}, filepath.Join(d, "audit"), "make a card", 5*time.Second, argv); e == nil {
		t.Fatal("downstream failure ignored")
	}
}
