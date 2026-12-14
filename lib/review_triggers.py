#!/usr/bin/env python3
"""AutoAgents V2-007 deterministic REVIEW triggers."""
from __future__ import annotations

import argparse
import json
import os
import re
import subprocess
from pathlib import Path


DEFAULT_PATTERNS = [
    (r"(?i)auth|oauth|jwt|password|session|permission|rbac", "auth"),
    (r"(?i)secret|credential|api[_-]?key|private[_-]?key", "security"),
    (r"(?i)migrat|alembic|schema\.sql|flyway", "migration"),
    (r"(?i)terraform|dockerfile|kubernetes|helm|nginx|apache", "infra"),
    (r"(?i)\bdrop\b|\bdelete from\b|rm -rf|destroy", "destructive"),
]


def diff_text(repo: Path) -> str:
    try:
        proc = subprocess.run(
            ["git", "diff", "--name-only", "HEAD"],
            cwd=str(repo),
            capture_output=True,
            text=True,
            timeout=30,
        )
        names = proc.stdout or ""
        proc2 = subprocess.run(
            ["git", "diff", "HEAD"],
            cwd=str(repo),
            capture_output=True,
            text=True,
            timeout=30,
        )
        return names + "\n" + (proc2.stdout or "")[:200000]
    except (OSError, subprocess.TimeoutExpired):
        return ""


def evaluate(
    *,
    repo: Path,
    feat_text: str = "",
    validation_failures: int = 0,
    force: bool = False,
    insufficient_evidence: bool = False,
) -> dict:
    reasons: list[str] = []
    if force or os.environ.get("AGENT_V2_FORCE_REVIEW") == "1":
        reasons.append("explicit_force")
    if insufficient_evidence:
        reasons.append("insufficient_validation_evidence")
    max_fail = int(os.environ.get("AGENT_V2_REVIEW_AFTER_FAILURES", "2"))
    if validation_failures >= max_fail:
        reasons.append(f"repeated_validation_failures:{validation_failures}")

    blob = feat_text + "\n" + diff_text(repo)
    for pat, label in DEFAULT_PATTERNS:
        if re.search(pat, blob):
            reasons.append(f"pattern:{label}")

    # FEAT metadata markers
    if re.search(r"(?i)requires?\s+review|security\s+review|AGENT_V2_FORCE_REVIEW", feat_text):
        reasons.append("feat_requires_review")

    # dedupe preserve order
    seen = set()
    uniq = []
    for r in reasons:
        if r not in seen:
            seen.add(r)
            uniq.append(r)

    return {
        "review_required": bool(uniq),
        "reasons": uniq,
        "schema": "autoagents.review_triggers.v1",
    }


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--repo-root", type=Path, default=Path.cwd())
    ap.add_argument("--feat-file", type=Path)
    ap.add_argument("--validation-failures", type=int, default=0)
    ap.add_argument("--force", action="store_true")
    ap.add_argument("--insufficient-evidence", action="store_true")
    args = ap.parse_args(argv)
    feat_text = ""
    if args.feat_file and args.feat_file.is_file():
        feat_text = args.feat_file.read_text(encoding="utf-8", errors="replace")
    result = evaluate(
        repo=args.repo_root,
        feat_text=feat_text,
        validation_failures=args.validation_failures,
        force=args.force,
        insufficient_evidence=args.insufficient_evidence,
    )
    print(json.dumps(result, indent=2))
    return 0 if not result["review_required"] else 10


if __name__ == "__main__":
    raise SystemExit(main())
