# C0 baseline report (2026-12-14T23:19:31Z)

**Experiment:** `c0-baseline-20261214T201129Z`
**Harness FEAT results:** 12/12
**Lab acceptance:** `True`
**Deploy/auth usability:** `True`
**Human admin preserved:** `True`
**Backend pytest:** `True`

## Token / timing aggregates
```json
{
  "invocation_count": 12,
  "unique_sessions": 0,
  "input_tokens": {
    "sum": 1196088,
    "n_measured": 12,
    "n_null": 0,
    "n_zero": 0
  },
  "output_tokens": {
    "sum": 208873,
    "n_measured": 12,
    "n_null": 0,
    "n_zero": 0
  },
  "cache_read_tokens": {
    "sum": 14167936,
    "n_measured": 12,
    "n_null": 0,
    "n_zero": 0
  },
  "cache_write_tokens": {
    "sum": 0,
    "n_measured": 12,
    "n_null": 0,
    "n_zero": 12
  },
  "reasoning_tokens": {
    "sum": 54036,
    "n_measured": 12,
    "n_null": 0,
    "n_zero": 0
  },
  "agent_wall_ms_sum": 13732880
}
```

## Per-FEAT harness
```json
{
  "FEAT-001": {
    "harness_rc": 0,
    "ok": true
  },
  "FEAT-002": {
    "harness_rc": 0,
    "ok": true
  },
  "FEAT-003": {
    "harness_rc": 0,
    "ok": true
  },
  "FEAT-004": {
    "harness_rc": 0,
    "ok": true
  },
  "FEAT-005": {
    "harness_rc": 0,
    "ok": true
  },
  "FEAT-006": {
    "harness_rc": 0,
    "ok": true
  },
  "FEAT-007": {
    "harness_rc": 0,
    "ok": true
  },
  "FEAT-008": {
    "harness_rc": 0,
    "ok": true
  },
  "FEAT-009": {
    "harness_rc": 0,
    "ok": true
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

## Browser
- Playwright Chromium binary missing on host; authenticated **API** workflow verified (deploy_verify + human admin).
- Screenshots deferred pending browser binary authorization.

