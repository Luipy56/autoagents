# Ordered implementation FEAT backlog (V2)

Implement on dedicated branch `feat/autoagents-v2`. **One FEAT at a time.** Keep LEGACY as default until experimental validation is complete.

**Phase 2 authorization** revised the execution order (observability early). FEAT ids are unchanged.

| Order | FEAT id | Title | Depends on | Mode impact | Status |
|------:|---------|-------|------------|-------------|--------|
| 1 | V2-001 | Mode switch skeleton (`LEGACY` default) | — | All | **Done** (`feat/autoagents-v2`) |
| 2 | V2-008 | First-class telemetry | V2-001 | All | Next |
| 3 | V2-003 | Deterministic validation runner | V2-001 | All | Pending |
| 4 | V2-004 | Evidence-based completion gate | V2-003 | STANDARD/REVIEW | Pending |
| 5 | V2-002 | Persistent session registry | V2-001 | STANDARD/REVIEW | Pending |
| 6 | V2-009 | Restart-safe recovery | V2-002 | STANDARD/REVIEW | Pending |
| 7 | V2-005 | STANDARD execution path | V2-002, V2-004 | STANDARD | Pending |
| 8 | V2-006 | Deterministic administrative operations | V2-005 | STANDARD | Pending |
| 9 | V2-007 | Conditional REVIEW mode | V2-005 | REVIEW | Pending |
| 10 | V2-010 | STANDARD prompt simplification | V2-005 | STANDARD | Pending |
| 11 | V2-011 | Experimental laboratory adapters | V2-005–008 | Science | Pending |
| 12 | V2-012 | Migration and compatibility documentation | V2-005 | Ops | Pending |
| 13 | V2-013 | Optional deterministic commit policy | V2-006 | STANDARD | Pending |

## Out of backlog until evidence

- Deleting 001/005/007/008 modules  
- Global prompt deletion without ablation experiments  
- Optimizing only for token count  

## Acceptance per FEAT

- Unit/smoke for orchestrator changes  
- Legacy compatibility tests still green  
- No production default flip until Phase 4 evidence reviewed on #8571  
- No merge to production branch; no full TaskFlow bench unless authorized  
