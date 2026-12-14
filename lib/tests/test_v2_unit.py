#!/usr/bin/env python3
"""Unit tests for AutoAgents V2 libraries (no live Cursor)."""
from __future__ import annotations

import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "lib"))

import telemetry  # noqa: E402
import validation_runner as vr  # noqa: E402
import completion_gate as cg  # noqa: E402
import session_registry as sr  # noqa: E402
import review_triggers as rt  # noqa: E402
import admin_ops  # noqa: E402
import lab_adapter  # noqa: E402


class TelemetryTests(unittest.TestCase):
    def test_missing_tokens_stay_null(self):
        rec = telemetry.build_record(
            feat_id="FEAT-1",
            harness_mode="legacy",
            step="feat",
            provider="cursor",
            requested_model="default",
            effective_model=None,
            session_id=None,
            invocation_id="inv-1",
            session_event="none",
            input_tokens=None,
            output_tokens=None,
            cache_read_tokens=None,
            cache_write_tokens=None,
            reasoning_tokens=None,
            duration_ms=12,
            validation_duration_ms=None,
            retry_attempt=None,
            exit_code=0,
            failure_class="ok",
            raw_usage=None,
        )
        self.assertIsNone(rec["input_tokens"])
        self.assertIsNone(rec["output_tokens"])
        self.assertEqual(rec["duration_ms"], 12)

    def test_dedupe_invocation(self):
        with tempfile.TemporaryDirectory() as td:
            path = Path(td) / "inv.jsonl"
            rec = telemetry.build_record(
                feat_id="F",
                harness_mode="legacy",
                step="x",
                provider="cursor",
                requested_model="default",
                effective_model=None,
                session_id=None,
                invocation_id="same",
                session_event="none",
                input_tokens=None,
                output_tokens=None,
                cache_read_tokens=None,
                cache_write_tokens=None,
                reasoning_tokens=None,
                duration_ms=1,
                validation_duration_ms=None,
                retry_attempt=None,
                exit_code=0,
                failure_class="ok",
                raw_usage=None,
            )
            telemetry.append_record(rec, path)
            telemetry.append_record(rec, path)
            lines = path.read_text().strip().splitlines()
            self.assertEqual(len(lines), 1)


class ValidationTests(unittest.TestCase):
    def test_timeout_class(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            r = vr.run_command("sleep 5", root, timeout_sec=0.2)
            self.assertEqual(r["class"], "validation_timeout")
            self.assertEqual(r["exit_code"], 124)

    def test_config_missing(self):
        with tempfile.TemporaryDirectory() as td:
            missing = Path(td) / "nope.json"
            self.assertIsNone(vr.load_config(missing))


class GateTests(unittest.TestCase):
    def test_requires_evidence(self):
        with tempfile.TemporaryDirectory() as td:
            p = Path(td) / "e.json"
            r = cg.evaluate_evidence(p)
            self.assertFalse(r["ok"])
            self.assertEqual(r["class"], "agent_incomplete")

    def test_pass(self):
        with tempfile.TemporaryDirectory() as td:
            p = Path(td) / "e.json"
            p.write_text(json.dumps({"ok": True, "class": "validation_passed"}))
            r = cg.evaluate_evidence(p)
            self.assertTrue(r["ok"])


class SessionTests(unittest.TestCase):
    def test_no_cross_feat_reuse(self):
        with tempfile.TemporaryDirectory() as td:
            path = Path(td) / "reg.json"
            # monkeypatch registry path via env
            import os

            os.environ["AGENT_SESSION_REGISTRY"] = str(path)
            a = sr.get_or_create("FEAT-A")
            b = sr.get_or_create("FEAT-B")
            self.assertNotEqual(a["session_id"], b["session_id"])
            a2 = sr.get_or_create("FEAT-A")
            self.assertEqual(a["session_id"], a2["session_id"])
            self.assertEqual(a2["session_event"], "continued")


class ReviewTests(unittest.TestCase):
    def test_auth_trigger(self):
        with tempfile.TemporaryDirectory() as td:
            r = rt.evaluate(repo=Path(td), feat_text="Change authentication middleware")
            self.assertTrue(r["review_required"])
            self.assertTrue(any(x.startswith("pattern:auth") for x in r["reasons"]))


class AdminTests(unittest.TestCase):
    def test_rename(self):
        with tempfile.TemporaryDirectory() as td:
            p = Path(td) / "FEAT-demo.md"
            p.write_text("x")
            out = admin_ops.rename_task(p, "WIP")
            self.assertEqual(out.name, "WIP-demo.md")
            self.assertTrue(out.is_file())


class LabTests(unittest.TestCase):
    def test_map(self):
        self.assertEqual(lab_adapter.resolve("C")["harness_mode"], "standard")
        self.assertEqual(lab_adapter.resolve("A")["harness_mode"], "legacy")


def quick_syntax() -> int:
    """Used by default validation config — import check only."""
    return 0


if __name__ == "__main__":
    if "--quick-syntax" in sys.argv:
        raise SystemExit(quick_syntax())
    unittest.main()
