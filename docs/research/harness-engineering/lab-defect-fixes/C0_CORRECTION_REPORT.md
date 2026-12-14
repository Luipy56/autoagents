# C0 correction report (post-audit)

**Date:** 2026-12-15  
**Preserved experiment:** `c0-baseline-20261214T201129Z` (artifacts retained; not deleted)  
**Production AutoAgents / feat/autoagents-v2:** untouched / paused  

## Root cause (finding 1)

`scripts/harness_c0.py` set `VARIANT = "C0"` but left:

- `project_path()` → `LAB_ROOT / "C" / "project"`
- `registry_path()` → `LAB_ROOT / "C" / "runtime" / ...`

So the agent, deterministic pytest, and per-FEAT lab acceptance all ran against **historical C** (port **9103**, 91-test suite). Official FEAT *release* paths wrote into `C0/`, which created a split-brain experiment.

### Fixes applied

- Corrected `harness_c0` paths to `C0/`.
- Added `scripts/variant_isolation.py` with fail-closed checks (variant ↔ project ↔ port ↔ validation cwd).
- Wired isolation into `run_validation`, `external_acceptance`, and `run_lab_acceptance`.
- Disposable regression: `benchmark/evals/smoke/test_variant_isolation.py` (6/6 PASS), including **negative** test: requesting C0 while pointing at C → `isolation_violation` (healthy C cannot pass a broken/mismatched C0 gate).

## Timing (finding 2)

Reconciled in `TIMING_RECONCILIATION.json`:

| Metric | ms |
|--------|-----|
| Calendar span (first→last invocation) | 9,349,248 (~2h 36m) |
| Sum `feat_elapsed` | 7,330,994 |
| Sum `agent_wall_sum` events | 5,377,058 |
| Sum `invocations.wall_ms` | 13,732,880 |
| Sum validation | 1,910,809 |

**Finding:** `invocations.wall_ms` sum **exceeds** calendar span (ratio ≈ 1.47) and diverges sharply from harness `agent_wall_sum` on some FEATs. Until clocks/attribution are further instrumented, **do not publish efficiency comparisons** using unlabeled wall totals. Prefer explicitly labeled: calendar span, feat_elapsed, validation duration; treat collector invocation walls as suspect for ranking.

Also: harness budget snapshots showed `input_tokens: 0` when collector measured tokens (None coerced in budget) — collector remains authoritative.

## Sessions / FEAT IDs (finding 3)

- Report zero unique sessions came from empty `sessions` table (many FEATs **resumed** IDs from the **C** session registry path; `session_created` often skipped).
- Invocations contain **12 distinct** `session_id` values — reporting patched to use that source.
- FEAT IDs used `OFFICIAL::OFFICIAL-FEAT-00N`; harness_c0 now emits `OFFICIAL::FEAT-00N`.

## Browser (finding 4)

- Playwright Chromium installed in lab (authorized).
- C0 static deploy needed `assets` symlink + `VITE_BASE_PATH=/C0/` rebuild (serving mount only; no app logic change).
- Authenticated desktop+mobile workflow: **PASS** (screenshots under `reports/C0/screenshots/`).
- Human admin login via API: **PASS** (creds restricted under `lab-admin/`).

## Maestro lifecycle (finding 5)

Long Cursor turns must **not** wait on full FEAT sets. Launch `official_runner` detached, verify PID/log, end the turn; status-check later. Documented for subsequent runs.

## E3 (finding 6)

Design updated for a **dedicated correction-heavy cohort** (identical faults, snapshots, budgets; persistent vs fresh arms; counterbalanced order). **Not launched.**

## Integrity assessment

| Question | Answer |
|----------|--------|
| Can existing C0 run be retained as a **final experimental baseline** for harness efficiency / per-FEAT gates? | **No.** Per-FEAT validation/acceptance targeted **C**, not C0. |
| Can final C0 tree / post-hoc acceptance on 9104 be used as a product smoke? | Only as **non-baseline** product evidence; agent workspace during the run was C. |
| Is a clean C0 baseline **rerun** necessary? | **Yes**, after these harness fixes — **not auto-started**. |

## Gate for next science

1. Operator authorizes clean C0 rerun (detached launcher).  
2. Preflight asserts isolation regressions green.  
3. Then E3 correction cohort may be scheduled.

## Clean C0 baseline rerun (authorized)

**Preflight:** passed (`PREFLIGHT_CLEAN_RERUN.json`).  
**Experiment ID:** `c0-baseline-20261214T234109Z`  
**Launcher:** detached `scripts/c0_detached_launch.sh` (Maestro session not waiting).  

### Preflight highlights

1. Contaminated C0 + mutated C preserved under `/var/lib/autoagents-benchmark/evidence/…`; live C restored from serial `end_of_experiment` archive (HEAD `1d41d93`).
2. C0 reset from frozen TaskFlow skeleton (fresh sessions/DB).
3. Timeout root cause: harness killed only the direct child; orphans posted long collector walls (overlaps). Fixed with process-group kill + timed_out telemetry.
4. Token budgets: missing usage stays `null`; enforcement uses measured counters only.
5. Disposable official FEAT-001 verified isolation, sessions, timing alignment, validation, telemetry.
6. Isolation regressions: 8/8 (6 isolation + 2 timeout/budget).

E3 and remaining E-series remain **unlaunched**. `feat/autoagents-v2` remains **paused**. Production AutoAgents **untouched**.
