#!/usr/bin/env python3
"""AutoAgents V2-005 STANDARD path helper (orchestrator side).

Selects one FEAT/NEW/WIP task, ensures session registry entry, runs validation
+ completion gate. Cursor invocation remains in agent-loop.sh (bash) so this
module stays deterministic and testable without live Cursor.
"""
from __future__ import annotations

import argparse
import json
import os
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT))

from completion_gate import evaluate_evidence  # noqa: E402
from session_registry import get_or_create, bump_attempt  # noqa: E402
from validation_runner import load_config, run_validation, write_evidence, default_config_path  # noqa: E402
from review_triggers import evaluate as eval_review  # noqa: E402


def pick_task(task_dir: Path) -> Path | None:
    for pattern in ("FEAT-*.md", "NEW-*.md", "WIP-*.md"):
        hits = sorted(task_dir.glob(pattern))
        if hits:
            return hits[0]
    return None


def feat_id_from_path(path: Path) -> str:
    return path.stem


def prepare_standard(task_dir: Path, repo_root: Path, script_dir: Path) -> dict:
    task = pick_task(task_dir)
    if not task:
        return {"ok": True, "action": "idle", "message": "no FEAT/NEW/WIP tasks"}

    fid = feat_id_from_path(task)
    session = get_or_create(fid)
    bump_attempt(fid)

    evidence_path = script_dir / "state" / "evidence" / f"{fid}.validation.json"
    gate_path = script_dir / "state" / "gates" / f"{fid}.gate.json"
    cfg_path = default_config_path()
    cfg = load_config(cfg_path)

    validation = None
    if cfg is None:
        validation = {
            "ok": False,
            "class": "config_missing",
            "message": f"missing {cfg_path}",
            "results": [],
            "duration_ms": 0,
        }
        write_evidence(validation, evidence_path)
    else:
        validation = run_validation(cfg, repo_root)
        write_evidence(validation, evidence_path)

    gate = evaluate_evidence(evidence_path)
    gate_path.parent.mkdir(parents=True, exist_ok=True)
    gate_path.write_text(json.dumps(gate, indent=2) + "\n", encoding="utf-8")

    failures = 0 if validation.get("ok") else 1
    review = eval_review(
        repo=repo_root,
        feat_text=task.read_text(encoding="utf-8", errors="replace"),
        validation_failures=failures,
        insufficient_evidence=not gate.get("ok"),
    )

    return {
        "ok": True,
        "action": "standard_prepare",
        "feat_id": fid,
        "task_path": str(task),
        "session": session,
        "validation": {"ok": validation.get("ok"), "class": validation.get("class")},
        "gate": gate,
        "review": review,
        "evidence_path": str(evidence_path),
        "resume_args": (
            ["--resume", session["session_id"]]
            if session.get("available") and not str(session.get("session_id", "")).startswith("local-unavailable-")
            else []
        ),
    }


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--task-dir", type=Path, required=True)
    ap.add_argument("--repo-root", type=Path, required=True)
    ap.add_argument("--script-dir", type=Path, required=True)
    args = ap.parse_args(argv)
    result = prepare_standard(args.task_dir, args.repo_root, args.script_dir)
    print(json.dumps(result, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
