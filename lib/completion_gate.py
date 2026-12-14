#!/usr/bin/env python3
"""AutoAgents V2-004 evidence-based completion gate.

An agent claim is never enough. Requires a validation evidence JSON whose
class is validation_passed (or an allowlisted exceptional class if configured).
"""
from __future__ import annotations

import argparse
import json
import sys
import time
from pathlib import Path


def evaluate_evidence(path: Path, *, accept_classes: set[str] | None = None) -> dict:
    accept = accept_classes or {"validation_passed"}
    if not path.is_file():
        return {
            "ok": False,
            "class": "agent_incomplete",
            "message": f"missing evidence file: {path}",
        }
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as e:
        return {"ok": False, "class": "agent_incomplete", "message": f"invalid JSON: {e}"}

    klass = data.get("class")
    if klass in accept and data.get("ok") is True:
        return {
            "ok": True,
            "class": "validation_passed",
            "evidence_class": klass,
            "evidence_path": str(path),
            "ts_utc": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        }
    if klass == "validation_timeout":
        return {
            "ok": False,
            "class": "validation_timeout",
            "message": "timeout is not success and not proof of bad software",
            "evidence_path": str(path),
        }
    return {
        "ok": False,
        "class": klass or "agent_incomplete",
        "message": "evidence does not show validation_passed",
        "evidence_path": str(path),
    }


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--evidence", type=Path, required=True)
    ap.add_argument("--gate-out", type=Path)
    args = ap.parse_args(argv)
    result = evaluate_evidence(args.evidence)
    if args.gate_out:
        args.gate_out.parent.mkdir(parents=True, exist_ok=True)
        args.gate_out.write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(result))
    return 0 if result["ok"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
