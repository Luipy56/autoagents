#!/usr/bin/env python3
"""AutoAgents V2-002 / V2-009 persistent session registry.

Maps feat_id -> session record. Never silently reuse across unrelated FEATs.
On resume failure, record exceptional replacement — do not pretend continuity.
"""
from __future__ import annotations

import argparse
import json
import os
import subprocess
import time
import uuid
from pathlib import Path
from typing import Any


def registry_path() -> Path:
    env = os.environ.get("AGENT_SESSION_REGISTRY")
    if env:
        return Path(env)
    return Path(__file__).resolve().parent.parent / "state" / "session_registry.json"


def load_registry(path: Path | None = None) -> dict[str, Any]:
    path = path or registry_path()
    if not path.is_file():
        return {"schema": "autoagents.session_registry.v1", "sessions": {}}
    return json.loads(path.read_text(encoding="utf-8"))


def save_registry(data: dict[str, Any], path: Path | None = None) -> None:
    path = path or registry_path()
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(".tmp")
    tmp.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
    tmp.replace(path)


def create_cursor_chat() -> str | None:
    """Return new chat id via `cursor-agent create-chat`, or None if unavailable."""
    try:
        proc = subprocess.run(
            ["cursor-agent", "create-chat"],
            capture_output=True,
            text=True,
            timeout=60,
        )
    except (OSError, subprocess.TimeoutExpired):
        return None
    if proc.returncode != 0:
        return None
    chat_id = (proc.stdout or "").strip().splitlines()
    if not chat_id:
        return None
    # last non-empty line
    for line in reversed(chat_id):
        line = line.strip()
        if line:
            return line
    return None


def get_or_create(
    feat_id: str,
    *,
    force_new: bool = False,
    reason: str | None = None,
) -> dict[str, Any]:
    data = load_registry()
    sessions = data.setdefault("sessions", {})
    existing = sessions.get(feat_id)
    if existing and not force_new:
        existing["last_access_utc"] = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())
        existing["session_event"] = "continued"
        save_registry(data)
        return existing

    chat_id = create_cursor_chat()
    event = "created"
    replaced_from = None
    if force_new and existing:
        event = "replaced"
        replaced_from = existing.get("session_id")
    if chat_id is None:
        # Bound recovery: mint a local placeholder id so callers can still track attempts.
        # Mark as unavailable so orchestrator does not pretend Cursor resume will work.
        chat_id = f"local-unavailable-{uuid.uuid4()}"
        available = False
    else:
        available = True

    rec = {
        "feat_id": feat_id,
        "session_id": chat_id,
        "provider": "cursor",
        "available": available,
        "session_event": event,
        "replaced_from": replaced_from,
        "replace_reason": reason,
        "created_utc": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        "last_access_utc": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        "attempts": (existing or {}).get("attempts", 0),
    }
    sessions[feat_id] = rec
    save_registry(data)
    return rec


def bump_attempt(feat_id: str) -> dict[str, Any]:
    data = load_registry()
    rec = data.setdefault("sessions", {}).get(feat_id)
    if not rec:
        raise SystemExit(f"no session for feat_id={feat_id}")
    rec["attempts"] = int(rec.get("attempts") or 0) + 1
    rec["last_access_utc"] = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())
    save_registry(data)
    return rec


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="cmd", required=True)

    g = sub.add_parser("get-or-create")
    g.add_argument("--feat-id", required=True)
    g.add_argument("--force-new", action="store_true")
    g.add_argument("--reason")

    b = sub.add_parser("bump-attempt")
    b.add_argument("--feat-id", required=True)

    s = sub.add_parser("show")
    s.add_argument("--feat-id")

    args = ap.parse_args(argv)
    if args.cmd == "get-or-create":
        print(json.dumps(get_or_create(args.feat_id, force_new=args.force_new, reason=args.reason), indent=2))
        return 0
    if args.cmd == "bump-attempt":
        print(json.dumps(bump_attempt(args.feat_id), indent=2))
        return 0
    if args.cmd == "show":
        data = load_registry()
        if args.feat_id:
            print(json.dumps(data.get("sessions", {}).get(args.feat_id), indent=2))
        else:
            print(json.dumps(data, indent=2))
        return 0
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
