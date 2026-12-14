# Profile: Files & On-Demand Retrieval (`cap-files-and-retrieval.md`)

Use when the chat surface has **verified** persistent instructions AND attached knowledge/file retrieval (e.g., Project files, Gem files, or API caller-provided file-read tools).

1. **Always loaded:** Canonical R16 kernel (`claude-code/.claude/rules/00-kernel.md`) + `universal-chat/BOOTSTRAP.md` + `universal-chat/REGISTRY.yaml`.
2. **On-demand retrieval:** Load individual skill files and contracts (`universal-chat/contracts/*`, `codex/.agents/skills/*/SKILL.md`, `claude-code/.claude/skills/{smart-caveman,copy-ready-prompt-cards}/SKILL.md`) only when triggered by task or alias match.
3. **Failure mode:** If a skill or repo file cannot be retrieved, mark it `UNAVAILABLE (not loaded)` per `universal-chat/contracts/degraded-fallback.md`; never guess its contents.
4. **Enforcement boundary:** File attachment does not establish technical sandboxing or access control.
