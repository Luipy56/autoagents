#!/usr/bin/env python3
"""AutoAgents V2-006 deterministic administrative operations (no LLM)."""
from __future__ import annotations

import argparse
import json
import re
import shutil
import time
from pathlib import Path


def tasks_dir(script_dir: Path) -> Path:
    return script_dir / "tasks"


def archive_dir(script_dir: Path) -> Path:
    # Prefer done/YYYY/MM/DD under tasks
    now = time.gmtime()
    return script_dir / "tasks" / "done" / f"{now.tm_year:04d}" / f"{now.tm_mon:02d}" / f"{now.tm_mday:02d}"


def rename_task(path: Path, new_prefix: str) -> Path:
    name = path.name
    # strip known prefixes
    body = re.sub(
        r"^(FEAT|NEW|WIP|UNTESTED|CLOSED|TESTING)-",
        "",
        name,
    )
    dest = path.with_name(f"{new_prefix}-{body}")
    path.rename(dest)
    return dest


def archive_closed(path: Path, script_dir: Path) -> Path:
    dest_dir = archive_dir(script_dir)
    dest_dir.mkdir(parents=True, exist_ok=True)
    dest = dest_dir / path.name
    shutil.move(str(path), str(dest))
    return dest


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--script-dir", type=Path, required=True)
    sub = ap.add_subparsers(dest="cmd", required=True)

    r = sub.add_parser("rename")
    r.add_argument("--file", type=Path, required=True)
    r.add_argument("--to-prefix", required=True)

    a = sub.add_parser("archive-closed")
    a.add_argument("--file", type=Path, required=True)

    args = ap.parse_args(argv)
    if args.cmd == "rename":
        out = rename_task(args.file, args.to_prefix)
        print(json.dumps({"ok": True, "path": str(out)}))
        return 0
    if args.cmd == "archive-closed":
        out = archive_closed(args.file, args.script_dir)
        print(json.dumps({"ok": True, "path": str(out)}))
        return 0
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
