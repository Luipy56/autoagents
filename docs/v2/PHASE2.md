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

## Done

- **V2-001** Mode switch skeleton: `lib/harness_mode.sh`, wired in `agent-loop.sh`, env/docs, `lib/tests/test_harness_mode.sh`.
