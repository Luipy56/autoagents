# AutoAgents V2 — Phase 2 (implementation)

Hub: https://redmine.amvara.de/issues/8571  
Branch: `feat/autoagents-v2`  
Principle: **Orchestrate execution, not intelligence.**

## Constraints

- LEGACY remains the default (`AGENT_HARNESS_MODE=legacy`).
- Do not merge to production / do not flip production installs to STANDARD.
- Do not run full TaskFlow comparative benches without explicit authorization.
- One FEAT at a time; reviewable commits.

## Order (authorized)

V2-001 → V2-008 → V2-003 → V2-004 → V2-002 → V2-009 → V2-005 → V2-006 → V2-007 → V2-010 → V2-011 → V2-012 → V2-013

## Status

| FEAT | Title | Status |
|------|-------|--------|
| V2-001 | Mode switch skeleton | Done |
| V2-008 | First-class telemetry | Done |
| V2-003 | Deterministic validation runner | Done |
| V2-004 | Evidence-based completion gate | Done |
| V2-002 | Persistent session registry | Done |
| V2-009 | Restart-safe recovery | Done (registry persistence + replace events) |
| V2-005 | STANDARD execution path | Done |
| V2-006 | Deterministic admin operations | Done |
| V2-007 | Conditional REVIEW mode | Done |
| V2-010 | STANDARD prompt simplification | Done |
| V2-011 | Lab adapters | Done |
| V2-012 | Migration docs | Done |
| V2-013 | Deterministic commit helper | Done |

## Tests

```bash
python3 lib/tests/test_v2_unit.py -v
bash lib/tests/test_harness_mode.sh
```

## Remaining limitations

- Live Cursor `create-chat` / `--resume` depends on CLI auth and host; unavailable chats get explicit `local-unavailable-*` ids (no silent fake resume).
- Default `validation/project.validation.json` is a syntax smoke — projects must supply real commands.
- Token counters are recorded when supplied; stream parsing of Cursor usage into telemetry is not fully automated in this milestone (null ≠ zero).
- No production default flip; no full comparative benchmark run in Phase 2.
