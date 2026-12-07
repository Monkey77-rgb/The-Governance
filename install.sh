#!/bin/sh
# Safe POSIX installer for Universal Doctrine R14. Never overwrites or moves user files.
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
  claude-code:project) PAIRS='claude-code/CLAUDE.md:CLAUDE.md claude-code/.claude/rules/00-kernel.md:.claude/rules/00-kernel.md claude-code/.claude/rules/01-claude-code.md:.claude/rules/01-claude-code.md claude-code/.claude/skills/session-continuity/SKILL.md:.claude/skills/session-continuity/SKILL.md claude-code/.claude/skills/smart-caveman/SKILL.md:.claude/skills/smart-caveman/SKILL.md claude-code/.claude/skills/copy-ready-prompt-cards/SKILL.md:.claude/skills/copy-ready-prompt-cards/SKILL.md claude-code/.claude/skills/diagnostics/SKILL.md:.claude/skills/diagnostics/SKILL.md claude-code/.claude/skills/change-control/SKILL.md:.claude/skills/change-control/SKILL.md claude-code/.claude/skills/context-lifecycle/SKILL.md:.claude/skills/context-lifecycle/SKILL.md claude-code/.claude/skills/peer-collaboration/SKILL.md:.claude/skills/peer-collaboration/SKILL.md claude-code/.claude/skills/shell-environment/SKILL.md:.claude/skills/shell-environment/SKILL.md claude-code/.claude/skills/autonomy-privilege/SKILL.md:.claude/skills/autonomy-privilege/SKILL.md claude-code/.claude/skills/invocation-economy/SKILL.md:.claude/skills/invocation-economy/SKILL.md claude-code/.claude/skills/outcome-verification/SKILL.md:.claude/skills/outcome-verification/SKILL.md claude-code/.claude/skills/approval-efficiency/SKILL.md:.claude/skills/approval-efficiency/SKILL.md' ;;
  claude-code:user) PAIRS='claude-code/.claude/rules/00-kernel.md:.claude/rules/00-kernel.md claude-code/.claude/rules/01-claude-code.md:.claude/rules/01-claude-code.md claude-code/.claude/skills/session-continuity/SKILL.md:.claude/skills/session-continuity/SKILL.md claude-code/.claude/skills/smart-caveman/SKILL.md:.claude/skills/smart-caveman/SKILL.md claude-code/.claude/skills/copy-ready-prompt-cards/SKILL.md:.claude/skills/copy-ready-prompt-cards/SKILL.md claude-code/.claude/skills/diagnostics/SKILL.md:.claude/skills/diagnostics/SKILL.md claude-code/.claude/skills/change-control/SKILL.md:.claude/skills/change-control/SKILL.md claude-code/.claude/skills/context-lifecycle/SKILL.md:.claude/skills/context-lifecycle/SKILL.md claude-code/.claude/skills/peer-collaboration/SKILL.md:.claude/skills/peer-collaboration/SKILL.md claude-code/.claude/skills/shell-environment/SKILL.md:.claude/skills/shell-environment/SKILL.md claude-code/.claude/skills/autonomy-privilege/SKILL.md:.claude/skills/autonomy-privilege/SKILL.md claude-code/.claude/skills/invocation-economy/SKILL.md:.claude/skills/invocation-economy/SKILL.md claude-code/.claude/skills/outcome-verification/SKILL.md:.claude/skills/outcome-verification/SKILL.md claude-code/.claude/skills/approval-efficiency/SKILL.md:.claude/skills/approval-efficiency/SKILL.md' ;;
  codex:project) PAIRS='codex/AGENTS.md:AGENTS.md codex/.agents/skills/doctrine-continuity/SKILL.md:.agents/skills/doctrine-continuity/SKILL.md codex/.agents/skills/smart-caveman/SKILL.md:.agents/skills/smart-caveman/SKILL.md codex/.agents/skills/copy-ready-prompt-cards/SKILL.md:.agents/skills/copy-ready-prompt-cards/SKILL.md' ;;
  codex:user) PAIRS='codex/AGENTS.md:.codex/AGENTS.md codex/.agents/skills/doctrine-continuity/SKILL.md:.agents/skills/doctrine-continuity/SKILL.md codex/.agents/skills/smart-caveman/SKILL.md:.agents/skills/smart-caveman/SKILL.md codex/.agents/skills/copy-ready-prompt-cards/SKILL.md:.agents/skills/copy-ready-prompt-cards/SKILL.md' ;;
  copilot:project) PAIRS='copilot/.github/copilot-instructions.md:.github/copilot-instructions.md copilot/.github/instructions/doctrine-procedures.instructions.md:.github/instructions/doctrine-procedures.instructions.md copilot/.github/skills/doctrine-continuity/SKILL.md:.github/skills/doctrine-continuity/SKILL.md copilot/.github/skills/smart-caveman/SKILL.md:.github/skills/smart-caveman/SKILL.md copilot/.github/skills/copy-ready-prompt-cards/SKILL.md:.github/skills/copy-ready-prompt-cards/SKILL.md' ;;
  copilot:user) PAIRS='copilot/.github/skills/doctrine-continuity/SKILL.md:.copilot/skills/doctrine-continuity/SKILL.md copilot/.github/skills/smart-caveman/SKILL.md:.copilot/skills/smart-caveman/SKILL.md copilot/.github/skills/copy-ready-prompt-cards/SKILL.md:.copilot/skills/copy-ready-prompt-cards/SKILL.md' ;;
  antigravity:project) PAIRS='antigravity/.agents/doctrine/universal/KERNEL.md:.agents/doctrine/universal/KERNEL.md antigravity/.agents/rules/universal-doctrine.md:.agents/rules/universal-doctrine.md antigravity/.agents/rules/universal-doctrine-procedures.md:.agents/rules/universal-doctrine-procedures.md antigravity/.agents/skills/universal-doctrine-antigravity-continuity/SKILL.md:.agents/skills/universal-doctrine-antigravity-continuity/SKILL.md antigravity/.agents/skills/smart-caveman/SKILL.md:.agents/skills/smart-caveman/SKILL.md antigravity/.agents/skills/copy-ready-prompt-cards/SKILL.md:.agents/skills/copy-ready-prompt-cards/SKILL.md' ;;
  cursor:project) PAIRS='cursor/.cursor/rules/universal-doctrine.mdc:.cursor/rules/universal-doctrine.mdc cursor/.cursor/skills/doctrine-continuity/SKILL.md:.cursor/skills/doctrine-continuity/SKILL.md cursor/.cursor/skills/smart-caveman/SKILL.md:.cursor/skills/smart-caveman/SKILL.md cursor/.cursor/skills/copy-ready-prompt-cards/SKILL.md:.cursor/skills/copy-ready-prompt-cards/SKILL.md' ;;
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
    if [ -n "$SHARED_KEEP" ] && { [ "$rel" = ".agents/skills/smart-caveman/SKILL.md" ] || [ "$rel" = ".agents/skills/copy-ready-prompt-cards/SKILL.md" ]; }; then
      [ -e "$dst" ] || [ -L "$dst" ] && printf 'Kept (shared with %s): %s\n' "$SHARED_KEEP" "$dst"
      continue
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
