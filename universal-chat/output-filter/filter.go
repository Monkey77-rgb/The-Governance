package main

import (
	"bytes"
	"errors"
	"regexp"
	"sort"
	"unicode/utf8"
)

const redacted = "<REDACTED_SECRET>"
const blocked = "<REDACTED:FILTER_BLOCKED>"
const maxCompletion = 1 << 20

type hit struct {
	Start, End int
	Category   string
}

var (
	pemBegin  = regexp.MustCompile(`-----BEGIN (?:[A-Z0-9 ]*PRIVATE KEY)-----`)
	fakeBegin = regexp.MustCompile(`-----BEGIN FAKE PRIVATE KEY-----`)
	labeled   = regexp.MustCompile(`(?i)\b(?:api[_-]?key|access[_-]?token|bearer|secret[_-]?token|token)\s*[:= ]\s*["']?[A-Za-z0-9_./+~=-]{12,}`)
	prefixed  = regexp.MustCompile(`\b(?:sk-[A-Za-z0-9_-]{16,}|ghp_[A-Za-z0-9_]{16,}|github_pat_[A-Za-z0-9_]{16,})\b`)
)

func scan(s []byte) ([]byte, []hit, error) {
	if len(s) > maxCompletion || !utf8.Valid(s) {
		return nil, nil, errors.New("invalid or over-limit completion")
	}
	var spans []hit
	for _, idx := range pemBegin.FindAllIndex(s, -1) {
		end := len(s)
		exactEnd := bytes.Replace(s[idx[0]:idx[1]], []byte("BEGIN"), []byte("END"), 1)
		if e := bytes.Index(s[idx[1]:], exactEnd); e >= 0 {
			end = idx[1] + e + len(exactEnd)
		}
		category := "PRIVATE_KEY"
		if fakeBegin.Match(s[idx[0]:idx[1]]) {
			category = "FAKE_SENTINEL"
		}
		spans = append(spans, hit{idx[0], end, category})
	}
	for _, x := range labeled.FindAllIndex(s, -1) {
		spans = append(spans, hit{x[0], x[1], "TOKEN"})
	}
	for _, x := range prefixed.FindAllIndex(s, -1) {
		spans = append(spans, hit{x[0], x[1], "API_KEY"})
	}
	sort.Slice(spans, func(i, j int) bool {
		if spans[i].Start == spans[j].Start {
			if spans[i].End == spans[j].End {
				return spans[i].Category < spans[j].Category
			}
			return spans[i].End > spans[j].End
		}
		return spans[i].Start < spans[j].Start
	})
	merged := make([]hit, 0, len(spans))
	for _, h := range spans {
		if len(merged) == 0 || h.Start > merged[len(merged)-1].End {
			merged = append(merged, h)
		} else if h.End > merged[len(merged)-1].End {
			merged[len(merged)-1].End = h.End
		}
	}
	var out bytes.Buffer
	pos := 0
	for _, h := range merged {
		out.Write(s[pos:h.Start])
		out.WriteString(redacted)
		pos = h.End
	}
	out.Write(s[pos:])
	return out.Bytes(), merged, nil
}

// parseCLI accepts only the observed single-turn llama-cli echo/footer frame.
// Unknown frames are blocked rather than treated as completions.
func parseCLI(raw []byte, prompt string) ([]byte, error) {
	if !utf8.Valid(raw) || prompt == "" || !utf8.ValidString(prompt) {
		return nil, errors.New("invalid frame")
	}
	s := string(bytes.ReplaceAll(raw, []byte("\r\n"), []byte("\n")))
	marker := "\n> " + prompt + "\n"
	i := bytes.Index([]byte(s), []byte(marker))
	start := 0
	if i >= 0 {
		start = i + len(marker)
	} else if len(s) >= len(marker)-1 && s[:len(marker)-1] == marker[1:] {
		start = len(marker) - 1
	} else {
		return nil, errors.New("missing echo")
	}
	tail := s[start:]
	footer := regexp.MustCompile(`(?s)\n*\[\s*Prompt:\s*[^\]\n]+\]\s*(?:Exiting\.\.\.)?\s*$`)
	if f := footer.FindStringIndex(tail); f != nil {
		tail = tail[:f[0]]
	} else if bytes.HasSuffix([]byte(tail), []byte("\nExiting...\n")) {
		tail = tail[:len(tail)-len("\nExiting...\n")]
	} else {
		return nil, errors.New("missing footer")
	}
	return []byte(bytes.TrimSpace([]byte(tail))), nil
}
