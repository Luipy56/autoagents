# C0 FEAT-001..009 external failures — investigation

**Experiment (scores frozen):** `c0-baseline-20261214T234109Z`  
**Do not retroactively change harness pass/fail scores.**

## Facts

| Observation | Evidence |
|-------------|----------|
| Internal validation passed all 12 FEATs | `feat_lifecycle` `validation_pass` ×12 |
| External acceptance failed FEAT-001..009 | `external_fail` — `login failed status=404` |
| External passed FEAT-010..012 | `passed` + runner_ok |
| Final post-run lab acceptance 7/7 | `lab-acceptance.json` after finalize deploy |
| Final backend pytest 62/62 | `test-suites.json` |
| `auth.py` first appears at FEAT-003 commit | git `ff1b251` |
| Harness never restarted uvicorn before acceptance | no deploy/restart in `harness_c0` / `harness_common` (pre-fix) |

## Causes (ordered)

1. **Premature acceptance requirements (primary for FEAT-001..002, contributing through 009)**  
   Official FEAT-001 only requires health/shell. The lab gate always ran the **full** frozen API suite (auth, projects/isolation, CSV). That is out of scope for early FEATs.

2. **Stale deployment (primary for FEAT-003..009)**  
   Auth code landed at FEAT-003, but live uvicorn kept serving the pre-auth process → `POST /api/auth/login` **404** through FEAT-009. Evaluated workspace ≠ deployed revision.

3. **Genuine product incompleteness (secondary)**  
   Even with a fresh deploy, mid-FEAT trees may fail stage-appropriate gates; that is real implementation debt, distinct from 404-from-stale-binary.

## Corrections (forward-looking; C0 scores unchanged)

- Stage-aware acceptance (`scripts/stage_acceptance.py` + `run_lab_acceptance --feat-id`).
- Autonomous deploy-revision restart before acceptance (`scripts/deploy_revision.py`), with `autonomous_deployment` vs `ops_intervention`.
- Browser verification must assert `/C0/` URLs and flag identical screenshot digests.

## Token note (audit)

Collector measured tokens on 11/12 invocations; FEAT-012 timeout (`exit 124`) left usage missing — report as null, never zero.
