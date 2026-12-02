#!/usr/bin/env bash
# Example for a separately authorized Claude Code cloud-environment setup script.
set -euo pipefail
umask 077
target="${HOME}/.claude/CLAUDE.md"
if [ -e "$target" ]; then
  printf 'personal CLAUDE.md already exists; leaving it unchanged\n'
  exit 0
fi
mkdir -p -m 700 "${HOME}/.claude"
cat > "$target" <<'PERSONAL_CLAUDE_MD'
# Personal Claude Code guidance
# Replace this example with owner-approved personal text before future setup use.
PERSONAL_CLAUDE_MD
chmod 600 "$target"
printf 'personal CLAUDE.md created\n'
exit 0
