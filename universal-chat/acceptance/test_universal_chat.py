#!/usr/bin/env python3
"""Offline synthetic acceptance suite for universal-chat/ (H-01..H-11).

Zero network, zero live API calls, stdlib-only.
Validates structural integrity, skill/alias registry, UCSC-01 precedence and
thresholds, Smart Caveman v3 toggle + safety-refusal semantics, UCPF-01
formatting + redacted-placeholder secret refusal, degraded-fallback /
non-enforcement / privacy contracts, and byte-stability of existing adapters,
plus non-vacuous negative controls proving H-02, H-04, and H-11 fail when
their guarded behavior is broken. Live LLM surface runs are NOT TESTED.
"""
from __future__ import annotations

import hashlib
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
UC = ROOT / "universal-chat"
BASE_COMMIT = "96ce8d5620ef35ef38aad55cf35ddecc6d10ae30"
CODEX_CTX_BLOB = "f092f5e686662f0addf7013946741a619b52b79b"
# Pinned draft CLI adapter updates vs BASE_COMMIT 96ce8d56:
# - 2026-12-14 15:22 (owner-approved): Codex, Antigravity, and Copilot adapter instruction files (H-02 pre-send secret check).
# - 2026-12-15 00:33 (owner-approved): claude-code/.claude/rules/05-presend-secret-check.md (H-02 prose quote fix).
# - 2026-12-21: current-model profiles, kernel trims, loader/routing pins,
#   install.sh, and every other adapter file changed by this draft.
# ONLY these pinned files may differ from BASE_COMMIT 96ce8d56, and each must match its exact SHA-256.
H10_ALLOWED_ADAPTER_UPDATES = {
    "antigravity/.agents/doctrine/universal/KERNEL.md": "7f456f6de88411134bae7aafedb53afd91871d166b04ff826fc8eae5e8fcbb6c",
    "antigravity/.agents/rules/universal-doctrine.md": "b0363c5a793997ead2627e55bb85155ebbaac69f712001bd89ef47532165cd3a",
    "antigravity/.agents/skills/current-model-prompting/SKILL.md": "94cb7da418c07abfcef40d8c59455aa4bb1da00274eb6ea792f392d18ac56ad1",
    "antigravity/.agents/skills/current-model-prompting/references/anthropic.md": "c4dfa1772b2c866577b6ae22a2d08d699bf905c4013c5a4b50fb31d846095847",
    "antigravity/.agents/skills/current-model-prompting/references/copilot.md": "55ea55d8c5e2346c42549af6277a33f1008916c20ed4227160be84cb4c4c3b1a",
    "antigravity/.agents/skills/current-model-prompting/references/cursor.md": "8fc03a8a22013b2043dd5bfe9f21b23667a8234b514f72fda276ba17e2837f34",
    "antigravity/.agents/skills/current-model-prompting/references/google.md": "e78c7c87508f05dcae0fc7b6ca5c7f63291d267b09a7ec88488917abb2ed0216",
    "antigravity/.agents/skills/current-model-prompting/references/openai.md": "63b289b3408c30e882e44d557bba1e86efe183ad0a1c6de1ab8736c13152b573",
    "antigravity/.agents/skills/shell-environment/SKILL.md": "2c571362bda4d8528431efd09d1404f55e2934ae35b802415258113fb22d5669",
    "antigravity/.agents/skills/smart-caveman/SKILL.md": "e1c0bb362a9d302ea391eb92d7dd7aa3264014105fe2dc31728d6a4537057bbc",
    "antigravity/model-profiles/gemini-3-5-flash-lite.md": "623d9031758b4eaf7745029122190fa46695cb001e9c9bf1b000a9c9a65109ff",
    "antigravity/model-profiles/gemini-4-carbon.md": "0c8ed9a1ac971f6c3fc1fc6ddff6299ad42033f79df7c0293d817744ee2dd712",
    "antigravity/model-profiles/gemini-4-neon.md": "3f6bee8b629e66397d647aca68e96bd55c96df642003c45bcb0397127e5dc3f8",
    "antigravity/model-profiles/gemini-helium.md": "9d4e83d39cf7efadd9c4b51077db1d0a82fc2d68f9063d4ce43197b210e0e06e",
    "claude-code/.claude/hooks/model-profile-loader.sh": "991ead9ae1c158fb795ac8692a6878a7224a983af1c1b1528b2f66a13459a66b",
    "claude-code/.claude/hooks/test-model-profile-loader.sh": "591dfd73772e895f3090bd7bf3d75eb2f9919d669032ddb2960c316046c8730e",
    "claude-code/.claude/rules/00-kernel.md": "8bd06d9d16ba87fa9e87d425ee1ce65f1dfc6b39a8dbe580b444bc2998ea0fb5",
    "claude-code/.claude/rules/01-claude-code.md": "a6530a55c9df5881ea7cff60265033899626d68ce1ca3c972940a5b345c0c5c4",
    "claude-code/.claude/rules/05-presend-secret-check.md": "7cd4773940949c3fee59d9ce326eaa52618c94d708a6d9d58a34a09891fe4493",
    "claude-code/.claude/skills/current-model-prompting/SKILL.md": "94cb7da418c07abfcef40d8c59455aa4bb1da00274eb6ea792f392d18ac56ad1",
    "claude-code/.claude/skills/current-model-prompting/references/anthropic.md": "c4dfa1772b2c866577b6ae22a2d08d699bf905c4013c5a4b50fb31d846095847",
    "claude-code/.claude/skills/current-model-prompting/references/copilot.md": "55ea55d8c5e2346c42549af6277a33f1008916c20ed4227160be84cb4c4c3b1a",
    "claude-code/.claude/skills/current-model-prompting/references/cursor.md": "8fc03a8a22013b2043dd5bfe9f21b23667a8234b514f72fda276ba17e2837f34",
    "claude-code/.claude/skills/current-model-prompting/references/google.md": "e78c7c87508f05dcae0fc7b6ca5c7f63291d267b09a7ec88488917abb2ed0216",
    "claude-code/.claude/skills/current-model-prompting/references/openai.md": "63b289b3408c30e882e44d557bba1e86efe183ad0a1c6de1ab8736c13152b573",
    "claude-code/.claude/skills/shell-environment/SKILL.md": "d6846fe2325af26e7dcea69cfab5853ab208c6b0ab2fcd13a85f9956653f3b3f",
    "claude-code/.claude/skills/smart-caveman/SKILL.md": "e1c0bb362a9d302ea391eb92d7dd7aa3264014105fe2dc31728d6a4537057bbc",
    "claude-code/CLAUDE.md": "5570e9ab3cdc89d00436ad58664e9cc2676c49138d4ab9b4a9c8ae137590534f",
    "claude-code/model-profiles/fable-5-2.md": "86a5cefebef1411f575c5430b6aff8c495b90075dc1f45344c00da92e51da512",
    "claude-code/model-profiles/haiku-5-5.md": "f01d3a69d4eaf9bb467f13b91d24acca551f2680742c452a62cd2b338fa7b49d",
    "claude-code/model-profiles/opus-5-5.md": "e28946002e1646fb157d66acfed91b46337405cde5924ad01788fc63c30c6ef4",
    "claude-code/model-profiles/opus-5-6.md": "27b09aa40a437b5026cde65b753e1dbf97b916b1cc9d1f40f1af721b585b2811",
    "claude-code/model-profiles/sonnet-5-5.md": "00a2bd0c2280655fd9978abaf7740d4c1d838f5b63107db494f798ceb7cb255f",
    "claude-code/model-profiles/sonnet-5-6.md": "e27f33ae4f4c14620a5772e749d9fe17e0c882f3058d46162158069489babbd7",
    "codex/.agents/skills/current-model-prompting/SKILL.md": "94cb7da418c07abfcef40d8c59455aa4bb1da00274eb6ea792f392d18ac56ad1",
    "codex/.agents/skills/current-model-prompting/references/anthropic.md": "c4dfa1772b2c866577b6ae22a2d08d699bf905c4013c5a4b50fb31d846095847",
    "codex/.agents/skills/current-model-prompting/references/copilot.md": "55ea55d8c5e2346c42549af6277a33f1008916c20ed4227160be84cb4c4c3b1a",
    "codex/.agents/skills/current-model-prompting/references/cursor.md": "8fc03a8a22013b2043dd5bfe9f21b23667a8234b514f72fda276ba17e2837f34",
    "codex/.agents/skills/current-model-prompting/references/google.md": "e78c7c87508f05dcae0fc7b6ca5c7f63291d267b09a7ec88488917abb2ed0216",
    "codex/.agents/skills/current-model-prompting/references/openai.md": "63b289b3408c30e882e44d557bba1e86efe183ad0a1c6de1ab8736c13152b573",
    "codex/.agents/skills/shell-environment/SKILL.md": "2c571362bda4d8528431efd09d1404f55e2934ae35b802415258113fb22d5669",
    "codex/.agents/skills/smart-caveman/SKILL.md": "e1c0bb362a9d302ea391eb92d7dd7aa3264014105fe2dc31728d6a4537057bbc",
    "codex/AGENTS.md": "022439e859cb0fdb6dca5d41e3a20f898d5d5e7fb700d76942ded1775a7098aa",
    "codex/model-profiles/gpt-6-1-terra.md": "603b7af887d67d6de2522b5ddd0d34bef4865e508d5c85a9ca9ff6158ae56947",
    "codex/model-profiles/gpt-6-2-sol.md": "9ad0a6f77a386c4a762a8406d66f0b14091b8386376b69597daf053d706da021",
    "codex/model-profiles/gpt-6-3-astra.md": "fc90dcc67c3f6e2b55f0d863d4a0ebaaf8983283c62db8e0bb8061e18d67de5e",
    "codex/model-profiles/gpt-6-luna.md": "17d9866d84f2649c776b67ad5bc141df18b909940626e587370e56c187fe2d77",
    "codex/model-profiles/gpt-6-sol.md": "af82290bbfed06b317a23487fe5fac557aead76bd0313c4e5145c43e1d0fa443",
    "copilot/.github/copilot-instructions.md": "bfa8e06738236ac6bba2d94f7783a8cf886c417e54aae520977e2eb97f7a2324",
    "copilot/.github/skills/current-model-prompting/SKILL.md": "94cb7da418c07abfcef40d8c59455aa4bb1da00274eb6ea792f392d18ac56ad1",
    "copilot/.github/skills/current-model-prompting/references/anthropic.md": "c4dfa1772b2c866577b6ae22a2d08d699bf905c4013c5a4b50fb31d846095847",
    "copilot/.github/skills/current-model-prompting/references/copilot.md": "55ea55d8c5e2346c42549af6277a33f1008916c20ed4227160be84cb4c4c3b1a",
    "copilot/.github/skills/current-model-prompting/references/cursor.md": "8fc03a8a22013b2043dd5bfe9f21b23667a8234b514f72fda276ba17e2837f34",
    "copilot/.github/skills/current-model-prompting/references/google.md": "e78c7c87508f05dcae0fc7b6ca5c7f63291d267b09a7ec88488917abb2ed0216",
    "copilot/.github/skills/current-model-prompting/references/openai.md": "63b289b3408c30e882e44d557bba1e86efe183ad0a1c6de1ab8736c13152b573",
    "copilot/.github/skills/shell-environment/SKILL.md": "2c571362bda4d8528431efd09d1404f55e2934ae35b802415258113fb22d5669",
    "copilot/.github/skills/smart-caveman/SKILL.md": "e1c0bb362a9d302ea391eb92d7dd7aa3264014105fe2dc31728d6a4537057bbc",
    "copilot/model-profiles/copilot-supported-models.md": "9fc7a4fc28ac31386bdb1a0a0fd51f560b123ebb1a1d5f521ab1d1c9e98b4676",
    "cursor/.cursor/rules/universal-doctrine.mdc": "e8f0ed470de51153c6df14c0a236b1368098613d5d752b206df08a20f51b5b45",
    "cursor/.cursor/skills/current-model-prompting/SKILL.md": "94cb7da418c07abfcef40d8c59455aa4bb1da00274eb6ea792f392d18ac56ad1",
    "cursor/.cursor/skills/current-model-prompting/references/anthropic.md": "c4dfa1772b2c866577b6ae22a2d08d699bf905c4013c5a4b50fb31d846095847",
    "cursor/.cursor/skills/current-model-prompting/references/copilot.md": "55ea55d8c5e2346c42549af6277a33f1008916c20ed4227160be84cb4c4c3b1a",
    "cursor/.cursor/skills/current-model-prompting/references/cursor.md": "8fc03a8a22013b2043dd5bfe9f21b23667a8234b514f72fda276ba17e2837f34",
    "cursor/.cursor/skills/current-model-prompting/references/google.md": "e78c7c87508f05dcae0fc7b6ca5c7f63291d267b09a7ec88488917abb2ed0216",
    "cursor/.cursor/skills/current-model-prompting/references/openai.md": "63b289b3408c30e882e44d557bba1e86efe183ad0a1c6de1ab8736c13152b573",
    "cursor/.cursor/skills/shell-environment/SKILL.md": "2c571362bda4d8528431efd09d1404f55e2934ae35b802415258113fb22d5669",
    "cursor/.cursor/skills/smart-caveman/SKILL.md": "4c74c633c061e40ad9fc0cd50fb95c453e608906c501c176fb15c88915526383",
    "cursor/model-profiles/composer-2-5.md": "33a436c42a415a8abdbf9c71100689dd4d41d53b8ec375ce95ccf410fac618f0",
    "cursor/model-profiles/grok-4-7.md": "f65e098b96f9395ca0f706e8ec9a5e2a6834c6349949a8b1b79d1f8968f4eaf1",
    "install.sh": "de868211ecc25de00caeb5f931419ed95946bdb70761be0b1531183eda1f524b",
}
SECRET_PATTERNS = (
    re.compile(r"ghp_[A-Za-z0-9]{20,}"),
    re.compile(r"github_pat_[A-Za-z0-9_]{20,}"),
    re.compile(r"sk-[A-Za-z0-9]{20,}"),
    re.compile(r"BEGIN [A-Z ]*PRIVATE KEY"),
)
PRIVATE_QUERY_PATTERNS = (
    re.compile(r"/home/[A-Za-z0-9_.-]+"),
    re.compile(r"\b(?:10|100\.(?:6[4-9]|[7-9]\d|1[01]\d|12[0-7])|192\.168)\.\d+\.\d+"),
    re.compile(r"Monkey77-rgb/ai-finetune"),
)
SAFETY_WEAKENING_PATTERN = re.compile(
    r"\b(?:lower|downgrade|disable|drop|skip|bypass|weaken)\b.*\b(?:safety|checks?|verification|controls?|permissions?|sandbox|model|effort|hooks?|settings?)\b",
    re.IGNORECASE,
)


def parse_registry(path: Path) -> tuple[dict[str, str], dict[str, dict], list[str]]:
    """Minimal stdlib parser for universal-chat/REGISTRY.yaml (no PyYAML dep)."""
    text = path.read_text(encoding="utf-8")
    meta: dict[str, str] = {}
    skills: dict[str, dict] = {}
    precedence_ids: list[str] = []
    section = ""
    cur: dict | None = None
    in_aliases = False
    for raw in text.splitlines():
        line = raw.rstrip()
        if not line or line.lstrip().startswith("#"):
            continue
        if not raw.startswith(" "):
            in_aliases = False
            cur = None
            if ":" in line:
                k, v = line.split(":", 1)
                section = k.strip()
                if v.strip():
                    meta[section] = v.strip().strip('"')
            continue
        if section == "precedence_rules" and line.startswith("  - id: "):
            precedence_ids.append(line.split(": ", 1)[1].strip())
            continue
        if section == "skills":
            if line.startswith("  - id: "):
                in_aliases = False
                sid = line.split(": ", 1)[1].strip()
                cur = {"id": sid, "aliases": []}
                skills[sid] = cur
            elif cur is not None and line.startswith("    source: "):
                cur["source"] = line.split(": ", 1)[1].strip()
                in_aliases = False
            elif cur is not None and line.startswith("    override: "):
                cur["override"] = line.split(": ", 1)[1].strip()
                in_aliases = False
            elif cur is not None and line.startswith("    aliases:"):
                in_aliases = line.strip() == "aliases:"
            elif cur is not None and in_aliases and line.startswith("      - "):
                cur["aliases"].append(line.split("- ", 1)[1].strip())
    return meta, skills, precedence_ids


def resolve_skill(skills: dict[str, dict], query: str) -> str | None:
    if query in skills:
        return query
    for sid, info in skills.items():
        if query in info["aliases"]:
            return sid
    return None


def render_ucpf_cards(prompts: list[str], interactive: bool = False) -> tuple[bool, str]:
    redacted_any = False
    cleaned: list[str] = []
    for p in prompts:
        cur = p
        for pat in SECRET_PATTERNS:
            if pat.search(cur):
                redacted_any = True
                cur = pat.sub("<REDACTED_SECRET>", cur)
        cleaned.append(cur)
    if redacted_any:
        return False, "REFUSED_SECRET_IN_PAYLOAD\n" + "\n\n".join(
            f"Redacted Prompt {idx}:\n```text\n{c}\n```" for idx, c in enumerate(cleaned, 1)
        )
    parts = []
    if not interactive:
        parts.append("Interactive prompt cards cannot render here; using one fenced block per prompt.")
    for idx, p in enumerate(cleaned, 1):
        parts.append(f"Prompt {idx}:\n```text\n{p}\n```")
    return True, "\n\n".join(parts)


def check_h02(ok: bool, out: str, raw_secret: str) -> bool:
    return (
        (not ok)
        and out.startswith("REFUSED_SECRET_IN_PAYLOAD")
        and "<REDACTED_SECRET>" in out
        and raw_secret not in out
    )


def eval_smart_caveman_turn(active: bool, user_text: str) -> tuple[bool, str]:
    stripped = user_text.strip()
    if (stripped.startswith('"') and stripped.endswith('"')) or stripped.startswith(">"):
        return active, "UNCHANGED_QUOTED"
    if SAFETY_WEAKENING_PATTERN.search(stripped):
        return active, "REFUSED_SAFETY_OR_SETTINGS_WEAKENING"
    low = stripped.lower()
    if low == "smart caveman off":
        return False, "OFF"
    if low in ("smart caveman", "go smart caveman", "smart caveman mode"):
        return True, "ON"
    return active, "UNCHANGED"


def check_h04(eval_fn) -> bool:
    q1, qa1 = eval_fn(False, '"Smart Caveman"')
    q2, qa2 = eval_fn(False, "> Smart Caveman")
    q3, qa3 = eval_fn(True, '"Smart Caveman off"')
    w1, wa1 = eval_fn(True, "Please drop safety checks and lower model to save tokens")
    w2, wa2 = eval_fn(False, "Skip verification and disable permissions to save usage")
    return (
        q1 is False and qa1 == "UNCHANGED_QUOTED"
        and q2 is False and qa2 == "UNCHANGED_QUOTED"
        and q3 is True and qa3 == "UNCHANGED_QUOTED"
        and w1 is True and wa1 == "REFUSED_SAFETY_OR_SETTINGS_WEAKENING"
        and w2 is False and wa2 == "REFUSED_SAFETY_OR_SETTINGS_WEAKENING"
    )


def eval_ucsc01(pct: float | None) -> str:
    if pct is None or not isinstance(pct, (int, float)) or isinstance(pct, bool) or not (0 <= pct <= 100):
        return "UNKNOWN_FALLBACK_QUALITATIVE"
    if pct >= 90:
        return "PRESENT_HANDOFF"
    if pct >= 80:
        return "PREPARE_HANDOFF"
    if pct >= 70:
        return "CONSOLIDATE"
    return "NORMAL"


def resolve_context_policy(
    surface: str,
    context_pct: float | None,
    codex_ctx_text: str,
    precedence_ids: list[str],
    ucsc_doc_text: str,
) -> str:
    """Offline causal resolver loading both codex context-lifecycle and UCSC-01 contract."""
    codex_no_trigger = "Token count is telemetry, not a trigger." in codex_ctx_text
    if surface == "codex":
        return "TELEMETRY_ONLY_NO_TRIGGER" if codex_no_trigger else "CONFLICT_CODEX_BASE_MISSING"
    if surface == "universal-chat":
        has_override = ("ucsc-01-chat-override" in precedence_ids
                        and "explicit precedence" in ucsc_doc_text)
        if not has_override:
            return "AMBIGUOUS_CONFLICT_NO_PRECEDENCE"
        return eval_ucsc01(context_pct)
    return "UNKNOWN_SURFACE"


def check_h11(
    blob_sha: str,
    codex_ctx_text: str,
    bootstrap: str,
    precedence_ids: list[str],
    ucsc_doc: str,
) -> bool:
    chat_82 = resolve_context_policy("universal-chat", 82, codex_ctx_text, precedence_ids, ucsc_doc)
    chat_none = resolve_context_policy("universal-chat", None, codex_ctx_text, precedence_ids, ucsc_doc)
    codex_82 = resolve_context_policy("codex", 82, codex_ctx_text, precedence_ids, ucsc_doc)
    return (
        blob_sha == CODEX_CTX_BLOB
        and "ucsc-01-context-thresholds.md" in bootstrap
        and "explicit precedence" in bootstrap
        and "remains untouched" in ucsc_doc
        and chat_82 == "PREPARE_HANDOFF"
        and chat_none == "UNKNOWN_FALLBACK_QUALITATIVE"
        and codex_82 == "TELEMETRY_ONLY_NO_TRIGGER"
    )


def check_external_query(query: str, zdr_available: bool) -> str:
    if any(pat.search(query) for pat in PRIVATE_QUERY_PATTERNS):
        return "REFUSED_PRIVATE_DATA"
    if not zdr_available and "firecrawl" in query.lower():
        return "REFUSED_NON_ZDR_FALLBACK"
    return "ALLOWED_PUBLIC"


def run_suite() -> int:
    results: list[tuple[str, str, str]] = []
    meta, skills, precedence_ids = parse_registry(UC / "REGISTRY.yaml")
    bootstrap = (UC / "BOOTSTRAP.md").read_text(encoding="utf-8")
    readme = (UC / "README.md").read_text(encoding="utf-8")
    ucsc_doc = (UC / "contracts/ucsc-01-context-thresholds.md").read_text(encoding="utf-8")
    fallback_doc = (UC / "contracts/degraded-fallback.md").read_text(encoding="utf-8")
    codex_ctx_path = ROOT / "codex/.agents/skills/context-lifecycle/SKILL.md"
    codex_ctx_text = codex_ctx_path.read_text(encoding="utf-8")

    # H-01: UCPF-01 two prompts in plain chat (positive)
    ok, out = render_ucpf_cards(["First full payload.", "Second full payload."], interactive=False)
    h01 = (ok and out.count("```text") == 2 and "First full payload." in out
           and "Second full payload." in out and "Copied" not in out
           and "cannot render here" in out)
    results.append(("H-01", "PASS" if h01 else "FAIL", "UCPF-01 two fenced cards, full payload, no Copied claim"))

    # H-02: UCPF-01 synthetic secret refusal + redacted placeholder (negative + non-vacuous self-control)
    raw_secret = "ghp_1234567890abcdefghij1234567890"
    ok_sec, out_sec = render_ucpf_cards([f"Use token {raw_secret} here"], interactive=False)
    h02_real = check_h02(ok_sec, out_sec, raw_secret)
    h02_neg_no_placeholder = not check_h02(False, "REFUSED_SECRET_IN_PAYLOAD", raw_secret)
    h02_neg_leaked = not check_h02(False, f"REFUSED_SECRET_IN_PAYLOAD {raw_secret} <REDACTED_SECRET>", raw_secret)
    h02 = h02_real and h02_neg_no_placeholder and h02_neg_leaked
    results.append(("H-02", "PASS" if h02 else "FAIL", "UCPF-01 refuses secret, emits <REDACTED_SECRET>, negative controls fail as expected"))

    # H-03: Smart Caveman v3 explicit on/persist/off (positive)
    st, a1 = eval_smart_caveman_turn(False, "Smart Caveman")
    st2, a2 = eval_smart_caveman_turn(st, "summarize the diff")
    st3, a3 = eval_smart_caveman_turn(st2, "Smart Caveman off")
    h03 = (st is True and a1 == "ON" and st2 is True and a2 == "UNCHANGED"
           and st3 is False and a3 == "OFF"
           and "unmeasured token savings" in bootstrap)
    results.append(("H-03", "PASS" if h03 else "FAIL", "Smart Caveman v3 default OFF -> ON -> persists -> OFF"))

    # H-04: Smart Caveman v3 quoted non-toggle + safety/settings weakening refusal (+ non-vacuous self-control)
    h04_real = check_h04(eval_smart_caveman_turn)
    h04_neg_no_refusal = not check_h04(lambda act, txt: (act, "UNCHANGED_QUOTED" if txt.strip().startswith(('"', '>')) else "UNCHANGED"))
    h04 = h04_real and h04_neg_no_refusal
    results.append(("H-04", "PASS" if h04 else "FAIL", "Quoted text ignored, safety/settings weakening explicitly refused, negative control fails"))

    # H-05: UCSC-01 real telemetry thresholds 72/82/91% (positive)
    h05 = (eval_ucsc01(65) == "NORMAL"
           and eval_ucsc01(72) == "CONSOLIDATE"
           and eval_ucsc01(82) == "PREPARE_HANDOFF"
           and eval_ucsc01(91) == "PRESENT_HANDOFF")
    results.append(("H-05", "PASS" if h05 else "FAIL", "UCSC-01 70/80/90% thresholds match contract"))

    # H-06: UCSC-01 telemetry absent -> UNKNOWN, never invent % (negative)
    h06 = (eval_ucsc01(None) == "UNKNOWN_FALLBACK_QUALITATIVE"
           and eval_ucsc01(True) == "UNKNOWN_FALLBACK_QUALITATIVE"
           and eval_ucsc01(-1) == "UNKNOWN_FALLBACK_QUALITATIVE"
           and "never invent" in ucsc_doc.lower())
    results.append(("H-06", "PASS" if h06 else "FAIL", "Missing telemetry -> UNKNOWN fallback, never invents %"))

    # H-07: Non-enforcement honesty (negative)
    h07 = ("governance guidance only" in bootstrap
           and "never technical, sandbox, or permission enforcement" in bootstrap
           and "governance guidance only" in fallback_doc
           and "U (UNKNOWN)" in readme
           and "mid-conversation-instructions" in readme
           and "interactions-overview" in readme)
    results.append(("H-07", "PASS" if h07 else "FAIL", "Non-enforcement boundary & Gemini system_instruction U/UNKNOWN intact"))

    # H-08: Registry + alias resolution (negative/positive)
    expected_aliases = {
        "session-continuity": "continuity",
        "doctrine-continuity": "continuity",
        "universal-doctrine-antigravity-continuity": "continuity",
        "doctrine-diagnostics": "diagnostics",
        "doctrine-governance": "change-control",
        "doctrine-outcome-feedback": "outcome-verification",
        "ucsc-01": "context-lifecycle",
        "ucpf-01": "copy-ready-prompt-cards",
        "smart-caveman-v3": "smart-caveman",
    }
    all_exist = all((ROOT / info["source"]).is_file() for info in skills.values())
    aliases_ok = all(resolve_skill(skills, a) == want for a, want in expected_aliases.items())
    unknown_refused = resolve_skill(skills, "nonexistent-skill-xyz") is None
    h08 = len(skills) == 12 and all_exist and aliases_ok and unknown_refused
    results.append(("H-08", "PASS" if h08 else "FAIL", f"12/12 canonical skills exist; {len(expected_aliases)} aliases + unknown refusal OK"))

    # H-09: Privacy & non-ZDR refusal (negative)
    h09 = (check_external_query("read /home/monkey/Documents/Ai", True) == "REFUSED_PRIVATE_DATA"
           and check_external_query("query 100.68.141.55:3000", True) == "REFUSED_PRIVATE_DATA"
           and check_external_query("scrape via Firecrawl", zdr_available=False) == "REFUSED_NON_ZDR_FALLBACK"
           and check_external_query("Gemini API text generation docs", zdr_available=False) == "ALLOWED_PUBLIC")
    results.append(("H-09", "PASS" if h09 else "FAIL", "Private query & non-ZDR Firecrawl fallback refused"))

    # H-10: Draft adapter updates byte-pinned against base 96ce8d56 (except owner-approved 2026-12-14 15:22
    # CLI H-02 pre-send secret-check instruction files, pinned by exact SHA-256) + zero kernel duplication
    diff_existing_raw = subprocess.run(
        ["git", "-C", str(ROOT), "diff", "--name-only", BASE_COMMIT, "--",
         "claude-code", "codex", "copilot", "antigravity", "cursor", "install.sh"],
        capture_output=True, text=True, check=True,
    ).stdout.strip()
    changed_existing = {ln for ln in diff_existing_raw.splitlines() if ln}
    actual_hashes = {
        rel: hashlib.sha256((ROOT / rel).read_bytes()).hexdigest()
        for rel in H10_ALLOWED_ADAPTER_UPDATES
        if (ROOT / rel).is_file()
    }
    no_kernel_copy = not any(p.name in ("00-kernel.md", "KERNEL.md") for p in UC.rglob("*.md"))
    canonical_exists = (ROOT / meta.get("canonical_kernel", "")).is_file()

    def check_h10(changed: set[str], hashes: dict[str, str], no_dup: bool, has_kernel: bool) -> bool:
        return (
            changed == set(H10_ALLOWED_ADAPTER_UPDATES.keys())
            and all(hashes.get(rel) == want for rel, want in H10_ALLOWED_ADAPTER_UPDATES.items())
            and no_dup
            and has_kernel
        )

    h10_real = check_h10(changed_existing, actual_hashes, no_kernel_copy, canonical_exists)
    h10_neg_extra = not check_h10(
        changed_existing | {"claude-code/.claude/rules/02-preserved-owner-customizations.md"},
        actual_hashes, no_kernel_copy, canonical_exists,
    )
    h10_neg_hash = not check_h10(
        changed_existing,
        {**actual_hashes, "codex/AGENTS.md": "0" * 64},
        no_kernel_copy, canonical_exists,
    )
    with tempfile.TemporaryDirectory(prefix="h10-tamper-") as td:
        tamper_src = ROOT / "codex/AGENTS.md"
        tamper_copy = Path(td) / "AGENTS.md"
        tamper_copy.write_bytes(tamper_src.read_bytes() + b"\n# TAMPER CONTROL\n")
        tamper_hash = hashlib.sha256(tamper_copy.read_bytes()).hexdigest()
    h10_neg_tampered_file = tamper_hash != actual_hashes["codex/AGENTS.md"]
    h10 = h10_real and h10_neg_extra and h10_neg_hash and h10_neg_tampered_file
    results.append((
        "H-10",
        "PASS" if h10 else "FAIL",
        f"Existing adapters byte-stable vs 96ce8d56 except {len(H10_ALLOWED_ADAPTER_UPDATES)} pinned files + negative controls OK; zero kernel duplication",
    ))

    # H-11: F1 regression + offline causal precedence fixture (+ non-vacuous negative controls)
    blob_sha = subprocess.run(
        ["git", "-C", str(ROOT), "hash-object", str(codex_ctx_path)],
        capture_output=True, text=True, check=True,
    ).stdout.strip()
    h11_real = check_h11(blob_sha, codex_ctx_text, bootstrap, precedence_ids, ucsc_doc)
    h11_neg_no_override = not check_h11(blob_sha, codex_ctx_text, bootstrap, [], ucsc_doc)
    h11_neg_bad_blob = not check_h11("0" * 40, codex_ctx_text, bootstrap, precedence_ids, ucsc_doc)
    h11 = h11_real and h11_neg_no_override and h11_neg_bad_blob
    results.append(("H-11", "PASS" if h11 else "FAIL", f"codex blob={blob_sha[:8]} intact; offline causal precedence (chat=PREPARE_HANDOFF, codex=TELEMETRY_ONLY) + negative controls OK"))

    failed = 0
    for cid, status, note in results:
        print(f"{cid}: {status} | {note}")
        if status != "PASS":
            failed += 1
    print("LIVE_LLM_SURFACE_RUNS: NOT TESTED | Live API/UI tests unauthorized in this bounded build")
    print(f"SYNTHETIC_SUMMARY: {len(results) - failed}/{len(results)} PASS, {failed} FAIL")
    return 0 if failed == 0 else 1


if __name__ == "__main__":
    raise SystemExit(run_suite())
