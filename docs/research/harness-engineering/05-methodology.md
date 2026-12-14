# Experimental infrastructure and methodology

## Laboratory

- Three isolated trees: `/var/www/test.ldeluipy.es/{A,B,C}`.
- Unix users `bench-a` / `bench-b` / `bench-c` and filesystem isolation.
- Cursor auth: per-user HOME under `/tmp/bench-*-cursor-home` with copied `auth.json` (credentials never published).
- Telemetry wrapper: `scripts/bin/cursor-agent` → collector `:19800`.
- Metrics: SQLite `metrics.db` (invocations, timings, feat_lifecycle, raw_events).
- Dashboard + emergency stop + budgets.
- Public UI via Apache aliases `/A` `/B` `/C` with API reverse rewrite to ports 9101–9103.

## TaskFlow application

Shared progressive full-stack app (FastAPI + React/Vite + SQLite) with twelve official FEATs (foundation → auth → CRUD → members → search → kanban → comments → CSV → analytics → perf). Chosen instead of trivial isolated tasks to stress session persistence, regression load, and deployment realism.

## Evaluation dimensions (intended)

Functional quality, architecture/maintainability, testing quality, security, design/UX, token efficiency, execution time, autonomy/reliability.

## Scoring

Original weighted formulas were frozen in lab rubrics (`SCORING_FORMULAS.md`). A **definitive single weighted score was not assigned** for publication because: (1) harness completion diverged from functional acceptance; (2) validation timeouts biased later FEATs; (3) Variant A telemetry required retrospective recovery; (4) post-experiment manual deployment ops confound "autonomous delivery" claims. Token/time comparisons are reported with provenance instead.
