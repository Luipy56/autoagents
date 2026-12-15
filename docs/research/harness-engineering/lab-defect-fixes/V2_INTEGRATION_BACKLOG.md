# Engineering discoveries for AutoAgents V2 (from C0 lab)

**Status:** preserve only — do **not** merge into production or unpause `feat/autoagents-v2` until operator review.  
**Source experiment:** `c0-baseline-20261214T234109Z`

## Must-carry into V2

1. **Fail-closed variant isolation** — project path, port, validation cwd, and acceptance target must assert the same variant instance (negative regression required).
2. **Process-group timeout kill** — `Popen(start_new_session=True)` + `killpg` on invoke timeout; post authoritative `timed_out` telemetry. Never rely on killing only the direct child (sudo/wrapper orphans).
3. **Token budget null semantics** — missing usage is `null`, never coerced to `0`; enforce budgets only on measured counters.
4. **Publish labeled timing fields** — calendar span, feat_elapsed, validation duration, invocation wall (process lifetime). Do not rank efficiency on unlabeled wall sums.
5. **FEAT ID normalization** — avoid `OFFICIAL::OFFICIAL-FEAT-*` duplication; prefer `OFFICIAL::FEAT-NNN`.
6. **Session accounting** — prefer invocation `session_id` set when `sessions` table is sparse; create-chat + registry per FEAT.
7. **Detached long benches** — official runners must not keep Maestro/Cursor turns open.
8. **Skeleton bootstrap** — clean TaskFlow skeleton needs `git init` for deterministic commits.

## Contaminated baseline lesson

Prior `c0-baseline-20261214T201129Z` targeted historical **C** via harness path bug — invalid as efficiency/reference baseline; evidence preserved.

## E3

Correction-heavy cohort design exists; **not launched** until C0 results are reviewed.

## Added after C0 review / E3 preflight

9. **Stage-aware acceptance** — map FEAT stage to in-scope eval tests; do not run CSV/auth/projects gates before those FEATs exist.
10. **Deploy-revision coupling** — restart uvicorn from evaluated workspace before acceptance; record autonomous vs ops intervention.
11. **Browser attribution** — assert `/C0/` URL; detect identical screenshot digests; do not claim mount-path verification when SPA redirects to apex.
