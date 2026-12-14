# E3 experiment design — persistent vs fresh (correction-heavy)

**Status:** design approved for preparation — **do not launch** until a **clean C0 baseline** exists under the fixed harness.  
**Blocked on:** C0 path-isolation fix + authorized clean rerun (contaminated `c0-baseline-20261214T201129Z` is not a valid reference for deltas).

## Primary variable

Within a **single FEAT**, during **correction attempts** only:

| Arm | Session policy |
|-----|----------------|
| **E3-P** | Persist: one `create-chat` per FEAT; `--resume` on each validation failure with feedback. |
| **E3-F** | Fresh: new `create-chat` on every correction attempt (no resume). |

**Forbidden:** sharing context across unrelated FEATs.

## Why a dedicated cohort

C0 (even when clean) recorded **one invocation per FEAT** with no measured correction resumptions. E3 therefore **must not** rely on accidental failures. Use a **correction-heavy cohort**:

1. **Identical recoverable faults** for both arms (same seed bug / failing assertion).  
2. **Identical starting snapshots** (filesystem tarball + DB fixture).  
3. **Identical validation feedback** text on first failure.  
4. **Identical resource budgets** and model pin.  
5. Minimum **≥5** FEATs/attempts that enter the correction loop on both arms (else mark exploratory).

Suggested fixtures (lab-only): `E3-CORR-001` … `E3-CORR-00N` with documented first-attempt red tests.

## Counterbalancing

Where practical, run half the cohort E3-P→E3-F and half E3-F→E3-P (or alternate FEAT order) to reduce order effects. Separate trees: `C0-E3P`, `C0-E3F` cloned from the clean C0 skeleton + same fault pack.

## Metrics (incremental correction cost)

For each correction attempt: tokens (in/out/cache/reasoning), wall, sessions created vs resumed, validation outcome class, acceptance, escaped bugs after final pass. Compare **incremental** cost/quality of corrections (attempt 2..k), not only FEAT totals.

## Isolation requirements (mandatory)

Fail-closed: variant, project path, port, validation cwd, acceptance `base_url` must match. Negative regression must remain green (healthy historical C cannot pass a broken E3 arm).

## Maestro execution

Launch arms with detached runners; do not hold a Cursor turn open for the full cohort.

## Gate

Clean C0 baseline signed off → operator authorizes E3 → execute arms → report vs C0 reference.
