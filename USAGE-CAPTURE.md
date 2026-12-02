# Optional usage capture

The examples are inert until the owner chooses a private capture directory, configures a status-line command, and tests it. `CAPTURE_DIR` must name an existing real directory owned by the current user with mode 0700; the scripts refuse a symlink or unsafe mode. The example scripts use GNU `stat` on Linux. Keep each `<model>-session-<id>.json` outside the repository; the model prefix prevents two tools using the same session ID and directory from overwriting each other. The scripts accept only a JSON string containing a 1–64 character ASCII session ID of letters, digits, underscore, or hyphen; missing or invalid IDs produce no file. The scripts retain selected usage fields only; neither script installs or changes settings. Before using a figure, verify the filename prefix and stored `provider` match the active model, and the stored session ID matches the active session and the capture timestamp is no more than five minutes old; otherwise say "not measured". These snapshots are advisory for one session. A session ID does not bind a provider account. Without separately verified account binding and a fresh sample, account-wide billing, quota, and admission figures are not measured.

| Model | Documented surface | Optional step | Limit |
|---|---|---|---|
| Claude Code | JSON on status-line command stdin, including `rate_limits.five_hour.used_percentage` and `rate_limits.seven_day.used_percentage` | Adapt `claude-code/statusline-capture.example.sh`; set `CAPTURE_DIR`; configure `statusLine` command manually | Plan/rate-limit fields may be absent. Do not infer them. |
| Antigravity CLI | JSON on status-line command stdin, including `quota` and `context_window` | Adapt `antigravity/statusline-capture.example.sh`; set `CAPTURE_DIR`; configure `statusLine` command manually | Example retains context percentage only. It discards the free-form quota map and cannot support quota claims. Applies to CLI, not verified for Antigravity IDE. |
| Codex | `tui.status_line` shows configured footer items | View footer manually. No documented export command established in checked source. | Local rollout JSONL is a possible fallback only after its schema and custody are verified; no collector shipped. |
| GitHub Copilot | IDE quota view and billing AI usage page | View usage manually. | Session files are documented, but `usage_record` schema and automatic capture are not source-supported here. |
| Cursor | No verified local usage status-line command in checked docs | No capture step. | Cursor docs redirect and current native contract remains unverified. |

Sources (official, checked 2026-12-02):
- Claude Code: https://code.claude.com/docs/en/statusline
- Antigravity CLI: https://antigravity.google/docs/cli/statusline/ and https://antigravity.google/docs/cli/commands/usage/
- Codex: https://developers.openai.com/codex/config-file/config-reference
- Copilot: https://docs.github.com/en/copilot/concepts/security-governance-and-network-settings/session-data and https://docs.github.com/en/copilot/how-tos/manage-and-track-spending/monitor-ai-usage
- Cursor: https://cursor.com/docs/rules (redirected; no usage contract inferred)

The Claude Code goal-loop workaround is an instruction for owner-reported Claude Code 2.1.334 Stop-hook behavior. It does not clear or pause a goal automatically. Other adapters have no goal-loop rule without an independently documented equivalent. There was no live activation test.

Antigravity quota bucket keys are free-form in the documented payload. The example discards the entire quota map, whether present or absent, and never stores its keys. Quota is not measured by this example.
