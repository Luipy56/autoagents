# AutoAgents V2 — migration and rollback (V2-012)

## Default

Production stays on **LEGACY**:

```bash
AGENT_HARNESS_MODE=legacy
# AGENT_V2_STANDARD_READY unset/0
# AGENT_V2_REVIEW_READY unset/0
```

## Enable STANDARD (lab / opted-in installs only)

```bash
AGENT_HARNESS_MODE=standard
AGENT_V2_STANDARD_READY=1
# optional project validation:
# AGENT_VALIDATION_CONFIG=/path/to/project.validation.json
```

## Enable REVIEW

```bash
AGENT_HARNESS_MODE=review
AGENT_V2_STANDARD_READY=1
AGENT_V2_REVIEW_READY=1
# optional: AGENT_V2_FORCE_REVIEW=1
```

## Rollback

1. Set `AGENT_HARNESS_MODE=legacy` (immediate).
2. Restart the agent loop process.
3. Do **not** delete `state/session_registry.json` as routine rollback — it is needed for idempotent recovery. Only clear entries for abandoned FEATs deliberately.

## Compatibility

- Optional agents 001/005/007/008 remain env-gated as before.
- LEGACY cycle still runs fragmented FEAT → handoff → tester → closer → committer.
- STANDARD removes routine AI handoff/closer/committer; uses deterministic validation gates.
- Telemetry JSONL: `telemetry/invocations.jsonl` (or `AGENT_TELEMETRY_DIR`).

## Not done by this migration

- No merge to `main` production default flip.
- No automatic full TaskFlow comparative benchmark launch.
