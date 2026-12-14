# Modification proposals (template filled for top changes)

Each proposal follows: existing → problem → evidence → solution → benefit → regression → validation → rollback.

---

## M1 — Persistent primary session per FEAT (STANDARD)

- **Existing:** Fresh Cursor sessions per role (`agent-loop.sh` FEAT path).  
- **Problem:** Context reconstruction and excess sessions.  
- **Evidence:** TaskFlow C vs A: −66.7% sessions, −58.3% IO tokens, −54.3% time, same 9/10 acceptance.  
- **Solution:** Session registry; resume on corrections (V2-002/005).  
- **Benefit:** Lower tokens/time; better continuity.  
- **Regression:** Context pollution; harder parallel FEATs.  
- **Validation:** E1 LEGACY vs STANDARD.  
- **Rollback:** Mode=LEGACY / disable registry.

## M2 — Deterministic validation budgets + timeout class

- **Existing:** Project-dependent; lab used fixed 60s pytest.  
- **Problem:** Timeouts misread as agent failure (C FEAT-008..012).  
- **Evidence:** C’s 91 tests ~157s; research FAILURE_ANALYSIS.  
- **Solution:** V2-003 configurable commands; `validation_timeout` ≠ `test_fail`.  
- **Benefit:** Honest gates; fewer false FEAT fails.  
- **Regression:** Over-long hangs if budget too high.  
- **Validation:** E4.  
- **Rollback:** Prior timeout env defaults.

## M3 — Conditional independent AI verification

- **Existing:** Mandatory AI tester on Legacy path.  
- **Problem:** Always-on review cost without acceptance gain in TaskFlow.  
- **Evidence:** B vs C: +74.8% IO, +53.6% time, same 9/10.  
- **Solution:** REVIEW mode + triggers (V2-007).  
- **Benefit:** Spend review where risk justifies.  
- **Regression:** Missed defects on untriggered paths.  
- **Validation:** E2/E3 + security smokes.  
- **Rollback:** Force REVIEW-always or LEGACY.

## M4 — Remove routine AI handoff/closer/committer on STANDARD

- **Existing:** 012/030/040 invoked as AI steps.  
- **Problem:** Orchestration of intelligence for admin/lifecycle.  
- **Evidence:** B/C dropped routine closer/committer AI; acceptance held.  
- **Solution:** Scripts + policies (V2-006/013).  
- **Benefit:** Fewer invocations.  
- **Regression:** Weaker commit messages / missed close nuances.  
- **Validation:** E1 + qualitative commit audit.  
- **Rollback:** Re-enable AI steps via mode or flags.

## M5 — First-class telemetry

- **Existing:** Partial; A collector gap in serial run.  
- **Problem:** Cannot steward V2 without trustworthy cost/latency data.  
- **Evidence:** Stream recovery required for A tokens.  
- **Solution:** V2-008 structured logs.  
- **Benefit:** Science + ops.  
- **Regression:** Log volume / PII risk — redact secrets.  
- **Validation:** Lab collector completeness checks.  
- **Rollback:** Disable verbose telemetry env.
