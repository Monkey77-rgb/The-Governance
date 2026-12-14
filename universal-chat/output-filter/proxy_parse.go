package main

import (
	"bytes"
	"encoding/json"
	"errors"
	"strings"
	"unicode/utf8"
)

type jsonMap map[string]json.RawMessage

func validateDiscardedMeta(m jsonMap) error {
	for _, key := range []string{"id", "model", "system_fingerprint"} {
		if raw, ok := m[key]; ok {
			var v string
			if json.Unmarshal(raw, &v) != nil || bytes.Equal(raw, []byte("null")) {
				return errors.New("invalid metadata")
			}
		}
	}
	if raw, ok := m["created"]; ok {
		var v int64
		if json.Unmarshal(raw, &v) != nil {
			return errors.New("invalid created")
		}
	}
	for _, key := range []string{"usage", "timings"} {
		if raw, ok := m[key]; ok {
			var v map[string]json.RawMessage
			if json.Unmarshal(raw, &v) != nil || v == nil {
				return errors.New("invalid metadata object")
			}
		}
	}
	return nil
}

func parseMap(raw []byte, allowed ...string) (jsonMap, error) {
	if !utf8.Valid(raw) || uniqueJSON(raw) != nil {
		return nil, errors.New("invalid JSON")
	}
	var m jsonMap
	if json.Unmarshal(raw, &m) != nil || m == nil {
		return nil, errors.New("invalid object")
	}
	set := make(map[string]bool, len(allowed))
	for _, k := range allowed {
		set[k] = true
	}
	for k := range m {
		if !set[k] {
			return nil, errors.New("unknown field")
		}
	}
	return m, nil
}
func getString(m jsonMap, key string) (string, error) {
	raw, ok := m[key]
	if !ok {
		return "", errors.New("missing field")
	}
	var s string
	if json.Unmarshal(raw, &s) != nil || bytes.Equal(raw, []byte("null")) {
		return "", errors.New("not string")
	}
	return s, nil
}
func optionalString(m jsonMap, key string) (string, bool, error) {
	raw, ok := m[key]
	if !ok || bytes.Equal(raw, []byte("null")) {
		return "", false, nil
	}
	var s string
	if json.Unmarshal(raw, &s) != nil {
		return "", false, errors.New("not string")
	}
	return s, true, nil
}
func getIndex(m jsonMap) error {
	var i int
	raw, ok := m["index"]
	if !ok || json.Unmarshal(raw, &i) != nil || i != 0 {
		return errors.New("unsupported choice index")
	}
	return nil
}
func finishReason(m jsonMap) (string, error) {
	s, e := getString(m, "finish_reason")
	if e != nil || (s != "stop" && s != "length") {
		return "", errors.New("unsupported finish reason")
	}
	return s, nil
}
func validateRequest(raw []byte) (bool, error) {
	m, e := parseMap(raw, "model", "messages", "stream", "temperature", "max_tokens", "seed", "n")
	if e != nil {
		return false, e
	}
	model, e := getString(m, "model")
	if e != nil || model == "" {
		return false, errors.New("missing model")
	}
	var stream bool
	if x, ok := m["stream"]; ok {
		if bytes.Equal(x, []byte("null")) || json.Unmarshal(x, &stream) != nil {
			return false, errors.New("invalid stream")
		}
	}
	if x, ok := m["n"]; ok {
		var n int
		if json.Unmarshal(x, &n) != nil || n != 1 {
			return false, errors.New("multiple choices")
		}
	}
	var msgs []json.RawMessage
	if json.Unmarshal(m["messages"], &msgs) != nil || len(msgs) == 0 || len(msgs) > 128 {
		return false, errors.New("invalid messages")
	}
	for _, rawMsg := range msgs {
		msg, e := parseMap(rawMsg, "role", "content")
		if e != nil {
			return false, e
		}
		role, e := getString(msg, "role")
		if e != nil || (role != "system" && role != "user" && role != "assistant") {
			return false, errors.New("unsupported role")
		}
		if _, e = getString(msg, "content"); e != nil {
			return false, e
		}
	}
	return stream, nil
}
func parseFull(raw []byte) (string, string, error) {
	m, e := parseMap(raw, "choices", "created", "id", "model", "object", "system_fingerprint", "usage", "timings")
	if e != nil {
		return "", "", e
	}
	if e = validateDiscardedMeta(m); e != nil {
		return "", "", e
	}
	obj, e := getString(m, "object")
	if e != nil || obj != "chat.completion" {
		return "", "", errors.New("unknown response object")
	}
	var choices []json.RawMessage
	if json.Unmarshal(m["choices"], &choices) != nil || len(choices) != 1 {
		return "", "", errors.New("choice count")
	}
	c, e := parseMap(choices[0], "finish_reason", "index", "message", "logprobs")
	if e != nil {
		return "", "", e
	}
	if e = getIndex(c); e != nil {
		return "", "", e
	}
	finish, e := finishReason(c)
	if e != nil {
		return "", "", e
	}
	if v, ok := c["logprobs"]; ok && !bytes.Equal(v, []byte("null")) {
		return "", "", errors.New("logprobs unsupported")
	}
	msg, e := parseMap(c["message"], "role", "content", "reasoning_content", "tool_calls")
	if e != nil {
		return "", "", e
	}
	role, e := getString(msg, "role")
	if e != nil || role != "assistant" {
		return "", "", errors.New("role")
	}
	for _, k := range []string{"reasoning_content", "tool_calls"} {
		if v, ok := msg[k]; ok && !bytes.Equal(v, []byte("null")) {
			return "", "", errors.New("other content unsupported")
		}
	}
	content, e := getString(msg, "content")
	if e != nil {
		return "", "", e
	}
	return content, finish, nil
}
func parseStream(raw []byte) (string, string, error) {
	if !utf8.Valid(raw) || bytes.Contains(raw, []byte{'\r'}) && !bytes.Contains(raw, []byte("\r\n")) {
		return "", "", errors.New("invalid stream bytes")
	}
	s := strings.ReplaceAll(string(raw), "\r\n", "\n")
	if strings.ContainsRune(s, '\r') {
		return "", "", errors.New("invalid line ending")
	}
	events := strings.Split(s, "\n\n")
	var assembled strings.Builder
	done, finished, usage := false, false, false
	var id, finish string
	if len(events) > 8192 {
		return "", "", errors.New("event limit")
	}
	for i, ev := range events {
		if ev == "" {
			if i == len(events)-1 {
				continue
			}
			return "", "", errors.New("empty event")
		}
		if done || strings.Contains(ev, "\n") || !strings.HasPrefix(ev, "data: ") {
			return "", "", errors.New("unknown event")
		}
		payload := strings.TrimPrefix(ev, "data: ")
		if payload == "[DONE]" {
			if !finished {
				return "", "", errors.New("missing finish")
			}
			done = true
			continue
		}
		m, e := parseMap([]byte(payload), "choices", "created", "id", "model", "object", "system_fingerprint", "usage", "timings")
		if e != nil {
			return "", "", e
		}
		if e = validateDiscardedMeta(m); e != nil {
			return "", "", e
		}
		obj, e := getString(m, "object")
		if e != nil || obj != "chat.completion.chunk" {
			return "", "", errors.New("unknown chunk")
		}
		gotID, e := getString(m, "id")
		if e != nil || gotID == "" {
			return "", "", errors.New("missing id")
		}
		if id == "" {
			id = gotID
		} else if gotID != id {
			return "", "", errors.New("mixed id")
		}
		if len(m["choices"]) == 0 || m["choices"][0] != '[' {
			return "", "", errors.New("choices not array")
		}
		var choices []json.RawMessage
		if json.Unmarshal(m["choices"], &choices) != nil {
			return "", "", errors.New("invalid choices")
		}
		if len(choices) == 0 {
			if !finished || usage || len(m["usage"]) == 0 {
				return "", "", errors.New("unexpected usage")
			}
			usage = true
			continue
		}
		if len(choices) != 1 || finished {
			return "", "", errors.New("extra choice")
		}
		c, e := parseMap(choices[0], "delta", "finish_reason", "index", "logprobs")
		if e != nil {
			return "", "", e
		}
		if e = getIndex(c); e != nil {
			return "", "", e
		}
		if v, ok := c["logprobs"]; ok && !bytes.Equal(v, []byte("null")) {
			return "", "", errors.New("logprobs unsupported")
		}
		d, e := parseMap(c["delta"], "role", "content", "reasoning_content", "tool_calls")
		if e != nil {
			return "", "", e
		}
		for _, k := range []string{"reasoning_content", "tool_calls"} {
			if v, ok := d[k]; ok && !bytes.Equal(v, []byte("null")) {
				return "", "", errors.New("other content unsupported")
			}
		}
		if role, ok, e := optionalString(d, "role"); e != nil || (ok && role != "assistant") {
			return "", "", errors.New("unknown delta role")
		}
		if bytes.Equal(c["finish_reason"], []byte("null")) {
			content, ok, e := optionalString(d, "content")
			if e != nil {
				return "", "", e
			}
			if ok {
				if assembled.Len()+len(content) > maxCompletion {
					return "", "", errors.New("completion limit")
				}
				assembled.WriteString(content)
			}
		} else {
			finish, e = finishReason(c)
			if e != nil {
				return "", "", e
			}
			if len(d) != 0 {
				return "", "", errors.New("nonempty finish delta")
			}
			finished = true
		}
	}
	if !done {
		return "", "", errors.New("missing terminal")
	}
	return assembled.String(), finish, nil
}
