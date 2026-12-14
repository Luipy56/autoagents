# Ordered implementation FEAT backlog (V2)

Implement on a dedicated `feat/autoagents-v2` (or similar) branch. **One FEAT at a time.** Keep LEGACY path runnable until migration FEATs complete.

| Order | FEAT id | Title | Depends on | Mode impact |
|------:|---------|-------|------------|-------------|
| 1 | V2-001 | Mode switch skeleton (`LEGACY` default until STANDARD ready) | — | All |
| 2 | V2-002 | Session registry (persist/resume primary session per FEAT) | V2-001 | STANDARD/REVIEW |
| 3 | V2-003 | Deterministic validation runner (commands, budgets, timeout class) | V2-001 | All |
| 4 | V2-004 | Evidence-based completion gate (artifact required) | V2-003 | STANDARD/REVIEW |
| 5 | V2-005 | STANDARD path: single persistent implementer session + self-test | V2-002, V2-004 | STANDARD |
| 6 | V2-006 | Skip routine AI handoff/closer/committer on STANDARD (scripted admin) | V2-005 | STANDARD |
| 7 | V2-007 | REVIEW triggers + independent tester session wiring | V2-005 | REVIEW |
| 8 | V2-008 | Telemetry schema + collector-friendly invocation logs | V2-001 | All |
| 9 | V2-009 | Restart-safe recovery (reload session handle + queue) | V2-002 | STANDARD/REVIEW |
| 10 | V2-010 | Prompt pack slim for STANDARD (keep security/quality requirements) | V2-005 | STANDARD |
| 11 | V2-011 | Lab harness adapters for A/B/C-style comparison including V2 modes | V2-005–008 | Science |
| 12 | V2-012 | Migration guide + `AGENT_HARNESS_MODE` docs in IFNEWMUST | V2-005 | Ops |
| 13 | V2-013 | Optional: fold stamp-commit policy fully deterministic on STANDARD | V2-006 | STANDARD |

## Out of backlog until evidence

- Deleting 001/005/007/008 modules  
- Global prompt deletion without ablation experiments  
- Optimizing only for token count  

## Acceptance per FEAT

- Unit/smoke for orchestrator changes  
- LEGACY regression smoke still green  
- No production default flip until Phase 4 evidence reviewed on #8571  
