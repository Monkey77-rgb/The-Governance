#!/usr/bin/env bash
# Optional Antigravity CLI status-line capture. Never store the full stdin payload.
umask 077
: "${CAPTURE_DIR:?Set CAPTURE_DIR to a private, existing directory}"
if [[ -L "$CAPTURE_DIR" || ! -d "$CAPTURE_DIR" ]] || [[ $(stat -c "%a:%u" -- "$CAPTURE_DIR") != "700:$(id -u)" ]]; then
    printf "%s\n" "Usage not measured: capture directory must be owned, real, and mode 0700"
    exit 1
fi
cd "$CAPTURE_DIR" || exit 1
input=$(cat)
sid=$(printf '%s' "$input" | jq -r 'if (.session_id | type) == "string" then .session_id else empty end') || exit 1
if [[ ! "$sid" =~ ^[A-Za-z0-9_-]{1,64}$ ]]; then
    printf '%s\n' 'Usage not measured: missing or invalid session ID'
    exit 0
fi
record=$(printf '%s' "$input" | jq -c '{provider: "antigravity", session_id, context_window: {used_percentage: .context_window.used_percentage, remaining_percentage: .context_window.remaining_percentage}, captured_at: (now | todateiso8601)}') || exit 1
tmp=$(mktemp .capture.XXXXXX) || exit 1
printf '%s
' "$record" > "$tmp" || exit 1
mv "$tmp" "antigravity-session-${sid}.json" || exit 1
printf '%s' "$record" | jq -r '"Antigravity | context " + ((.context_window.used_percentage // "not measured") | tostring)'
