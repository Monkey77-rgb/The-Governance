package main

import (
	"crypto/sha256"
	"fmt"
	"os"
	"path/filepath"
	"regexp"
	"sort"
	"strings"
)

// Limits in words. MaxBytes is what the loading program accepts for one text.
const (
	MaxCore  = 390
	MaxRole  = 180
	MaxBytes = 8 << 10
)

var roles = []string{"chat", "planner", "reviewer", "security", "worker"}

// sources: name in rules.tsv, then the file in the repository.
var sources = [][2]string{
	{"kernel", "claude-code/.claude/rules/00-kernel.md"},
	{"secret-check", "claude-code/.claude/rules/05-presend-secret-check.md"},
}

var bullet = regexp.MustCompile(`^\s*- `)

// Units splits a rule file into bullets and paragraphs, without headings.
// The lines of one unit are joined with a space, so new line breaks alone
// do not count as a change.
func Units(text string) []string {
	var out []string
	inside := false
	for _, l := range strings.Split(text, "\n") {
		switch {
		case strings.HasPrefix(l, "#"), strings.TrimSpace(l) == "":
			inside = false
		case bullet.MatchString(l), !inside:
			out = append(out, strings.TrimSpace(l))
			inside = true
		default:
			out[len(out)-1] += " " + strings.TrimSpace(l)
		}
	}
	return out
}

func hash(b []byte) string { return fmt.Sprintf("%x", sha256.Sum256(b)) }

// pins reads lines of the form "<sha256>  <name>".
func pins(file string) (map[string]string, error) {
	b, err := os.ReadFile(file)
	if err != nil {
		return nil, err
	}
	m := map[string]string{}
	for _, l := range strings.Split(strings.TrimSpace(string(b)), "\n") {
		f := strings.Fields(l)
		if len(f) != 2 || len(f[0]) != 64 || m[f[1]] != "" {
			return nil, fmt.Errorf("%s: bad line %q", filepath.Base(file), l)
		}
		m[f[1]] = f[0]
	}
	return m, nil
}

// Edition returns every fault of the edition in dir against the repository.
func Edition(dir, repo string) (faults []string) {
	bad := func(f string, a ...any) { faults = append(faults, fmt.Sprintf(f, a...)) }

	texts := map[string]int{"core.txt": MaxCore}
	for _, r := range roles {
		texts["roles/"+r+".txt"] = MaxRole
	}
	sums, err := pins(filepath.Join(dir, "SHA256SUMS"))
	if err != nil {
		bad("pins: %v", err)
	}
	for name, max := range texts {
		b, err := os.ReadFile(filepath.Join(dir, name))
		if err != nil {
			bad("text: %v", err)
			continue
		}
		if n := len(strings.Fields(string(b))); n > max || n == 0 {
			bad("text: %s has %d words, limit %d", name, n, max)
		}
		if len(b) > MaxBytes {
			bad("text: %s has %d bytes, limit %d", name, len(b), MaxBytes)
		}
		if sums[name] != hash(b) {
			bad("pins: %s does not match SHA256SUMS", name)
		}
	}
	if len(sums) != len(texts) {
		bad("pins: SHA256SUMS names %d files, want %d", len(sums), len(texts))
	}
	if found, _ := filepath.Glob(filepath.Join(dir, "roles", "*")); len(found) != len(roles) {
		bad("text: %d files in roles, want %d", len(found), len(roles))
	}

	type row struct{ start, digest string }
	rows := map[string][]row{}
	b, err := os.ReadFile(filepath.Join(dir, "rules.tsv"))
	if err != nil {
		bad("map: %v", err)
	}
	for i, l := range strings.Split(strings.TrimSpace(string(b)), "\n") {
		c := strings.Split(l, "\t")
		if i == 0 || len(l) == 0 {
			continue
		}
		if len(c) != 5 || c[1] == "" || strings.TrimSpace(c[4]) == "" {
			bad("map: line %d is not complete", i+1)
			continue
		}
		for _, k := range strings.Split(c[3], ",") {
			if len(k) != 1 || !strings.Contains("PMADN", k) {
				bad("map: line %d has the unknown class %q", i+1, k)
			}
		}
		rows[c[0]] = append(rows[c[0]], row{c[1], c[2]})
	}
	for _, s := range sources {
		b, err := os.ReadFile(filepath.Join(repo, s[1]))
		if err != nil {
			bad("source: %v", err)
			continue
		}
		used := map[row]int{}
		for _, u := range Units(string(b)) {
			n := 0
			for _, r := range rows[s[0]] {
				if !strings.HasPrefix(u, r.start) {
					continue
				}
				n++
				used[r]++
				if d := hash([]byte(u))[:12]; d != r.digest {
					bad("map: this rule of %s has changed: %.70s (compare it with the texts, then write %s)", s[0], u, d)
				}
			}
			if n != 1 {
				bad("map: %d rows for this rule of %s: %.70s", n, s[0], u)
			}
		}
		for _, r := range rows[s[0]] {
			if used[r] != 1 {
				bad("map: row %q fits %d rules of %s", r.start, used[r], s[0])
			}
		}
		delete(rows, s[0])
	}
	for s := range rows {
		bad("map: unknown source %q", s)
	}

	tasks, _ := filepath.Glob(filepath.Join(dir, "tasks", "*"))
	if len(tasks) == 0 {
		bad("tasks: none found")
	}
	for _, t := range tasks {
		faults = append(faults, TaskFaults(t)...)
	}
	sort.Strings(faults)
	return faults
}
