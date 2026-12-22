#!/bin/sh
# Safe POSIX installer for Universal Doctrine R16. Never overwrites or moves user files.
set -eu
usage() {
  printf 'Usage: sh install.sh check|install|remove claude-code|codex|copilot|antigravity|cursor <project-folder|--user>\n' >&2
  exit 2
}
[ "$#" -eq 3 ] || usage
ACT=$1; TOOL=$2; RAW=$3
case "$ACT" in check|install|remove) ;; *) usage ;; esac
case "$TOOL" in claude-code|codex|copilot|antigravity|cursor) ;; *) usage ;; esac
case "$0" in */*) SDIR=${0%/*} ;; *) SDIR=. ;; esac
case "$SDIR" in -*) SDIR="./$SDIR" ;; esac
ROOT=$(cd -- "$SDIR" && pwd -P && printf x); ROOT=${ROOT%x}; ROOT=${ROOT%?}
MODE=project
if [ "$RAW" = "--user" ]; then
  MODE=user
  [ "$TOOL" = "antigravity" ] || [ "$TOOL" = "cursor" ] && { printf '%s has no confirmed official user-wide folder; pass a project folder.\n' "$TOOL" >&2; exit 2; }
  RAW=${HOME:-}
  [ -n "$RAW" ] || { printf 'HOME is not set.\n' >&2; exit 2; }
fi
case "$RAW" in -*) RAW="./$RAW" ;; esac
DEST=$(cd -- "$RAW" 2>/dev/null && pwd -P && printf x) || { printf 'Target folder does not exist: %s\n' "$3" >&2; exit 2; }
DEST=${DEST%x}; DEST=${DEST%?}
[ "$DEST" = "/" ] && { printf 'Refusing root directory /.\n' >&2; exit 2; }
case "$TOOL:$MODE" in
  claude-code:project) PAIRS='claude-code/CLAUDE.md:CLAUDE.md claude-code/.claude/rules/00-kernel.md:.claude/rules/00-kernel.md claude-code/.claude/rules/01-claude-code.md:.claude/rules/01-claude-code.md claude-code/.claude/skills/session-continuity/SKILL.md:.claude/skills/session-continuity/SKILL.md claude-code/.claude/skills/smart-caveman/SKILL.md:.claude/skills/smart-caveman/SKILL.md claude-code/.claude/skills/copy-ready-prompt-cards/SKILL.md:.claude/skills/copy-ready-prompt-cards/SKILL.md claude-code/.claude/skills/current-model-prompting/SKILL.md:.claude/skills/current-model-prompting/SKILL.md claude-code/.claude/skills/current-model-prompting/references/anthropic.md:.claude/skills/current-model-prompting/references/anthropic.md claude-code/.claude/skills/current-model-prompting/references/openai.md:.claude/skills/current-model-prompting/references/openai.md claude-code/.claude/skills/current-model-prompting/references/google.md:.claude/skills/current-model-prompting/references/google.md claude-code/.claude/skills/current-model-prompting/references/copilot.md:.claude/skills/current-model-prompting/references/copilot.md claude-code/.claude/skills/current-model-prompting/references/cursor.md:.claude/skills/current-model-prompting/references/cursor.md claude-code/.claude/skills/diagnostics/SKILL.md:.claude/skills/diagnostics/SKILL.md claude-code/.claude/skills/change-control/SKILL.md:.claude/skills/change-control/SKILL.md claude-code/.claude/skills/context-lifecycle/SKILL.md:.claude/skills/context-lifecycle/SKILL.md claude-code/.claude/skills/peer-collaboration/SKILL.md:.claude/skills/peer-collaboration/SKILL.md claude-code/.claude/skills/shell-environment/SKILL.md:.claude/skills/shell-environment/SKILL.md claude-code/.claude/skills/autonomy-privilege/SKILL.md:.claude/skills/autonomy-privilege/SKILL.md claude-code/.claude/skills/invocation-economy/SKILL.md:.claude/skills/invocation-economy/SKILL.md claude-code/.claude/skills/outcome-verification/SKILL.md:.claude/skills/outcome-verification/SKILL.md claude-code/.claude/skills/approval-efficiency/SKILL.md:.claude/skills/approval-efficiency/SKILL.md claude-code/model-profiles/fable-5-2.md:.claude/model-profiles/fable-5-2.md claude-code/model-profiles/opus-5-5.md:.claude/model-profiles/opus-5-5.md claude-code/model-profiles/opus-5-6.md:.claude/model-profiles/opus-5-6.md claude-code/model-profiles/sonnet-5-5.md:.claude/model-profiles/sonnet-5-5.md claude-code/model-profiles/sonnet-5-6.md:.claude/model-profiles/sonnet-5-6.md claude-code/model-profiles/haiku-5-5.md:.claude/model-profiles/haiku-5-5.md claude-code/.claude/hooks/model-profile-loader.sh:.claude/hooks/model-profile-loader.sh' ;;
  claude-code:user) PAIRS='claude-code/.claude/rules/00-kernel.md:.claude/rules/00-kernel.md claude-code/.claude/rules/01-claude-code.md:.claude/rules/01-claude-code.md claude-code/.claude/skills/session-continuity/SKILL.md:.claude/skills/session-continuity/SKILL.md claude-code/.claude/skills/smart-caveman/SKILL.md:.claude/skills/smart-caveman/SKILL.md claude-code/.claude/skills/copy-ready-prompt-cards/SKILL.md:.claude/skills/copy-ready-prompt-cards/SKILL.md claude-code/.claude/skills/current-model-prompting/SKILL.md:.claude/skills/current-model-prompting/SKILL.md claude-code/.claude/skills/current-model-prompting/references/anthropic.md:.claude/skills/current-model-prompting/references/anthropic.md claude-code/.claude/skills/current-model-prompting/references/openai.md:.claude/skills/current-model-prompting/references/openai.md claude-code/.claude/skills/current-model-prompting/references/google.md:.claude/skills/current-model-prompting/references/google.md claude-code/.claude/skills/current-model-prompting/references/copilot.md:.claude/skills/current-model-prompting/references/copilot.md claude-code/.claude/skills/current-model-prompting/references/cursor.md:.claude/skills/current-model-prompting/references/cursor.md claude-code/.claude/skills/diagnostics/SKILL.md:.claude/skills/diagnostics/SKILL.md claude-code/.claude/skills/change-control/SKILL.md:.claude/skills/change-control/SKILL.md claude-code/.claude/skills/context-lifecycle/SKILL.md:.claude/skills/context-lifecycle/SKILL.md claude-code/.claude/skills/peer-collaboration/SKILL.md:.claude/skills/peer-collaboration/SKILL.md claude-code/.claude/skills/shell-environment/SKILL.md:.claude/skills/shell-environment/SKILL.md claude-code/.claude/skills/autonomy-privilege/SKILL.md:.claude/skills/autonomy-privilege/SKILL.md claude-code/.claude/skills/invocation-economy/SKILL.md:.claude/skills/invocation-economy/SKILL.md claude-code/.claude/skills/outcome-verification/SKILL.md:.claude/skills/outcome-verification/SKILL.md claude-code/.claude/skills/approval-efficiency/SKILL.md:.claude/skills/approval-efficiency/SKILL.md claude-code/model-profiles/fable-5-2.md:.claude/model-profiles/fable-5-2.md claude-code/model-profiles/opus-5-5.md:.claude/model-profiles/opus-5-5.md claude-code/model-profiles/opus-5-6.md:.claude/model-profiles/opus-5-6.md claude-code/model-profiles/sonnet-5-5.md:.claude/model-profiles/sonnet-5-5.md claude-code/model-profiles/sonnet-5-6.md:.claude/model-profiles/sonnet-5-6.md claude-code/model-profiles/haiku-5-5.md:.claude/model-profiles/haiku-5-5.md claude-code/.claude/hooks/model-profile-loader.sh:.claude/hooks/model-profile-loader.sh' ;;
  codex:project) PAIRS='codex/AGENTS.md:AGENTS.md codex/.agents/skills/doctrine-continuity/SKILL.md:.agents/skills/doctrine-continuity/SKILL.md codex/.agents/skills/smart-caveman/SKILL.md:.agents/skills/smart-caveman/SKILL.md codex/.agents/skills/copy-ready-prompt-cards/SKILL.md:.agents/skills/copy-ready-prompt-cards/SKILL.md codex/.agents/skills/current-model-prompting/SKILL.md:.agents/skills/current-model-prompting/SKILL.md codex/.agents/skills/current-model-prompting/references/anthropic.md:.agents/skills/current-model-prompting/references/anthropic.md codex/.agents/skills/current-model-prompting/references/openai.md:.agents/skills/current-model-prompting/references/openai.md codex/.agents/skills/current-model-prompting/references/google.md:.agents/skills/current-model-prompting/references/google.md codex/.agents/skills/current-model-prompting/references/copilot.md:.agents/skills/current-model-prompting/references/copilot.md codex/.agents/skills/current-model-prompting/references/cursor.md:.agents/skills/current-model-prompting/references/cursor.md codex/.agents/skills/diagnostics/SKILL.md:.agents/skills/diagnostics/SKILL.md codex/.agents/skills/change-control/SKILL.md:.agents/skills/change-control/SKILL.md codex/.agents/skills/context-lifecycle/SKILL.md:.agents/skills/context-lifecycle/SKILL.md codex/.agents/skills/peer-collaboration/SKILL.md:.agents/skills/peer-collaboration/SKILL.md codex/.agents/skills/shell-environment/SKILL.md:.agents/skills/shell-environment/SKILL.md codex/.agents/skills/autonomy-privilege/SKILL.md:.agents/skills/autonomy-privilege/SKILL.md codex/.agents/skills/invocation-economy/SKILL.md:.agents/skills/invocation-economy/SKILL.md codex/.agents/skills/outcome-verification/SKILL.md:.agents/skills/outcome-verification/SKILL.md codex/.agents/skills/approval-efficiency/SKILL.md:.agents/skills/approval-efficiency/SKILL.md codex/model-profiles/gpt-6-3-astra.md:model-profiles/gpt-6-3-astra.md codex/model-profiles/gpt-6-2-sol.md:model-profiles/gpt-6-2-sol.md codex/model-profiles/gpt-6-1-terra.md:model-profiles/gpt-6-1-terra.md codex/model-profiles/gpt-6-luna.md:model-profiles/gpt-6-luna.md codex/model-profiles/gpt-6-sol.md:model-profiles/gpt-6-sol.md' ;;
  codex:user) PAIRS='codex/AGENTS.md:.codex/AGENTS.md codex/.agents/skills/doctrine-continuity/SKILL.md:.agents/skills/doctrine-continuity/SKILL.md codex/.agents/skills/smart-caveman/SKILL.md:.agents/skills/smart-caveman/SKILL.md codex/.agents/skills/copy-ready-prompt-cards/SKILL.md:.agents/skills/copy-ready-prompt-cards/SKILL.md codex/.agents/skills/current-model-prompting/SKILL.md:.agents/skills/current-model-prompting/SKILL.md codex/.agents/skills/current-model-prompting/references/anthropic.md:.agents/skills/current-model-prompting/references/anthropic.md codex/.agents/skills/current-model-prompting/references/openai.md:.agents/skills/current-model-prompting/references/openai.md codex/.agents/skills/current-model-prompting/references/google.md:.agents/skills/current-model-prompting/references/google.md codex/.agents/skills/current-model-prompting/references/copilot.md:.agents/skills/current-model-prompting/references/copilot.md codex/.agents/skills/current-model-prompting/references/cursor.md:.agents/skills/current-model-prompting/references/cursor.md codex/.agents/skills/diagnostics/SKILL.md:.agents/skills/diagnostics/SKILL.md codex/.agents/skills/change-control/SKILL.md:.agents/skills/change-control/SKILL.md codex/.agents/skills/context-lifecycle/SKILL.md:.agents/skills/context-lifecycle/SKILL.md codex/.agents/skills/peer-collaboration/SKILL.md:.agents/skills/peer-collaboration/SKILL.md codex/.agents/skills/shell-environment/SKILL.md:.agents/skills/shell-environment/SKILL.md codex/.agents/skills/autonomy-privilege/SKILL.md:.agents/skills/autonomy-privilege/SKILL.md codex/.agents/skills/invocation-economy/SKILL.md:.agents/skills/invocation-economy/SKILL.md codex/.agents/skills/outcome-verification/SKILL.md:.agents/skills/outcome-verification/SKILL.md codex/.agents/skills/approval-efficiency/SKILL.md:.agents/skills/approval-efficiency/SKILL.md codex/model-profiles/gpt-6-3-astra.md:.codex/model-profiles/gpt-6-3-astra.md codex/model-profiles/gpt-6-2-sol.md:.codex/model-profiles/gpt-6-2-sol.md codex/model-profiles/gpt-6-1-terra.md:.codex/model-profiles/gpt-6-1-terra.md codex/model-profiles/gpt-6-luna.md:.codex/model-profiles/gpt-6-luna.md codex/model-profiles/gpt-6-sol.md:.codex/model-profiles/gpt-6-sol.md' ;;
  copilot:project) PAIRS='copilot/.github/copilot-instructions.md:.github/copilot-instructions.md copilot/.github/instructions/doctrine-procedures.instructions.md:.github/instructions/doctrine-procedures.instructions.md copilot/.github/skills/doctrine-continuity/SKILL.md:.github/skills/doctrine-continuity/SKILL.md copilot/.github/skills/smart-caveman/SKILL.md:.github/skills/smart-caveman/SKILL.md copilot/.github/skills/copy-ready-prompt-cards/SKILL.md:.github/skills/copy-ready-prompt-cards/SKILL.md copilot/.github/skills/current-model-prompting/SKILL.md:.github/skills/current-model-prompting/SKILL.md copilot/.github/skills/current-model-prompting/references/anthropic.md:.github/skills/current-model-prompting/references/anthropic.md copilot/.github/skills/current-model-prompting/references/openai.md:.github/skills/current-model-prompting/references/openai.md copilot/.github/skills/current-model-prompting/references/google.md:.github/skills/current-model-prompting/references/google.md copilot/.github/skills/current-model-prompting/references/copilot.md:.github/skills/current-model-prompting/references/copilot.md copilot/.github/skills/current-model-prompting/references/cursor.md:.github/skills/current-model-prompting/references/cursor.md copilot/.github/skills/diagnostics/SKILL.md:.github/skills/diagnostics/SKILL.md copilot/.github/skills/change-control/SKILL.md:.github/skills/change-control/SKILL.md copilot/.github/skills/context-lifecycle/SKILL.md:.github/skills/context-lifecycle/SKILL.md copilot/.github/skills/peer-collaboration/SKILL.md:.github/skills/peer-collaboration/SKILL.md copilot/.github/skills/shell-environment/SKILL.md:.github/skills/shell-environment/SKILL.md copilot/.github/skills/autonomy-privilege/SKILL.md:.github/skills/autonomy-privilege/SKILL.md copilot/.github/skills/invocation-economy/SKILL.md:.github/skills/invocation-economy/SKILL.md copilot/.github/skills/outcome-verification/SKILL.md:.github/skills/outcome-verification/SKILL.md copilot/.github/skills/approval-efficiency/SKILL.md:.github/skills/approval-efficiency/SKILL.md copilot/model-profiles/copilot-supported-models.md:model-profiles/copilot-supported-models.md' ;;
  copilot:user) PAIRS='copilot/.github/skills/doctrine-continuity/SKILL.md:.copilot/skills/doctrine-continuity/SKILL.md copilot/.github/skills/smart-caveman/SKILL.md:.copilot/skills/smart-caveman/SKILL.md copilot/.github/skills/copy-ready-prompt-cards/SKILL.md:.copilot/skills/copy-ready-prompt-cards/SKILL.md copilot/.github/skills/current-model-prompting/SKILL.md:.copilot/skills/current-model-prompting/SKILL.md copilot/.github/skills/current-model-prompting/references/anthropic.md:.copilot/skills/current-model-prompting/references/anthropic.md copilot/.github/skills/current-model-prompting/references/openai.md:.copilot/skills/current-model-prompting/references/openai.md copilot/.github/skills/current-model-prompting/references/google.md:.copilot/skills/current-model-prompting/references/google.md copilot/.github/skills/current-model-prompting/references/copilot.md:.copilot/skills/current-model-prompting/references/copilot.md copilot/.github/skills/current-model-prompting/references/cursor.md:.copilot/skills/current-model-prompting/references/cursor.md copilot/.github/skills/diagnostics/SKILL.md:.copilot/skills/diagnostics/SKILL.md copilot/.github/skills/change-control/SKILL.md:.copilot/skills/change-control/SKILL.md copilot/.github/skills/context-lifecycle/SKILL.md:.copilot/skills/context-lifecycle/SKILL.md copilot/.github/skills/peer-collaboration/SKILL.md:.copilot/skills/peer-collaboration/SKILL.md copilot/.github/skills/shell-environment/SKILL.md:.copilot/skills/shell-environment/SKILL.md copilot/.github/skills/autonomy-privilege/SKILL.md:.copilot/skills/autonomy-privilege/SKILL.md copilot/.github/skills/invocation-economy/SKILL.md:.copilot/skills/invocation-economy/SKILL.md copilot/.github/skills/outcome-verification/SKILL.md:.copilot/skills/outcome-verification/SKILL.md copilot/.github/skills/approval-efficiency/SKILL.md:.copilot/skills/approval-efficiency/SKILL.md copilot/model-profiles/copilot-supported-models.md:.copilot/model-profiles/copilot-supported-models.md' ;;
  antigravity:project) PAIRS='antigravity/.agents/doctrine/universal/KERNEL.md:.agents/doctrine/universal/KERNEL.md antigravity/.agents/rules/universal-doctrine.md:.agents/rules/universal-doctrine.md antigravity/.agents/rules/universal-doctrine-procedures.md:.agents/rules/universal-doctrine-procedures.md antigravity/.agents/skills/universal-doctrine-antigravity-continuity/SKILL.md:.agents/skills/universal-doctrine-antigravity-continuity/SKILL.md antigravity/.agents/skills/smart-caveman/SKILL.md:.agents/skills/smart-caveman/SKILL.md antigravity/.agents/skills/copy-ready-prompt-cards/SKILL.md:.agents/skills/copy-ready-prompt-cards/SKILL.md antigravity/.agents/skills/current-model-prompting/SKILL.md:.agents/skills/current-model-prompting/SKILL.md antigravity/.agents/skills/current-model-prompting/references/anthropic.md:.agents/skills/current-model-prompting/references/anthropic.md antigravity/.agents/skills/current-model-prompting/references/openai.md:.agents/skills/current-model-prompting/references/openai.md antigravity/.agents/skills/current-model-prompting/references/google.md:.agents/skills/current-model-prompting/references/google.md antigravity/.agents/skills/current-model-prompting/references/copilot.md:.agents/skills/current-model-prompting/references/copilot.md antigravity/.agents/skills/current-model-prompting/references/cursor.md:.agents/skills/current-model-prompting/references/cursor.md antigravity/.agents/skills/diagnostics/SKILL.md:.agents/skills/diagnostics/SKILL.md antigravity/.agents/skills/change-control/SKILL.md:.agents/skills/change-control/SKILL.md antigravity/.agents/skills/context-lifecycle/SKILL.md:.agents/skills/context-lifecycle/SKILL.md antigravity/.agents/skills/peer-collaboration/SKILL.md:.agents/skills/peer-collaboration/SKILL.md antigravity/.agents/skills/shell-environment/SKILL.md:.agents/skills/shell-environment/SKILL.md antigravity/.agents/skills/autonomy-privilege/SKILL.md:.agents/skills/autonomy-privilege/SKILL.md antigravity/.agents/skills/invocation-economy/SKILL.md:.agents/skills/invocation-economy/SKILL.md antigravity/.agents/skills/outcome-verification/SKILL.md:.agents/skills/outcome-verification/SKILL.md antigravity/.agents/skills/approval-efficiency/SKILL.md:.agents/skills/approval-efficiency/SKILL.md antigravity/model-profiles/gemini-4-carbon.md:model-profiles/gemini-4-carbon.md antigravity/model-profiles/gemini-4-neon.md:model-profiles/gemini-4-neon.md antigravity/model-profiles/gemini-helium.md:model-profiles/gemini-helium.md antigravity/model-profiles/gemini-3-5-flash-lite.md:model-profiles/gemini-3-5-flash-lite.md' ;;
  cursor:project) PAIRS='cursor/.cursor/rules/universal-doctrine.mdc:.cursor/rules/universal-doctrine.mdc cursor/.cursor/skills/doctrine-continuity/SKILL.md:.cursor/skills/doctrine-continuity/SKILL.md cursor/.cursor/skills/smart-caveman/SKILL.md:.cursor/skills/smart-caveman/SKILL.md cursor/.cursor/skills/copy-ready-prompt-cards/SKILL.md:.cursor/skills/copy-ready-prompt-cards/SKILL.md cursor/.cursor/skills/current-model-prompting/SKILL.md:.cursor/skills/current-model-prompting/SKILL.md cursor/.cursor/skills/current-model-prompting/references/anthropic.md:.cursor/skills/current-model-prompting/references/anthropic.md cursor/.cursor/skills/current-model-prompting/references/openai.md:.cursor/skills/current-model-prompting/references/openai.md cursor/.cursor/skills/current-model-prompting/references/google.md:.cursor/skills/current-model-prompting/references/google.md cursor/.cursor/skills/current-model-prompting/references/copilot.md:.cursor/skills/current-model-prompting/references/copilot.md cursor/.cursor/skills/current-model-prompting/references/cursor.md:.cursor/skills/current-model-prompting/references/cursor.md cursor/.cursor/skills/diagnostics/SKILL.md:.cursor/skills/diagnostics/SKILL.md cursor/.cursor/skills/change-control/SKILL.md:.cursor/skills/change-control/SKILL.md cursor/.cursor/skills/context-lifecycle/SKILL.md:.cursor/skills/context-lifecycle/SKILL.md cursor/.cursor/skills/peer-collaboration/SKILL.md:.cursor/skills/peer-collaboration/SKILL.md cursor/.cursor/skills/shell-environment/SKILL.md:.cursor/skills/shell-environment/SKILL.md cursor/.cursor/skills/autonomy-privilege/SKILL.md:.cursor/skills/autonomy-privilege/SKILL.md cursor/.cursor/skills/invocation-economy/SKILL.md:.cursor/skills/invocation-economy/SKILL.md cursor/.cursor/skills/outcome-verification/SKILL.md:.cursor/skills/outcome-verification/SKILL.md cursor/.cursor/skills/approval-efficiency/SKILL.md:.cursor/skills/approval-efficiency/SKILL.md cursor/model-profiles/composer-2-5.md:model-profiles/composer-2-5.md cursor/model-profiles/grok-4-7.md:model-profiles/grok-4-7.md' ;;
esac
TMP=""
cleanup() { if [ -n "$TMP" ]; then rm -f -- "$TMP" 2>/dev/null || true; fi; }
trap cleanup EXIT
trap 'cleanup; exit 129' HUP
trap 'cleanup; exit 130' INT
trap 'cleanup; exit 143' TERM
bad_parent() {
  rem=$1; cur=""
  while :; do
    case "$rem" in */*) part=${rem%%/*}; rem=${rem#*/} ;; *) return 1 ;; esac
    cur=${cur:+$cur/}$part
    if [ -L "$DEST/$cur" ] || { [ -e "$DEST/$cur" ] && [ ! -d "$DEST/$cur" ]; }; then
      printf '%s/%s' "$DEST" "$cur"; return 0
    fi
  done
}
if [ "$ACT" = "remove" ]; then
  SHARED_KEEP=""
  if [ "$MODE" = "project" ]; then
    [ "$TOOL" = "codex" ] && { [ -e "$DEST/.agents/rules/universal-doctrine.md" ] || [ -L "$DEST/.agents/rules/universal-doctrine.md" ]; } && SHARED_KEEP="antigravity"
    [ "$TOOL" = "antigravity" ] && { [ -e "$DEST/AGENTS.md" ] || [ -L "$DEST/AGENTS.md" ]; } && SHARED_KEEP="codex"
  fi
  for pair in $PAIRS; do
    src="$ROOT/${pair%%:*}"; rel=${pair#*:}; dst="$DEST/$rel"
    bp=$(bad_parent "$rel") && { printf 'Kept (blocked parent): %s\n' "$bp"; continue; }
    if [ -n "$SHARED_KEEP" ]; then
      case "$rel" in
        .agents/skills/smart-caveman/SKILL.md|.agents/skills/copy-ready-prompt-cards/SKILL.md|.agents/skills/current-model-prompting/*)
          [ -e "$dst" ] || [ -L "$dst" ] && printf 'Kept (shared with %s): %s\n' "$SHARED_KEEP" "$dst"
          continue ;;
      esac
    fi
    if [ -L "$dst" ]; then
      printf 'Kept (symlink): %s\n' "$dst"
    elif [ ! -e "$dst" ]; then
      continue
    elif [ ! -f "$dst" ]; then
      printf 'Kept (not a regular file): %s\n' "$dst"
    elif cmp -s -- "$src" "$dst"; then
      rm -- "$dst"
      printf 'Removed: %s\n' "$dst"
      rdir=$rel
      while :; do
        case "$rdir" in */*) rdir=${rdir%/*} ;; *) break ;; esac
        rmdir -- "$DEST/$rdir" 2>/dev/null || break
      done
    else
      printf 'Kept (changed): %s\n' "$dst"
    fi
  done
  exit 0
fi
CONFLICT=0; NEED=0
for pair in $PAIRS; do
  src="$ROOT/${pair%%:*}"; rel=${pair#*:}; dst="$DEST/$rel"
  [ -f "$src" ] || { printf 'Package file missing: %s\n' "$src" >&2; exit 2; }
  bp=$(bad_parent "$rel") && { printf 'Conflict (merge yourself): %s\n' "$bp"; CONFLICT=1; continue; }
  if [ -L "$dst" ]; then
    printf 'Conflict (merge yourself): %s\n' "$dst"; CONFLICT=1
  elif [ -e "$dst" ]; then
    if [ -f "$dst" ] && cmp -s -- "$src" "$dst"; then
      printf 'Already installed (identical): %s\n' "$dst"
    else
      printf 'Conflict (merge yourself): %s\n' "$dst"; CONFLICT=1
    fi
  else
    NEED=1
    [ "$ACT" = "check" ] && printf 'Would install: %s\n' "$dst"
  fi
done
[ "$CONFLICT" -eq 0 ] || { printf 'Nothing changed — merge the listed conflicts yourself.\n'; exit 1; }
[ "$ACT" = "check" ] && exit 0
[ "$NEED" -eq 0 ] && { printf 'Nothing to change.\n'; exit 0; }
for pair in $PAIRS; do
  src="$ROOT/${pair%%:*}"; rel=${pair#*:}; dst="$DEST/$rel"
  [ -e "$dst" ] && continue
  case "$rel" in */*) mkdir -p -- "$DEST/${rel%/*}" ;; esac
  TMP="$dst.doctrine-tmp.$$"
  cp -p -- "$src" "$TMP"
  cmp -s -- "$src" "$TMP" || { printf 'Copy incomplete: %s\n' "$dst" >&2; exit 1; }
  if ! ln -- "$TMP" "$dst" 2>/dev/null; then
    if [ -e "$dst" ] || [ -L "$dst" ]; then printf 'Conflict (appeared during install — merge yourself): %s\n' "$dst" >&2
    else printf 'Cannot hard-link on this filesystem (stop without overwriting): %s\n' "$dst" >&2; fi
    exit 1
  fi
  rm -f -- "$TMP"
  TMP=""
  printf 'Installed: %s\n' "$dst"
done
