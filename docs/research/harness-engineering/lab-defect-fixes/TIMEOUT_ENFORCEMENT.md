# Timeout enforcement investigation (preflight for clean C0)

**Contaminated experiment:** `c0-baseline-20261214T201129Z`  
**Harness invoke limit:** `timeout_sec=480` in `harness_common.invoke_cursor`

## Findings

| Check | Result |
|-------|--------|
| Collector rows with `wall_ms > 480000` | **9 / 12** |
| Collector `timed_out` flag | **0** |
| Collector `exit_code == 124` | **0** |
| Overlapping invocation intervals | **10 pairs** |
| `invocations.wall_ms` sum vs calendar span | ratio ≈ **1.47** (sum exceeds calendar) |

### Root cause

`subprocess.run(..., timeout=480)` killed only the **direct child**. The telemetry wrapper re-execs via `sudo -u bench-*`, so the real `cursor-agent` often survived as an orphan, finished later with `exit_code=0`, and posted a long `invocation_end.wall_ms`. Meanwhile the harness treated the call as timed out (~480s in `FeatBudget.agent_wall_ms`) and started the next FEAT — hence overlapping executions and collector walls ≫ harness walls.

Telemetry attribution: collector walls for those orphans are **real process lifetimes**, not harness-enforced budgets. They must not be used unlabeled as “agent efficiency.”

### Fix applied (preflight)

- `invoke_cursor` now uses `Popen(..., start_new_session=True)`.
- On timeout: `SIGTERM` then `SIGKILL` to the **process group**, then wait.
- Harness posts authoritative `invocation_end` with `timed_out=true`, `exit_code=124`.
- Token budgets: missing usage stays `null` in snapshots; enforcement uses measured counters only.

### Publish rules (unchanged)

Prefer labeled: calendar span, feat_elapsed, validation duration. Treat collector invocation walls as process lifetime; after this fix they should track harness timeout ceilings when timed out.
