#!/usr/bin/env python3
"""AutoAgents V2-003 deterministic validation runner.

Exit taxonomy (also written to result JSON):
  validation_passed | test_assertion_failed | validation_timeout |
  infrastructure_failure | agent_incomplete | budget_exhausted | telemetry_failure |
  config_missing | unknown

Timeout NEVER implies product correctness OR automatic software failure —
callers must treat validation_timeout as its own class.
"""
from __future__ import annotations

import argparse
import json
import os
import shlex
import subprocess
import sys
import time
from pathlib import Path
from typing import Any


CLASSES = (
    "validation_passed",
    "test_assertion_failed",
    "validation_timeout",
    "infrastructure_failure",
    "agent_incomplete",
    "budget_exhausted",
    "telemetry_failure",
    "config_missing",
    "unknown",
)


def default_config_path() -> Path:
    env = os.environ.get("AGENT_VALIDATION_CONFIG")
    if env:
        return Path(env)
    return Path(__file__).resolve().parent.parent / "validation" / "project.validation.json"


def load_config(path: Path) -> dict[str, Any] | None:
    if not path.is_file():
        return None
    return json.loads(path.read_text(encoding="utf-8"))


def run_command(cmd: str, cwd: Path, timeout_sec: float) -> dict[str, Any]:
    started = time.monotonic()
    try:
        proc = subprocess.run(
            cmd if os.name == "nt" else ["bash", "-lc", cmd],
            cwd=str(cwd),
            capture_output=True,
            text=True,
            timeout=timeout_sec,
        )
        dur = int((time.monotonic() - started) * 1000)
        rc = proc.returncode
        if rc == 0:
            klass = "validation_passed"
        else:
            # Heuristic: pytest-style assertion failures often exit 1
            klass = "test_assertion_failed" if rc in (1, 2) else "infrastructure_failure"
        return {
            "command": cmd,
            "exit_code": rc,
            "duration_ms": dur,
            "class": klass,
            "stdout_tail": (proc.stdout or "")[-4000:],
            "stderr_tail": (proc.stderr or "")[-4000:],
        }
    except subprocess.TimeoutExpired as e:
        dur = int((time.monotonic() - started) * 1000)
        return {
            "command": cmd,
            "exit_code": 124,
            "duration_ms": dur,
            "class": "validation_timeout",
            "stdout_tail": (e.stdout or "")[-4000:] if isinstance(e.stdout, str) else "",
            "stderr_tail": (e.stderr or "")[-4000:] if isinstance(e.stderr, str) else "",
            "note": "Timeout does not prove software incorrect; also does not prove validation passed.",
        }
    except OSError as e:
        dur = int((time.monotonic() - started) * 1000)
        return {
            "command": cmd,
            "exit_code": None,
            "duration_ms": dur,
            "class": "infrastructure_failure",
            "error": str(e),
        }


def run_validation(
    config: dict[str, Any],
    repo_root: Path,
    *,
    budget_sec: float | None = None,
) -> dict[str, Any]:
    commands = config.get("commands") or []
    default_timeout = float(config.get("default_timeout_sec", 120))
    global_budget = float(budget_sec if budget_sec is not None else config.get("budget_sec", 600))
    started = time.monotonic()
    results: list[dict[str, Any]] = []
    overall = "validation_passed"

    if not commands:
        return {
            "ok": False,
            "class": "config_missing",
            "message": "validation config has empty commands[]",
            "results": [],
            "duration_ms": 0,
        }

    for item in commands:
        if isinstance(item, str):
            cmd, t_sec = item, default_timeout
            mandatory = True
        else:
            cmd = item["command"]
            t_sec = float(item.get("timeout_sec", default_timeout))
            mandatory = bool(item.get("mandatory", True))

        elapsed = time.monotonic() - started
        remaining_budget = global_budget - elapsed
        if remaining_budget <= 0:
            overall = "budget_exhausted"
            results.append(
                {
                    "command": cmd,
                    "class": "budget_exhausted",
                    "skipped": True,
                }
            )
            break

        use_timeout = min(t_sec, remaining_budget)
        r = run_command(cmd, repo_root, use_timeout)
        results.append(r)
        if r["class"] != "validation_passed":
            if mandatory:
                overall = r["class"]
                break
            # optional failure — continue
    else:
        if results and all(x.get("class") == "validation_passed" for x in results):
            overall = "validation_passed"

    dur = int((time.monotonic() - started) * 1000)
    return {
        "ok": overall == "validation_passed",
        "class": overall,
        "duration_ms": dur,
        "results": results,
        "budget_sec": global_budget,
    }


def write_evidence(result: dict[str, Any], out_path: Path) -> None:
    out_path.parent.mkdir(parents=True, exist_ok=True)
    payload = {
        "schema": "autoagents.validation_evidence.v1",
        "ts_utc": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        **result,
    }
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--config", type=Path)
    ap.add_argument("--repo-root", type=Path, default=Path.cwd())
    ap.add_argument("--evidence-out", type=Path)
    ap.add_argument("--budget-sec", type=float)
    args = ap.parse_args(argv)

    cfg_path = args.config or default_config_path()
    cfg = load_config(cfg_path)
    if cfg is None:
        result = {
            "ok": False,
            "class": "config_missing",
            "message": f"missing validation config: {cfg_path}",
            "results": [],
            "duration_ms": 0,
        }
        if args.evidence_out:
            write_evidence(result, args.evidence_out)
        print(json.dumps(result))
        return 2

    result = run_validation(cfg, args.repo_root, budget_sec=args.budget_sec)
    if args.evidence_out:
        write_evidence(result, args.evidence_out)
    print(json.dumps({"ok": result["ok"], "class": result["class"], "duration_ms": result["duration_ms"]}))
    return 0 if result["ok"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
