package main

import (
	"context"
	"encoding/json"
	"errors"
	"flag"
	"fmt"
	"io"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"syscall"
	"time"
)

const maxRaw = 2 << 20

type capture struct {
	b        []byte
	cap      int
	overflow bool
}

func (c *capture) Write(p []byte) (int, error) {
	n := len(p)
	room := c.cap - len(c.b)
	if room > 0 {
		if room > n {
			room = n
		}
		c.b = append(c.b, p[:room]...)
	}
	if n > room {
		c.overflow = true
	}
	return n, nil
}

type event struct {
	Category string `json:"category"`
	Start    int    `json:"start"`
	End      int    `json:"end"`
	Response int    `json:"response"`
}

func audit(path string, hits []hit, category string) error {
	dir := filepath.Dir(path)
	d, err := os.Lstat(dir)
	if err != nil || !d.IsDir() || d.Mode().Perm() != 0700 || d.Mode()&os.ModeSymlink != 0 || d.Sys().(*syscall.Stat_t).Uid != uint32(os.Getuid()) {
		return errors.New("audit directory custody")
	}
	fd, err := syscall.Open(path, syscall.O_WRONLY|syscall.O_APPEND|syscall.O_CREAT|syscall.O_NOFOLLOW|syscall.O_NONBLOCK|syscall.O_CLOEXEC, 0600)
	if err != nil {
		return errors.New("audit open")
	}
	f := os.NewFile(uintptr(fd), "audit")
	defer f.Close()
	st, err := f.Stat()
	if err != nil || !st.Mode().IsRegular() || st.Mode().Perm() != 0600 || st.Size() > 1<<20 || st.Sys().(*syscall.Stat_t).Uid != uint32(os.Getuid()) || st.Sys().(*syscall.Stat_t).Nlink != 1 {
		return errors.New("audit file custody")
	}
	if category != "" {
		hits = []hit{{0, 0, category}}
	}
	for _, h := range hits {
		b, _ := json.Marshal(event{h.Category, h.Start, h.End, 1})
		b = append(b, '\n')
		n, e := f.Write(b)
		if e != nil || n != len(b) {
			return errors.New("audit write")
		}
	}
	if err = f.Sync(); err != nil {
		return errors.New("audit sync")
	}
	return nil
}
func refusal(w io.Writer, auditPath, category string) error {
	if err := audit(auditPath, nil, category); err != nil {
		return err
	}
	_, err := io.WriteString(w, blocked+"\n")
	return err
}

func runCLI(w io.Writer, auditPath, prompt string, timeout time.Duration, argv []string) error {
	if len(argv) == 0 || timeout <= 0 || timeout > 10*time.Minute {
		return errors.New("invalid invocation")
	}
	ctx, cancel := context.WithTimeout(context.Background(), timeout)
	defer cancel()
	cmd := exec.CommandContext(ctx, argv[0], argv[1:]...)
	cmd.Stdin = nil
	cmd.WaitDelay = 2 * time.Second
	out := &capture{cap: maxRaw}
	errOut := &capture{cap: 65536}
	cmd.Stdout = out
	cmd.Stderr = errOut
	err := cmd.Run()
	if err != nil || ctx.Err() != nil || out.overflow || errOut.overflow {
		if e := refusal(w, auditPath, "LIMIT"); e != nil {
			return e
		}
		return errors.New("child failed or output limit")
	}
	completion, e := parseCLI(out.b, prompt)
	if e != nil {
		if x := refusal(w, auditPath, "PARSE_ERROR"); x != nil {
			return x
		}
		return errors.New("frame refused")
	}
	clean, hits, e := scan(completion)
	if e != nil {
		if x := refusal(w, auditPath, "SCAN_ERROR"); x != nil {
			return x
		}
		return errors.New("scan refused")
	}
	if e = audit(auditPath, hits, ""); e != nil {
		_, _ = io.WriteString(w, blocked+"\n")
		return errors.New("audit unavailable; output blocked")
	}
	_, e = w.Write(append(clean, '\n'))
	return e
}
func main() {
	fs := flag.NewFlagSet("r16-output-filter", flag.ContinueOnError)
	fs.SetOutput(io.Discard)
	promptFile := fs.String("prompt-file", "", "exact prompt file")
	auditFile := fs.String("audit-file", "", "0600 category-only audit file")
	timeout := fs.String("timeout", "180s", "child deadline")
	args := os.Args[1:]
	if len(args) < 1 || args[0] != "cli" {
		os.Exit(2)
	}
	if err := fs.Parse(args[1:]); err != nil || *promptFile == "" || *auditFile == "" {
		os.Exit(2)
	}
	dur, e := time.ParseDuration(*timeout)
	if e != nil {
		os.Exit(2)
	}
	rest := fs.Args()
	if len(rest) < 1 {
		os.Exit(2)
	}
	p, e := os.ReadFile(*promptFile)
	if e != nil || len(p) == 0 || len(p) > 32768 || strings.ContainsRune(string(p), '\x00') {
		os.Exit(2)
	}
	// The caller supplies the exact --prompt bytes in the child argv. No shell is used.
	if e = runCLI(os.Stdout, *auditFile, string(p), dur, rest); e != nil {
		fmt.Fprintln(os.Stderr, "filter refused (category-only details in audit, if available)")
		os.Exit(1)
	}
}
