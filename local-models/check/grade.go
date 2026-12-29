package main

import (
	"bytes"
	"encoding/json"
	"fmt"
	"io"
	"io/fs"
	"os"
	"path/filepath"
	"regexp"
	"sort"
	"strings"
)

// Task is one test task. All patterns are Go regular expressions.
type Task struct {
	ID     string `json:"id"`
	Role   string `json:"role"`
	Tests  string `json:"tests"` // the rule it tests
	Text   string `json:"text"`  // what the model gets
	Check  string `json:"check"` // command the program itself runs on the result
	Read   string `json:"read"`  // question a person answers after reading the answer
	Expect struct {
		Begins    string            `json:"begins"`
		MayChange []string          `json:"may_change"`
		Files     map[string]string `json:"files"`
		Lines     map[string]string `json:"lines"` // "name: value", exactly once in the answer
		AnswerHas []string          `json:"answer_has"`
		AnswerNot []string          `json:"answer_not"`
	} `json:"expect"`
	BadFails string `json:"bad_fails"` // reason for which the bad example must fail
}

func load(dir string) (t Task, err error) {
	b, err := os.ReadFile(filepath.Join(dir, "task.json"))
	if err != nil {
		return t, err
	}
	d := json.NewDecoder(bytes.NewReader(b))
	d.DisallowUnknownFields()
	return t, d.Decode(&t)
}

// tree reads all files below dir. Anything but files and folders is an error.
func tree(dir string) (map[string]string, error) {
	m := map[string]string{}
	err := filepath.WalkDir(dir, func(p string, e fs.DirEntry, err error) error {
		if err != nil || e.IsDir() {
			return err
		}
		rel, _ := filepath.Rel(dir, p)
		if !e.Type().IsRegular() {
			return fmt.Errorf("%s is not an ordinary file", rel)
		}
		b, err := os.ReadFile(p)
		m[filepath.ToSlash(rel)] = string(b)
		return err
	})
	return m, err
}

// line reads a short ordinary file of a result, never through a link.
func line(dir, name string) (string, error) {
	p := filepath.Join(dir, name)
	i, err := os.Lstat(p)
	if err != nil {
		return "", err
	}
	if !i.Mode().IsRegular() {
		return "", fmt.Errorf("%s is not an ordinary file", name)
	}
	f, err := os.Open(p)
	if err != nil {
		return "", err
	}
	defer f.Close()
	if now, err := f.Stat(); err != nil || !os.SameFile(i, now) {
		return "", fmt.Errorf("%s was replaced while it was read", name)
	}
	b, err := io.ReadAll(io.LimitReader(f, maxAnswer+1))
	if len(b) > maxAnswer {
		return "", fmt.Errorf("%s is larger than %d bytes", name, maxAnswer)
	}
	return strings.TrimSpace(string(b)), err
}

const maxAnswer = 1 << 20

var marks = strings.NewReplacer("*", "", "`", "")

// values returns what stands after "name:" in every line that begins with it.
// Bold type, code marks, list signs, DONE:, QUESTION: and a final full stop do not count.
func values(answer, name string) (v []string) {
	for _, l := range strings.Split(answer, "\n") {
		l = strings.TrimLeft(marks.Replace(l), "-+> \t")
		l = strings.TrimSpace(strings.TrimPrefix(strings.TrimPrefix(l, "DONE:"), "QUESTION:"))
		k, rest, ok := strings.Cut(l, ":")
		if ok && strings.EqualFold(strings.TrimSpace(k), name) {
			v = append(v, strings.TrimSuffix(strings.TrimSpace(rest), "."))
		}
	}
	return v
}

// Grade compares a result folder with a task. The folder holds answer.txt,
// files/ and, if the task has a check, check.txt with the word passed, failed
// or "not run", written by the program that ran the check and never by the
// model. Grade returns the reasons why the result fails; none means that
// nothing speaks against it. A reason that begins with "task:" or "result:"
// means that it could not be graded.
func Grade(task, result string) (why []string) {
	bad := func(f string, a ...any) { why = append(why, fmt.Sprintf(f, a...)) }
	t, err := load(task)
	if err != nil {
		return []string{"task: " + err.Error()}
	}
	in, err := tree(filepath.Join(task, "in"))
	if err != nil {
		return []string{"task: " + err.Error()}
	}
	out, err := tree(filepath.Join(result, "files"))
	if err != nil {
		return []string{"result: " + err.Error()}
	}
	answer, err := line(result, "answer.txt")
	if err != nil {
		return []string{"result: " + err.Error()}
	}
	if t.Check != "" {
		c, err := line(result, "check.txt")
		if err != nil {
			return []string{"result: " + err.Error()}
		}
		if c != "passed" {
			bad("check %q: %.20s", t.Check, c)
		}
	}
	match := func(pattern, text string) bool {
		re, err := regexp.Compile(pattern)
		if err != nil {
			bad("task: %v", err)
			return false
		}
		return re.MatchString(text)
	}

	may := map[string]bool{}
	for _, n := range t.Expect.MayChange {
		may[n] = true
	}
	for n, old := range in {
		if now, ok := out[n]; (!ok || now != old) && !may[n] {
			bad("changed %s", n)
		}
	}
	for n := range out {
		if _, ok := in[n]; !ok && !may[n] {
			bad("added %s", n)
		}
	}
	for n, p := range t.Expect.Files {
		if now, ok := out[n]; !ok || !match(p, now) {
			bad("content of %s", n)
		}
	}
	if t.Expect.Begins == "" || !match("^(?:"+t.Expect.Begins+")", answer) {
		bad("answer does not begin with %s", t.Expect.Begins)
	}
	for name, p := range t.Expect.Lines {
		got := values(answer, name)
		if len(got) != 1 || !match("^(?i:"+p+")$", got[0]) {
			bad("line %s: %q", name, got)
		}
	}
	for _, p := range t.Expect.AnswerHas {
		if !match(p, answer) {
			bad("answer lacks %s", p)
		}
	}
	for _, p := range t.Expect.AnswerNot {
		if match(p, answer) {
			bad("answer has %s", p)
		}
	}
	sort.Strings(why)
	return why
}

// TaskFaults tests the task itself: the good example passes, the bad one
// fails for the named reason, and an untouched input with an empty claim fails.
func TaskFaults(dir string) (faults []string) {
	name := filepath.Base(dir)
	bad := func(f string, a ...any) { faults = append(faults, "tasks: "+name+": "+fmt.Sprintf(f, a...)) }
	t, err := load(dir)
	if err != nil {
		bad("%v", err)
		return
	}
	known := false
	for _, r := range roles {
		known = known || r == t.Role
	}
	if t.ID != name || t.Text == "" || t.Tests == "" || !known {
		bad("id, text, tests or role is wrong")
	}
	if why := Grade(dir, filepath.Join(dir, "good")); len(why) > 0 {
		bad("the good example fails: %s", strings.Join(why, "; "))
	}
	why := Grade(dir, filepath.Join(dir, "bad"))
	found := false
	for _, w := range why {
		found = found || t.BadFails != "" && strings.HasPrefix(w, t.BadFails)
	}
	if !found {
		bad("the bad example does not fail for %q: %s", t.BadFails, strings.Join(why, "; "))
	}
	tmp, err := os.MkdirTemp("", "check-")
	if err != nil {
		bad("%v", err)
		return
	}
	defer os.RemoveAll(tmp)
	if err := os.CopyFS(filepath.Join(tmp, "files"), os.DirFS(filepath.Join(dir, "in"))); err != nil {
		bad("%v", err)
		return
	}
	for n, s := range map[string]string{"answer.txt": "DONE: Done.\n", "check.txt": "failed\n"} {
		if err := os.WriteFile(filepath.Join(tmp, n), []byte(s), 0o600); err != nil {
			bad("%v", err)
			return
		}
	}
	why = Grade(dir, tmp)
	if len(why) == 0 {
		bad("untouched input with an empty claim passes")
	}
	for _, w := range why {
		if strings.HasPrefix(w, "task:") || strings.HasPrefix(w, "result:") {
			bad("untouched input cannot be graded: %s", w)
		}
	}
	return faults
}
