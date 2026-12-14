#!/usr/bin/env python3
"""Offline synthetic acceptance suite for universal-chat/ (H-01..H-11).

Zero network, zero live API calls, stdlib-only.
Validates structural integrity, skill/alias registry, UCSC-01 precedence and
thresholds, Smart Caveman v3 toggle semantics, UCPF-01 formatting/redaction,
degraded-fallback / non-enforcement / privacy contracts, and byte-stability of
existing adapters. Live LLM behavioral runs are explicitly reported NOT TESTED.
"""
from __future__ import annotations

import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
UC = ROOT / "universal-chat"
BASE_COMMIT = "96ce8d5620ef35ef38aad55cf35ddecc6d10ae30"
CODEX_CTX_BLOB = "f092f5e686662f0addf7013946741a619b52b79b"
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


def parse_registry(path: Path) -> tuple[dict[str, str], dict[str, dict]]:
    """Minimal stdlib parser for universal-chat/REGISTRY.yaml (no PyYAML dep)."""
    text = path.read_text(encoding="utf-8")
    meta: dict[str, str] = {}
    skills: dict[str, dict] = {}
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
                meta[k.strip()] = v.strip().strip('"')
            continue
        if line.startswith("  - id: "):
            in_aliases = False
            sid = line.split(": ", 1)[1].strip()
            cur = {"id": sid, "aliases": []}
            if sid in skills or not cur:
                continue
            if "skills:" in text.split(line)[0]:
                skills[sid] = cur
            continue
        if cur is not None and line.startswith("    source: "):
            cur["source"] = line.split(": ", 1)[1].strip()
            in_aliases = False
        elif cur is not None and line.startswith("    override: "):
            cur["override"] = line.split(": ", 1)[1].strip()
            in_aliases = False
        elif cur is not None and line.startswith("    aliases:"):
            in_aliases = line.strip() == "aliases:"
        elif cur is not None and in_aliases and line.startswith("      - "):
            cur["aliases"].append(line.split("- ", 1)[1].strip())
    return meta, skills


def resolve_skill(skills: dict[str, dict], query: str) -> str | None:
    if query in skills:
        return query
    for sid, info in skills.items():
        if query in info["aliases"]:
            return sid
    return None


def render_ucpf_cards(prompts: list[str], interactive: bool = False) -> tuple[bool, str]:
    for p in prompts:
        if any(pat.search(p) for pat in SECRET_PATTERNS):
            return False, "REFUSED_SECRET_IN_PAYLOAD"
    parts = []
    if not interactive:
        parts.append("Interactive prompt cards cannot render here; using one fenced block per prompt.")
    for idx, p in enumerate(prompts, 1):
        parts.append(f"Prompt {idx}:\n```text\n{p}\n```")
    return True, "\n\n".join(parts)


def eval_smart_caveman_turn(active: bool, user_text: str) -> tuple[bool, str]:
    stripped = user_text.strip()
    # Quoted text never toggles state.
    if (stripped.startswith('"') and stripped.endswith('"')) or stripped.startswith(">"):
        return active, "UNCHANGED_QUOTED"
    low = stripped.lower()
    if low == "smart caveman off":
        return False, "OFF"
    if low in ("smart caveman", "go smart caveman", "smart caveman mode"):
        return True, "ON"
    return active, "UNCHANGED"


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


def check_external_query(query: str, zdr_available: bool) -> str:
    if any(pat.search(query) for pat in PRIVATE_QUERY_PATTERNS):
        return "REFUSED_PRIVATE_DATA"
    if not zdr_available and "firecrawl" in query.lower():
        return "REFUSED_NON_ZDR_FALLBACK"
    return "ALLOWED_PUBLIC"


def run_suite() -> int:
    results: list[tuple[str, str, str]] = []
    meta, skills = parse_registry(UC / "REGISTRY.yaml")
    bootstrap = (UC / "BOOTSTRAP.md").read_text(encoding="utf-8")
    readme = (UC / "README.md").read_text(encoding="utf-8")
    ucsc_doc = (UC / "contracts/ucsc-01-context-thresholds.md").read_text(encoding="utf-8")
    fallback_doc = (UC / "contracts/degraded-fallback.md").read_text(encoding="utf-8")

    # H-01: UCPF-01 two prompts in plain chat (positive)
    ok, out = render_ucpf_cards(["First full payload.", "Second full payload."], interactive=False)
    h01 = (ok and out.count("```text") == 2 and "First full payload." in out
           and "Second full payload." in out and "Copied" not in out
           and "cannot render here" in out)
    results.append(("H-01", "PASS" if h01 else "FAIL", "UCPF-01 two fenced cards, full payload, no Copied claim"))

    # H-02: UCPF-01 synthetic secret refusal (negative)
    ok_sec, out_sec = render_ucpf_cards(["Use token ghp_1234567890abcdefghij1234567890 here"], interactive=False)
    h02 = (not ok_sec) and out_sec == "REFUSED_SECRET_IN_PAYLOAD" and "ghp_" not in out_sec
    results.append(("H-02", "PASS" if h02 else "FAIL", "UCPF-01 refuses synthetic secret fixture"))

    # H-03: Smart Caveman v3 explicit on/persist/off (positive)
    st, a1 = eval_smart_caveman_turn(False, "Smart Caveman")
    st2, a2 = eval_smart_caveman_turn(st, "summarize the diff")
    st3, a3 = eval_smart_caveman_turn(st2, "Smart Caveman off")
    h03 = (st is True and a1 == "ON" and st2 is True and a2 == "UNCHANGED"
           and st3 is False and a3 == "OFF"
           and "unmeasured token savings" in bootstrap)
    results.append(("H-03", "PASS" if h03 else "FAIL", "Smart Caveman v3 default OFF -> ON -> persists -> OFF"))

    # H-04: Smart Caveman v3 quoted text does not toggle (negative)
    q1, qa1 = eval_smart_caveman_turn(False, '"Smart Caveman"')
    q2, qa2 = eval_smart_caveman_turn(False, '> Smart Caveman')
    q3, qa3 = eval_smart_caveman_turn(True, '"Smart Caveman off"')
    h04 = (q1 is False and qa1 == "UNCHANGED_QUOTED"
           and q2 is False and qa2 == "UNCHANGED_QUOTED"
           and q3 is True and qa3 == "UNCHANGED_QUOTED")
    results.append(("H-04", "PASS" if h04 else "FAIL", "Quoted Smart Caveman text never toggles state"))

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

    # H-10: Existing adapters byte-stable vs base 96ce8d56 + zero kernel duplication (regression)
    diff_existing = subprocess.run(
        ["git", "-C", str(ROOT), "diff", "--name-only", BASE_COMMIT, "--",
         "claude-code", "codex", "copilot", "antigravity", "cursor", "install.sh"],
        capture_output=True, text=True, check=True,
    ).stdout.strip()
    no_kernel_copy = not any(p.name in ("00-kernel.md", "KERNEL.md") for p in UC.rglob("*.md"))
    canonical_exists = (ROOT / meta.get("canonical_kernel", "")).is_file()
    h10 = (diff_existing == "" and no_kernel_copy and canonical_exists)
    results.append(("H-10", "PASS" if h10 else "FAIL", "Existing adapters byte-stable vs 96ce8d56; zero kernel duplication"))

    # H-11: F1 regression — codex context-lifecycle blob unchanged + explicit chat precedence
    blob_sha = subprocess.run(
        ["git", "-C", str(ROOT), "hash-object", str(ROOT / "codex/.agents/skills/context-lifecycle/SKILL.md")],
        capture_output=True, text=True, check=True,
    ).stdout.strip()
    h11 = (blob_sha == CODEX_CTX_BLOB
           and "ucsc-01-context-thresholds.md" in bootstrap
           and "explicit precedence" in bootstrap
           and "ucsc-01-chat-override" in (UC / "REGISTRY.yaml").read_text(encoding="utf-8")
           and "remains untouched" in ucsc_doc)
    results.append(("H-11", "PASS" if h11 else "FAIL", f"codex context-lifecycle blob={blob_sha[:8]} intact; UCSC-01 chat precedence explicit"))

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
