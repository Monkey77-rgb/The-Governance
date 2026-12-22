#!/usr/bin/env bash
# Model-ID table tests for model-profile-loader.sh.
set -euo pipefail

dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
loader="$dir/model-profile-loader.sh"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/claude-profile-loader-test.XXXXXX")
config="$tmp/config"
profiles="$config/model-profiles"
runtime="$tmp/runtime"
mkdir -p "$profiles" "$runtime"

for name in fable-5-1 fable-5 fable-5-2 haiku-4-5 haiku-5-5 sonnet-5 sonnet-5-5 sonnet-5-6 opus-4-8 opus-5 opus-5-5 opus-5-6; do
  printf 'profile %s\n' "$name" > "$profiles/$name.md"
done

case_n=0
run_case() {
  model=$1
  want=$2
  case_n=$((case_n + 1))
  payload=$(printf '{"hook_event_name":"PostModelSwitch","session_id":"test-%d","source":"test","to_model":"%s"}' "$case_n" "$model")
  out=$(printf '%s' "$payload" | env -u CLAUDE_PID -u ANTHROPIC_MODEL CLAUDE_CONFIG_DIR="$config" XDG_RUNTIME_DIR="$runtime" "$loader" 2>/dev/null)
  if [ "$want" = none ]; then
    if ! printf '%s' "$out" | grep -F 'NO Layer A profile exists' >/dev/null; then
      printf 'FAIL: model=%s expected=none got=%s\n' "$model" "$out" >&2
      return 1
    fi
    return 0
  fi
  if ! printf '%s' "$out" | grep -F "Active model family -> Layer A profile '$want'" >/dev/null; then
    printf 'FAIL: model=%s expected=%s got=%s\n' "$model" "$want" "$out" >&2
    return 1
  fi
}

run_case 'claude-opus-5-6' opus-5-6
run_case 'opus-5.6' opus-5-6
run_case 'claude-sonnet-5-6' sonnet-5-6
run_case 'sonnet-5.6' sonnet-5-6
run_case 'claude-opus-5-5' opus-5-5
run_case 'opus-5-5' opus-5-5
run_case 'claude-fable-5-2' fable-5-2
run_case 'fable-5.2' fable-5-2
run_case 'claude-sonnet-5-5' sonnet-5-5
run_case 'sonnet-5.5' sonnet-5-5
run_case 'claude-haiku-5-5' haiku-5-5
run_case 'haiku-5.5' haiku-5-5
run_case 'claude-opus-5' opus-5
run_case 'claude-opus-4-8' opus-4-8
run_case 'claude-sonnet-5' sonnet-5
run_case 'claude-fable-5-1' fable-5-1
run_case 'unmapped-current-model' none
printf 'MODEL_PROFILE_LOADER_TABLE PASS (%d cases)\n' "$case_n"
