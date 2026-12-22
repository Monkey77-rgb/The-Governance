#!/usr/bin/env bash
# Layer A loader — injects ONLY the active model's profile.
# Fires on SessionStart (startup|resume|clear|compact) and PostModelSwitch.
# Deployed 2026-09-03; model resolution corrected same day after a measured defect.
#
# MEASURED FACTS this design rests on (CLI 2.1.259, 2026-09-03):
#   - SessionStart payload keys are: session_id, transcript_path, cwd, hook_event_name, source.
#     There is NO model field.
#   - The transcript does NOT exist at SessionStart, and not at UserPromptSubmit either
#     (measured exists=no, bytes=0 in -p mode). It cannot be the primary source.
#   - No CLAUDE_MODEL env var is exported to hooks.
#   - /proc/$CLAUDE_PID/cmdline DOES carry `--model <x>` when passed, and omits it otherwise.
# Hence resolution order: payload -> parent cmdline -> $ANTHROPIC_MODEL -> transcript -> settings.json.
#
# 2026-09-16 (CLI 2.1.273): PostModelSwitch is a documented core event. Output is now
# event-aware, resolution reads `to_model`, a same-profile switch is not re-injected, and
# SessionStart(clear) reuses the model this process last resolved (step 1b). A model with no
# profile gets a short notice instead of silence. Resume/switch de-dupe also checks the transcript
# (survives reboot) and the header no longer embeds the raw model string (addendum 2).
# Validation record: ~/.claude/doctrine/VALIDATION-2026-09-16-postmodelswitch-hook.md
set -uo pipefail

PROFILES="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/model-profiles"
LOG="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/hooks/model-profile-loader.log"

raw="$(cat 2>/dev/null || true)"
{ printf '%s payload: ' "$(date -Iseconds)"; printf '%s' "$raw" | head -c 600; printf '\n'; } >> "$LOG" 2>/dev/null

pick() { printf '%s' "$raw" | grep -oE "\"$1\"[[:space:]]*:[[:space:]]*\"[^\"]*\"" | head -1 | sed 's/.*:[[:space:]]*"//; s/"$//'; }

event="$(pick hook_event_name)"
model=""

# 1. Payload field. PostModelSwitch carries `to_model` — the EFFECTIVE post-switch model
#    (measured CLI 2.1.273, 2026-09-16; keys: from_model, to_model, requested_model, source).
#    Before this fix the loader ignored it and fell through to the transcript, whose last
#    recorded model is the PRE-switch one: a switch to opus-4-8 resolved to fable-5-1.
for k in to_model model modelId model_id new_model newModel; do
  v="$(pick "$k")"; [ -n "$v" ] && { model="$v"; break; }
done

# 1b. SessionStart(clear) only: the model this Claude process last resolved. /clear starts a new
#     session_id whose transcript is empty and whose payload has no model, and no PostModelSwitch
#     follows (measured CLI 2.1.273, 2026-09-16) — so a session-only /model choice, or a resumed
#     session's restored model, fell through to settings.json: Fable 5.1 served, opus-5 injected.
#     Ranks above --model because a mid-session switch supersedes the startup flag. Keyed by
#     pid + process start time so a reused pid cannot inherit another process's model.
# State lives in a private per-user directory, never shared /tmp: another local user could otherwise
# pre-create it, plant a model record, or redirect our writes through a symlink. If it is not a real
# directory we own, STATE_DIR is emptied and the loader runs without state (worst case: a duplicate).
STATE_DIR="${XDG_RUNTIME_DIR:-${CLAUDE_CONFIG_DIR:-$HOME/.claude}/state}/claude-model-profile"
(umask 077; mkdir -p "$STATE_DIR") 2>/dev/null
if [ -d "$STATE_DIR" ] && [ ! -L "$STATE_DIR" ] && [ -O "$STATE_DIR" ]; then
  chmod 700 "$STATE_DIR" 2>/dev/null
else
  STATE_DIR=""
fi
proc_rec=""
if [ -n "$STATE_DIR" ] && [ -n "${CLAUDE_PID:-}" ] && [ -r "/proc/$CLAUDE_PID/stat" ]; then
  pst="$(sed 's/.*) //' "/proc/$CLAUDE_PID/stat" 2>/dev/null | awk '{print $20}')"
  [ -n "$pst" ] && proc_rec="$STATE_DIR/proc-$CLAUDE_PID-$pst"
fi
if [ -z "$model" ] && [ "$event" = SessionStart ] && [ "$(pick source)" = clear ] \
   && [ -n "$proc_rec" ] && [ -r "$proc_rec" ]; then
  read -r model < "$proc_rec"
fi

# 2. An explicit --model on the parent process. This is the ONLY source available at startup.
if [ -z "$model" ] && [ -n "${CLAUDE_PID:-}" ] && [ -r "/proc/$CLAUDE_PID/cmdline" ]; then
  model="$(tr '\0' '\n' < "/proc/$CLAUDE_PID/cmdline" 2>/dev/null \
           | awk '/^--model$/{getline; print; exit} /^--model=/{sub(/^--model=/,""); print; exit}')"
fi

# 2b. ANTHROPIC_MODEL env var. Ranks BELOW an explicit --model flag, matching Claude Code's
#     own precedence (a flag beats the environment). Measured 2026-09-03: without this,
#     `ANTHROPIC_MODEL=claude-haiku-4-5-... claude -p` resolved to opus-5.
#     NOT included: ANTHROPIC_SMALL_FAST_MODEL — it names a *different* model for background
#     tasks, so using it here would mis-set the main session's profile.
if [ -z "$model" ] && [ -n "${ANTHROPIC_MODEL:-}" ]; then
  model="$ANTHROPIC_MODEL"
fi

# 3. Transcript: records the REAL resolved id (claude-opus-5, not the opus[1m] alias).
#    Empty at startup; valid on resume and after a model switch.
if [ -z "$model" ]; then
  tp="$(pick transcript_path)"
  if [ -n "$tp" ] && [ -s "$tp" ]; then
    model="$(grep -oE '"model":"[^"]*"' "$tp" 2>/dev/null | tail -1 | sed 's/.*:"//; s/"$//')"
  fi
fi

# 4. Configured default.
if [ -z "$model" ] && [ -r "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/settings.json" ]; then
  model="$(grep -oE '"model"[[:space:]]*:[[:space:]]*"[^"]*"' "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/settings.json" | head -1 | sed 's/.*:[[:space:]]*"//; s/"$//')"
fi

# Whatever the source, only a plausible model id may be recorded or echoed into context.
model_re='^[][A-Za-z0-9._:/@-]{1,128}$'
[[ "$model" =~ $model_re ]] || model=""

m="$(printf '%s' "$model" | tr '[:upper:]' '[:lower:]')"
case "$m" in
  *fable*5-2*|*fable*5.2*)  f=fable-5-2 ;;
  *fable*5-1*|*fable*5.1*)  f=fable-5-1 ;;
  *fable*)                  f=fable-5 ;;
  *haiku*5-5*|*haiku*5.5*)  f=haiku-5-5 ;;
  *haiku*)                  f=haiku-4-5 ;;
  *sonnet*5-6*|*sonnet*5.6*) f=sonnet-5-6 ;;
  *sonnet*5-5*|*sonnet*5.5*) f=sonnet-5-5 ;;
  *sonnet*)                 f=sonnet-5 ;;
  *opus*5-6*|*opus*5.6*)    f=opus-5-6 ;;
  *opus*5-5*|*opus*5.5*)    f=opus-5-5 ;;
  *opus*4-8*|*opus*4.8*)    f=opus-4-8 ;;
  *opus*)                   f=opus-5 ;;
  *)                        f="" ;;
esac

if [ -n "$proc_rec" ] && [ -n "$model" ]; then
  printf '%s\n' "$model" > "$proc_rec" 2>/dev/null
fi
# No profile for this model (unmapped name, or the mapped file is missing). Owner decision
# 2026-09-16: inject a short notice instead of silently leaving the previous model's profile
# in force. Dedupe key "none:<model>" so a repeat event for the same unknown model is skipped.
P=""
[ -n "$f" ] && [ -r "$PROFILES/$f.md" ] && P="$PROFILES/$f.md"
[ -z "$P" ] && f="none:${model:-unknown}"

# The CLI validates hookSpecificOutput.hookEventName against the event that ran it. This
# script used to hardcode "SessionStart", so every PostModelSwitch run was rejected with
# "Hook returned incorrect event name: expected 'PostModelSwitch' but got 'SessionStart'"
# and its profile never reached the model. Echo the real event; emit nothing for any event
# this loader was not designed for, rather than output the CLI would reject.
case "$event" in
  SessionStart|PostModelSwitch) ;;
  *) exit 0 ;;
esac

# De-duplicate — must not depend on which event runs first. On resume both SessionStart(resume)
# and PostModelSwitch(resume) fire for the same restored model, and their ORDER DIFFERS BY PATH:
#   - `claude -p --resume <id>`: SessionStart first, PostModelSwitch after it (measured 3/3).
#   - interactive `claude --resume` + session picker: PostModelSwitch FIRST, SessionStart ~1 ms
#     later, effectively concurrent (measured 2026-09-16; debug log showed both delivering the
#     3,526-char profile at 18:37:00.289/.290).
# A first version assumed SessionStart-first and duplicated the profile on the interactive path.
# Rules, serialized per session with flock, state = "<profile> <epoch> <event that injected>":
#   - PostModelSwitch: skip when the recorded profile already matches (a real switch changes it).
#   - SessionStart(resume): skip only when a PostModelSwitch injected this same profile <=10 s ago.
#   - SessionStart(startup|clear|compact): always inject — those begin a fresh context.
# The claim is written before emitting, inside the lock. If the lock times out, inject anyway:
# a duplicate profile is cheaper than a missing one.
sid="$(pick session_id)"
src="$(pick source)"
# Transcript check — survives reboot, unlike the tmpfs state below. Measured 2026-09-16 via a local
# request-capture proxy: the CLI drops a SessionStart context only when its text is IDENTICAL to one
# already in the session, and never de-duplicates PostModelSwitch context. So an interactive resume
# with no tmpfs state (e.g. after reboot) sent the profile twice. Skip a resume or switch when the
# last profile the transcript records as injected is already this one.
if [ "$event" = PostModelSwitch ] || [ "$src" = resume ]; then
  tp="$(pick transcript_path)"
  if [ -n "$tp" ] && [ -r "$tp" ]; then
    last="$(grep -F '"type":"hook_additional_context"' "$tp" 2>/dev/null \
            | grep -oE "Layer A profile '[a-z0-9-]+'|resolved as: [^ ]+ -> NO Layer A profile" | tail -1)"
    case "$last" in
      "Layer A profile '"*) tkey="${last#Layer A profile \'}"; tkey="${tkey%\'}" ;;
      "resolved as: "*)     tkey="${last#resolved as: }"; tkey="none:${tkey%% -> NO Layer A profile}" ;;
      *)                    tkey="" ;;
    esac
    [ -n "$tkey" ] && [ "$tkey" = "$f" ] && exit 0
  fi
fi
case "$sid" in *[!A-Za-z0-9_-]*) sid="" ;; esac   # used as a file name: no path characters
if [ -n "$sid" ] && [ -n "$STATE_DIR" ]; then
  state="$STATE_DIR/$sid"
  exec 9>"$state.lock" && flock -w 5 9 2>/dev/null
  sprof=""; sts=""; sev=""
  [ -r "$state" ] && read -r sprof sts sev < "$state"
  case "${sts:-}" in ''|*[!0-9]*) sts=0 ;; esac
  now="$(date +%s)"
  if [ "${sprof:-}" = "$f" ]; then
    [ "$event" = PostModelSwitch ] && exit 0
    [ "$event" = SessionStart ] && [ "$src" = resume ] && [ "${sev:-}" = PostModelSwitch ] \
      && [ $((now - sts)) -le 10 ] && exit 0
  fi
  printf '%s %s %s\n' "$f" "$now" "$event" > "$state" 2>/dev/null
fi

body=""; [ -n "$P" ] && body="$(cat "$P")"
# -I: isolated mode, so a json.py in the session's working directory (e.g. a cloned repo) or
# PYTHON* variables cannot be loaded by this hook.
python3 -I - "$body" "$f" "$model" "$event" <<'PY' 2>/dev/null || exit 0
import json,sys
body,prof,model,event = sys.argv[1],sys.argv[2],sys.argv[3],sys.argv[4]
if prof.startswith("none:"):
    ctx = (f"Active model resolved as: {model or 'unknown'} -> NO Layer A profile exists for this model. "
           "Any model profile injected earlier in this conversation belongs to a different model and "
           "no longer applies; follow the kernel (~/.claude/rules/00-kernel.md) with default behavior.")
else:
    # Header must not embed the raw model string: it varies by resolution path (opus[1m] vs
    # claude-opus-5), which defeats the CLI's identical-text de-duplication on resume.
    ctx = f"Active model family -> Layer A profile '{prof}'.\n\n{body}"
print(json.dumps({"hookSpecificOutput":{"hookEventName":event,"additionalContext":ctx}}))
PY
exit 0
