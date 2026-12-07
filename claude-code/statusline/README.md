# Optional status bar for Claude Code

Not installed by default. Add it only if you want it.

Shows (left to right, shrinking to fit the window): plan name or API cost estimate · model and
effort · CTX / 5H / WK usage rings with reset times · CPU / GPU / RAM / SWAP rings · project folder.
Needs `bash` 5+, `jq`, and a Nerd Font for the ring icons. Linux reads `/proc`; GPU uses
`nvidia-smi` or the amdgpu `gpu_busy_percent` file when present, else the GPU ring is hidden.

## Setup
1. Copy `statusbar.sh` to `~/.claude/statusbar.sh` and `chmod 755` it.
2. Add to `~/.claude/settings.json`:
   ```json
   "statusLine": { "type": "command", "command": "~/.claude/statusbar.sh", "refreshInterval": 2 }
   ```
3. Start a new session. CTX appears after the first reply (Claude Code sends no context figure before that).

## Customize
| Setting | Effect |
|---|---|
| `STATUSLINE_ROWS=1` / `2` / `3` | one line (default), two lines, or three with cache % and version |
| `STATUSLINE_HIDE=cpu,gpu,swap` | hide parts: `cost effort cpu gpu ram swap folder ctx 5h wk` |
| `touch ~/.local/state/claude-statusline/PRICE_OFF` | hide the API cost estimate |
| `refreshInterval` in settings | seconds between redraws; remove it to redraw only on new messages |

It saves each session's latest status JSON (no prompts or replies) under
`~/.local/state/claude-statusline/`, mode 0700, for local usage tracking. Remove: delete the
`statusLine` entry from settings.json.
