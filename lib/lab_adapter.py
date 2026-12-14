#!/usr/bin/env python3
"""AutoAgents V2-011 lab adapter stubs for A/B/C-style comparisons including V2 modes."""
from __future__ import annotations

import argparse
import json


MODE_MAP = {
    "A": {"harness_mode": "legacy", "label": "Legacy fragmented sessions"},
    "B": {"harness_mode": "review", "label": "Persistent coder + independent review (REVIEW)"},
    "C": {"harness_mode": "standard", "label": "Minimal persistent session (STANDARD)"},
    "LEGACY": {"harness_mode": "legacy", "label": "Legacy"},
    "STANDARD": {"harness_mode": "standard", "label": "STANDARD"},
    "REVIEW": {"harness_mode": "review", "label": "REVIEW"},
}


def resolve(variant: str) -> dict:
    key = variant.strip().upper()
    if key not in MODE_MAP:
        raise SystemExit(f"unknown lab variant: {variant}")
    out = dict(MODE_MAP[key])
    out["variant"] = key
    out["env"] = {
        "AGENT_HARNESS_MODE": out["harness_mode"],
        # Lab may set ready flags explicitly when exercising V2 paths.
        "AGENT_V2_STANDARD_READY": "1" if out["harness_mode"] in ("standard", "review") else "0",
        "AGENT_V2_REVIEW_READY": "1" if out["harness_mode"] == "review" else "0",
    }
    return out


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--variant", required=True, help="A|B|C|LEGACY|STANDARD|REVIEW")
    args = ap.parse_args(argv)
    print(json.dumps(resolve(args.variant), indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
