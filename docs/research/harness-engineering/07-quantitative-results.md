# Final quantitative results

**Primary experiment:** `taskflow-serial-20261214T104301Z`  
**Sources:** `SERIAL_STATE.json` (wall clocks); collector DB (B/C invocations); mtime-window stream recovery (A tokens; also reconciles B/C).

## Verified aggregate table

| Metric | A | B | C | Provenance |
|--------|--:|--:|--:|-----------|
| End-to-end time | 1h 34m 11s | 1h 06m 03s | 43m 00s | Measured (`SERIAL_STATE` start/end) |
| Cursor invocations (window streams) | 36 | 28 | 12 | Recovered/measured streams |
| Unique sessions (collector, where present) | 36 (≈1/file) | 25 | 12 | A: stream files; B/C: DB |
| Input tokens | 2,423,600 | 1,822,088 | 1,019,792 | A recovered; B/C DB=streams |
| Output tokens | 344,562 | 193,705 | 133,648 | same |
| Input + output | 2,768,162 | 2,015,793 | 1,153,440 | Derived (sum of the two counters only) |
| Cache read tokens | 19,441,664 | 11,284,096 | 8,190,720 | same family; **not** added into IO total |
| Reasoning tokens | 54,675 | 42,909 | 3,499 | same |
| Harness-reported FEAT pass | 4/12 | 9/12 | 7/12 | Measured harness rc |

### Observed reductions (derived)

Relative to A (Legacy):

- B: IO tokens −27.2%; time −29.9%
- C: IO tokens −58.3%; time −54.3%; unique sessions −66.7% (12 vs 36)

Relative to B:

- C: IO tokens −42.8%; time −34.9%
- Equivalently, B vs C: IO tokens +74.8%; time +53.6% (same acceptance 9/10)

See also [00-executive-findings.md](00-executive-findings.md).

## Important qualifications

- **Monetary cost unavailable.** Do not treat token cuts as confirmed spend savings.
- **Do not sum cache + IO into one "total tokens" bill** without a billing model; cache counters may overlap or be priced differently.
- Variant A had **0** collector `invocations` rows for this experiment; numbers above are stream recoveries inside the A time window (see `data/recovered_from_streams_by_window.json`).
- Agent wall-clock inside streams can differ from end-to-end harness elapsed time (queue, pytest, restarts).

Raw exports: `data/`.
