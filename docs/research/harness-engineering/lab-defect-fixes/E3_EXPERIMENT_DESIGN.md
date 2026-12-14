# E3 experiment design — persistent vs fresh sessions (within-FEAT corrections)

**Status:** design only — **do not launch** until C0 baseline is complete and explicitly authorized.  
**Reference:** C0 (defect-corrected minimalist harness).  
**Lab:** `test.ldeluipy.es` only. Production AutoAgents and `feat/autoagents-v2` remain untouched/paused.

## Primary variable

Session policy **during corrections within the same FEAT**:

| Arm | Behavior |
|-----|----------|
| **E3-P (persistent)** | One `create-chat` per FEAT; on validation failure, `--resume` the same session with feedback (C0 default). |
| **E3-F (fresh)** | On each correction attempt within the FEAT, `create-chat` a **new** session (no cross-attempt resume). |

**Out of scope:** sharing one session across unrelated FEATs; cross-FEAT context carry.

## Why C0 first

Historical serial scores used a defective evaluator (60s timeout-as-fail, thin acceptance).  
E3 compares only against **C0** measured with the frozen post-D1 evaluator. Historical A/B/C numbers are controls, not baselines for deltas.

## Required task set (correction-heavy)

E3 is invalid if most FEATs pass on attempt 1. Include / construct a **correction cohort**:

1. **Natural corrections** from the official 12 FEAT set where C0 needed retries (identified from C0 per-FEAT logs).  
2. **Injected recoverable faults** (lab-only fixtures), e.g.:
   - `E3-CORR-001`: FEAT that leaves one deterministic test red on first attempt (documented seed bug).  
   - `E3-CORR-002`: FEAT requiring a second-pass API contract fix after validation feedback.  
3. Minimum target: **≥5 FEATs/attempts that enter the correction loop** under both arms (or mark result exploratory if unmet).

Hold constant: model (`default` / Cursor Auto), prompt pack, validation budgets, acceptance suite hash, FEAT texts (except documented fault seeds), resource limits.

## Measurements (same as C0)

Per FEAT and aggregate: input/output/cache/reasoning tokens; unique sessions; invocations; agent wall; e2e time; validation/deploy durations; functional acceptance; backend/frontend tests; code quality; security; authenticated browser workflows; recovery attempts; failure class (`test_fail` vs `validation_timeout` vs infra).

## Success criteria (directional)

- E3-P reduces tokens and/or time on **correction path** vs E3-F without lowering acceptance/security.  
- E3-F may reduce “lost requirement” / context pollution incidents — count explicitly.  
- Infra timeouts never counted as product fails.

## Deliverables (when authorized to run)

- Frozen E3 manifest + cohort list  
- Per-arm raw metrics + report  
- Diff vs C0 reference  
- Go/no-go for later E-series

## Gate

C0 baseline report signed off → operator authorizes E3 execution → run arms serially on isolated trees (e.g. `C0-E3P`, `C0-E3F`) cloned from the C0 skeleton + same FEAT dataset.
