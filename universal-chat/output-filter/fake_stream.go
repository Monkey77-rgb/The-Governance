package main

import (
	"bytes"
	"encoding/json"
	"errors"
	"io"
	"strings"
)

// assembleFakeSSE is a source/fake test seam. It is not a server proxy.
// It accepts only the narrow fake chat-completion delta shape used by tests.
func assembleFakeSSE(raw []byte) ([]byte, error) {
	if len(raw) > maxRaw {
		return nil, errors.New("stream limit")
	}
	var out bytes.Buffer
	done := false
	for _, line := range strings.Split(string(raw), "\n") {
		if line == "" {
			continue
		}
		if !strings.HasPrefix(line, "data: ") || done {
			return nil, errors.New("stream frame")
		}
		part := strings.TrimPrefix(line, "data: ")
		if part == "[DONE]" {
			done = true
			continue
		}
		if err := uniqueJSON([]byte(part)); err != nil {
			return nil, errors.New("stream json")
		}
		var frame struct {
			Choices []struct {
				Delta struct {
					Content string `json:"content"`
				} `json:"delta"`
			} `json:"choices"`
		}
		if err := json.Unmarshal([]byte(part), &frame); err != nil || len(frame.Choices) != 1 {
			return nil, errors.New("stream schema")
		}
		if out.Len()+len(frame.Choices[0].Delta.Content) > maxCompletion {
			return nil, errors.New("stream limit")
		}
		out.WriteString(frame.Choices[0].Delta.Content)
	}
	if !done {
		return nil, errors.New("missing terminal event")
	}
	return out.Bytes(), nil
}
func uniqueJSON(raw []byte) error {
	d := json.NewDecoder(bytes.NewReader(raw))
	if err := walkJSON(d); err != nil {
		return err
	}
	if _, err := d.Token(); err != io.EOF {
		return errors.New("trailing json")
	}
	return nil
}
func walkJSON(d *json.Decoder) error {
	t, e := d.Token()
	if e != nil {
		return e
	}
	delim, ok := t.(json.Delim)
	if !ok {
		return nil
	}
	switch delim {
	case '{':
		seen := map[string]bool{}
		for d.More() {
			k, e := d.Token()
			if e != nil {
				return e
			}
			s, ok := k.(string)
			if !ok || seen[s] {
				return errors.New("duplicate key")
			}
			seen[s] = true
			if e = walkJSON(d); e != nil {
				return e
			}
		}
		_, e = d.Token()
		return e
	case '[':
		for d.More() {
			if e = walkJSON(d); e != nil {
				return e
			}
		}
		_, e = d.Token()
		return e
	default:
		return errors.New("unexpected delimiter")
	}
}
