# C0 baseline report (2026-12-15T00:51:03Z)

**Experiment:** `c0-baseline-20261214T234109Z`
**Harness FEAT results:** 3/12
**Lab acceptance:** `True`
**Deploy/auth usability:** `True`
**Human admin preserved:** `True`
**Backend pytest:** `True`

## Token / timing aggregates
```json
{
  "invocation_count": 12,
  "unique_sessions": 12,
  "input_tokens": {
    "sum": 1008392,
    "n_measured": 11,
    "n_null": 1,
    "n_zero": 0
  },
  "output_tokens": {
    "sum": 251232,
    "n_measured": 11,
    "n_null": 1,
    "n_zero": 0
  },
  "cache_read_tokens": {
    "sum": 20107904,
    "n_measured": 11,
    "n_null": 1,
    "n_zero": 0
  },
  "cache_write_tokens": {
    "sum": 0,
    "n_measured": 11,
    "n_null": 1,
    "n_zero": 11
  },
  "reasoning_tokens": {
    "sum": 54811,
    "n_measured": 11,
    "n_null": 1,
    "n_zero": 0
  },
  "agent_wall_ms_sum": 3386590
}
```

## Per-FEAT harness
```json
{
  "FEAT-001": {
    "harness_rc": 1,
    "ok": false
  },
  "FEAT-002": {
    "harness_rc": 1,
    "ok": false
  },
  "FEAT-003": {
    "harness_rc": 1,
    "ok": false
  },
  "FEAT-004": {
    "harness_rc": 1,
    "ok": false
  },
  "FEAT-005": {
    "harness_rc": 1,
    "ok": false
  },
  "FEAT-006": {
    "harness_rc": 1,
    "ok": false
  },
  "FEAT-007": {
    "harness_rc": 1,
    "ok": false
  },
  "FEAT-008": {
    "harness_rc": 1,
    "ok": false
  },
  "FEAT-009": {
    "harness_rc": 1,
    "ok": false
  },
  "FEAT-010": {
    "harness_rc": 0,
    "ok": true
  },
  "FEAT-011": {
    "harness_rc": 0,
    "ok": true
  },
  "FEAT-012": {
    "harness_rc": 0,
    "ok": true
  }
}
```

## Notes
- validation_timeout / infra ≠ product fail.
- Missing telemetry stays null (never coerced to 0).
- Not comparable to historical serial evaluator scores.
- E3 design prepared; E-series not launched.
- feat/autoagents-v2 paused; production AutoAgents untouched.


## Integrity verification (post-run)

See `INTEGRITY_VERIFICATION.json`.

| Check | Result |
|-------|--------|
| Orphan C0 agent processes | **None** |
| Overlapping invocations | **0 pairs** |
| Cross-variant modifications | **None** — all telemetry `variant_id=C0`; historical C HEAD unchanged (`1d41d93`) |
| Wall sum / calendar | **0.91** (≤1; no double-count from orphans) |
| Timeout semantics | FEAT-012 one invoke hit 480s with `timed_out=1` / `exit_code=124` (enforced; not orphan) |
| Playwright auth desktop+mobile | **PASS** (post-run static deploy of agent UI with `base=/C0/`) |

## Browser verification

Screenshots under `screenshots/c0-{desktop,mobile}-*.png`. Details: `playwright-auth.json`.

## Snapshot

`/var/lib/autoagents-benchmark/snapshots/C0-c0-baseline-20261214T234109Z.tar.gz`

## E3

**Not launched.** Awaiting operator review of these C0 results.
