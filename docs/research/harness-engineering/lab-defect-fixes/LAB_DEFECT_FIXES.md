# Lab defect fixes (D1–D5) — 2026-12-14

Worked exclusively on `test.ldeluipy.es`. Historical A/B/C trees and serial evidence preserved.

| ID | Fix |
|----|-----|
| D1 | `scripts/validation_runner.py` — scaled budgets; `validation_timeout` ≠ `test_fail`; harness A/B/C wired |
| D2 | `benchmark/evals/` functional suite (fields, isolation, CSV content); frozen `SUITE_HASHES.json` |
| D3 | `scripts/telemetry_probe.py` — A/B/C attribution; null≠0; measured tokens in smoke |
| D4 | `deploy_verify.py` + `ensure_bench_admin.py` — health, admin, authenticated workflow; ops_intervention flag |
| D5 | `outcome_taxonomy.py` + scoring formula update — four dimensions |

V2 branch remains paused. Production AutoAgents untouched. E-series not launched.
