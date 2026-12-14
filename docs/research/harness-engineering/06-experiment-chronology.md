# Research chronology

## Phase 1 — Initial laboratory

Infrastructure, three harnesses, smoke tests, discovery of Cursor stream usage telemetry, missing billed-cost fields, session accounting discrepancies, structured tester verdict issues.

## Phase 1.1 — Experimental integrity

Session accounting corrections, scenario-separated telemetry, structured verification verdicts, recovery validation, budgets, isolation audit, early evidence of Legacy overhead.

## Phase 2 — TaskFlow preparation

Shared skeleton, frozen FEAT dataset, external acceptance suite, deployment wiring, Unix isolation, preflight.

## Phase 3 — Official execution attempts (non-exhaustive)

| Experiment ID | Role |
|---------------|------|
| `taskflow-official-20261214T020304Z` | Early official attempt / prep lineage |
| `taskflow-official-20261214T020520Z` | Aborted / infra issues (auth/HOME) |
| `taskflow-official-20261214T025135Z` | Parallel A\|B\|C official run (useful but contested: parallel confounders, A attribution) |
| `taskflow-serial-20261214T104301Z` | **Primary comparative analysis** (serial A→B→C) |

### Invalid or cautionary runs

- Auth failures when HOME/ACL prevented Cursor login for bench users (fixed by copying auth into bench homes).
- False emergency-stop from stale stderr watchers.
- Variant A collector invocation attribution gaps.
- Non-identical trees after agent commits required restore discipline.
- Parallel execution can confound shared host load and operator interpretation.

### Why serial was selected as primary

Sequential A then B then C removes simultaneous CPU/token contention on one host, clarifies timelines, and produced complete window-aligned stream evidence for all three variants (with A tokens recovered from streams). Failed earlier runs remain scientifically relevant and are retained in lab archives.
