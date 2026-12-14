# FINAL METRICS (audit)
Experiment: `taskflow-serial-20261214T104301Z`
## Collector DB (authoritative when present)
See `aggregate_tokens_timing.json` and `invocations.csv`.
- B/C have complete `invocations` rows with token fields.
- A has **0** `invocations` rows → do not treat tokens as 0.

## Stream recovery (mtime window from SERIAL_STATE)
### A
- Window: 2026-12-14T10:43:03Z → 2026-12-14T12:17:15Z
- Stream files in window: 36 (usage present: 36, missing: 0)
- input_tokens: 2423600 (from 36 files)
- output_tokens: 344562 (from 36 files)
- cache_read_tokens: 19441664 (from 36 files)
- cache_write_tokens: 0 (from 36 files)
- reasoning_tokens: 54675 (from 36 files)

### B
- Window: 2026-12-14T12:17:16Z → 2026-12-14T13:23:20Z
- Stream files in window: 28 (usage present: 28, missing: 0)
- input_tokens: 1822088 (from 28 files)
- output_tokens: 193705 (from 28 files)
- cache_read_tokens: 11284096 (from 28 files)
- cache_write_tokens: 0 (from 28 files)
- reasoning_tokens: 42909 (from 28 files)

### C
- Window: 2026-12-14T13:23:20Z → 2026-12-14T14:06:22Z
- Stream files in window: 12 (usage present: 12, missing: 0)
- input_tokens: 1019792 (from 12 files)
- output_tokens: 133648 (from 12 files)
- cache_read_tokens: 8190720 (from 12 files)
- cache_write_tokens: 0 (from 12 files)
- reasoning_tokens: 3499 (from 12 files)

