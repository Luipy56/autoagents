# AutoAgents V2 — Phase 2 consolidated implementation report

**Branch:** `feat/autoagents-v2` (`3426870`)  
**Hub:** https://redmine.amvara.de/issues/8571  
**Date:** 2026-12-14  
**Principle:** Orchestrate execution, not intelligence.

## Scope completed

All authorized Phase 2 FEATs were implemented on `feat/autoagents-v2` with LEGACY remaining the default.

| Order | FEAT | Commit (subject) |
|------:|------|------------------|
| 1 | V2-001 Mode switch | Add V2-001 harness mode switch skeleton |
| 2 | V2-008 Telemetry | Add V2-008 first-class telemetry JSONL logger |
| 3 | V2-003 Validation runner | Add V2-003 deterministic validation runner |
| 4 | V2-004 Completion gate | Add V2-004 evidence-based completion gate |
| 5–6 | V2-002 / V2-009 Sessions | Add V2-002 session registry and V2-009 restart-safe persistence |
| 7–9 | V2-005 / V2-006 / V2-007 | Add V2-005 STANDARD path helpers plus V2-006/V2-007 |
| 10 | V2-010 Prompt | Add V2-010 STANDARD prompt pack |
| 11 | V2-011 Lab adapter | Add V2-011 lab adapter mapping |
| 12 | V2-012 Migration docs | Add V2-012 migration docs |
| 13 | V2-013 Deterministic commit | Add V2-013 optional deterministic stamp-commit helper |
| — | Loop wiring | Wire V2 STANDARD/REVIEW cycles and telemetry into agent-loop |

## Test results

```text
python3 lib/tests/test_v2_unit.py -v
→ 10 tests OK (telemetry null tokens, dedupe, validation timeout class,
  completion gate, session isolation, review triggers, admin rename, lab map)

bash lib/tests/test_harness_mode.sh
→ all ok (legacy default; standard/review fallback unless READY flags)
```

No full TaskFlow comparative benchmark was launched (per authorization).

## Architecture summary

- **LEGACY (default):** existing fragmented FEAT pipeline unchanged unless opted in.
- **STANDARD:** one primary session per FEAT (`--resume`), STANDARD prompt, deterministic validation + completion gate; no routine AI handoff/closer/committer.
- **REVIEW:** STANDARD plus conditional independent `020-test` reviewer when triggers fire or mode=review.
- **Telemetry:** JSONL invocations; missing counters stay `null` (never forged as 0).
- **Validation classes:** `validation_passed`, `test_assertion_failed`, `validation_timeout`, `infrastructure_failure`, `budget_exhausted`, `config_missing`, …

## How to enable (lab only)

See `docs/v2/MIGRATION.md`. Production should keep:

```bash
AGENT_HARNESS_MODE=legacy
```

## Remaining limitations / experimental readiness

1. Cursor `create-chat` / `--resume` require a working CLI login; otherwise registry stores explicit `local-unavailable-*` ids (no silent fake resume).
2. Default validation config is a unit-smoke placeholder — real projects must supply their own `project.validation.json` commands.
3. Automatic extraction of Cursor usage tokens into telemetry is incomplete; fields remain null until a usage parser is added (null ≠ zero).
4. STANDARD path still invokes live Cursor for implementation; unit tests mock/avoid that path.
5. Prompt ablation experiments (Phase 3) are documented constraints only — not executed here.
6. TaskFlow evaluator defect fixes for future science remain a Phase 4 precondition.

**Experimental readiness:** architecture and harness machinery are ready for **controlled** lab experiments after project validation configs are filled and Cursor session resume is verified on the target host. **Not** ready to flip production defaults or launch an uncontrolled full benchmark.

## Explicit non-actions

- Not merged to `main` as production default.
- No production AutoAgents install mode change.
- No full comparative benchmark run.
