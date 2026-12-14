# Functional evaluation

## Harness completion ≠ functional completion

Harness-reported FEAT passes: A 4/12, B 9/12, C 7/12. Yet audit-time frozen external acceptance reported **9/10** for A, B, and C. FEAT state machines alone are insufficient quality metrics: they encode harness timeouts, cycle budgets, and local pytest outcomes that may not match product acceptance.

## External acceptance

Frozen suite results (audit-time re-run against live backends) preserved as 9/10 each. The shared failing case involved CSV import / project context fixture limitations (evaluator defect), not a clean ranking of harnesses.

## Pytest timeout discovery

Lab `run_pytest` used a fixed **60s** subprocess timeout. Audit-time full suites:

| Variant | Backend tests | Approx duration |
|---------|--------------:|----------------:|
| A | 72 | ~43s |
| B | 61 | ~97s |
| C | 91 | ~157s |

Evidence links `TimeoutExpired` in official FEAT logs to failures especially for **C FEAT-008..012** and some A/B late FEATs. This challenges the earlier hypothesis that the minimalist harness "could not handle complexity"; the evaluation gate itself penalized larger/slower suites.

See `data/FAILURE_ANALYSIS.md`.
