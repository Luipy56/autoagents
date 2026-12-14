#!/usr/bin/env python3
"""AutoAgents V2-008 first-class telemetry (JSONL).

Rules:
- Never report missing counters as 0.
- Omit unknown numeric fields (or set null) rather than inventing zeros.
- Preserve raw usage blobs when provided.
- Deduplicate by invocation_id when appending.
"""
from __future__ import annotations

import argparse
import json
import os
import sys
import time
import uuid
from pathlib import Path
from typing import Any


def _default_log_path() -> Path:
    base = os.environ.get("AGENT_TELEMETRY_DIR")
    if base:
        return Path(base) / "invocations.jsonl"
    script = Path(__file__).resolve().parent.parent
    return script / "telemetry" / "invocations.jsonl"


def _omit_zero_placeholder(value: Any) -> Any:
    """Return value unchanged; callers must pass None for unknown — never invent 0."""
    return value


def build_record(
    *,
    feat_id: str | None,
    harness_mode: str | None,
    step: str | None,
    provider: str | None,
    requested_model: str | None,
    effective_model: str | None,
    session_id: str | None,
    invocation_id: str | None,
    session_event: str | None,
    input_tokens: int | None,
    output_tokens: int | None,
    cache_read_tokens: int | None,
    cache_write_tokens: int | None,
    reasoning_tokens: int | None,
    duration_ms: int | None,
    validation_duration_ms: int | None,
    retry_attempt: int | None,
    exit_code: int | None,
    failure_class: str | None,
    raw_usage: dict | None,
    extra: dict | None = None,
) -> dict:
    inv = invocation_id or str(uuid.uuid4())
    rec: dict[str, Any] = {
        "schema": "autoagents.telemetry.v1",
        "ts_utc": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        "feat_id": feat_id,
        "harness_mode": harness_mode,
        "step": step,
        "provider": provider,
        "requested_model": requested_model,
        "effective_model": effective_model,  # null unless genuinely known
        "session_id": session_id,
        "invocation_id": inv,
        "session_event": session_event,  # created|continued|replaced|none
        "input_tokens": _omit_zero_placeholder(input_tokens),
        "output_tokens": _omit_zero_placeholder(output_tokens),
        "cache_read_tokens": _omit_zero_placeholder(cache_read_tokens),
        "cache_write_tokens": _omit_zero_placeholder(cache_write_tokens),
        "reasoning_tokens": _omit_zero_placeholder(reasoning_tokens),
        "duration_ms": duration_ms,
        "validation_duration_ms": validation_duration_ms,
        "retry_attempt": retry_attempt,
        "exit_code": exit_code,
        "failure_class": failure_class,
        "raw_usage": raw_usage,
    }
    if extra:
        rec["extra"] = extra
    return rec


def append_record(rec: dict, path: Path | None = None) -> Path:
    path = path or _default_log_path()
    path.parent.mkdir(parents=True, exist_ok=True)
    inv = rec.get("invocation_id")
    if inv and path.exists():
        with path.open("r", encoding="utf-8") as fh:
            for line in fh:
                line = line.strip()
                if not line:
                    continue
                try:
                    prev = json.loads(line)
                except json.JSONDecodeError:
                    continue
                if prev.get("invocation_id") == inv:
                    # duplicate — keep first evidence, do not rewrite
                    return path
    with path.open("a", encoding="utf-8") as fh:
        fh.write(json.dumps(rec, ensure_ascii=False, separators=(",", ":")) + "\n")
    return path


def classify_exit(exit_code: int | None, timed_out: bool = False) -> str | None:
    if timed_out or exit_code == 124:
        return "agent_timeout"
    if exit_code is None:
        return None
    if exit_code == 0:
        return "ok"
    return "agent_nonzero_exit"


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(description="Append one telemetry JSONL record")
    p.add_argument("--feat-id")
    p.add_argument("--harness-mode")
    p.add_argument("--step")
    p.add_argument("--provider", default="cursor")
    p.add_argument("--requested-model")
    p.add_argument("--effective-model")
    p.add_argument("--session-id")
    p.add_argument("--invocation-id")
    p.add_argument("--session-event", default="none")
    p.add_argument("--input-tokens", type=int)
    p.add_argument("--output-tokens", type=int)
    p.add_argument("--cache-read-tokens", type=int)
    p.add_argument("--cache-write-tokens", type=int)
    p.add_argument("--reasoning-tokens", type=int)
    p.add_argument("--duration-ms", type=int)
    p.add_argument("--validation-duration-ms", type=int)
    p.add_argument("--retry-attempt", type=int)
    p.add_argument("--exit-code", type=int)
    p.add_argument("--failure-class")
    p.add_argument("--timed-out", action="store_true")
    p.add_argument("--raw-usage-json")
    p.add_argument("--log-path")
    args = p.parse_args(argv)

    raw = None
    if args.raw_usage_json:
        raw = json.loads(args.raw_usage_json)

    fail = args.failure_class
    if fail is None and args.exit_code is not None:
        fail = classify_exit(args.exit_code, timed_out=args.timed_out)

    # Explicit: if token args omitted, leave as None (never coerce to 0).
    rec = build_record(
        feat_id=args.feat_id,
        harness_mode=args.harness_mode,
        step=args.step,
        provider=args.provider,
        requested_model=args.requested_model,
        effective_model=args.effective_model,
        session_id=args.session_id,
        invocation_id=args.invocation_id,
        session_event=args.session_event,
        input_tokens=args.input_tokens,
        output_tokens=args.output_tokens,
        cache_read_tokens=args.cache_read_tokens,
        cache_write_tokens=args.cache_write_tokens,
        reasoning_tokens=args.reasoning_tokens,
        duration_ms=args.duration_ms,
        validation_duration_ms=args.validation_duration_ms,
        retry_attempt=args.retry_attempt,
        exit_code=args.exit_code,
        failure_class=fail,
        raw_usage=raw,
    )
    path = Path(args.log_path) if args.log_path else None
    out = append_record(rec, path)
    print(out)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
