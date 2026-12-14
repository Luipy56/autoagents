# Proposed V2 architecture — Adaptive Persistent Harness

## Goal

Maximize model autonomy for implementation while keeping **deterministic** reliability, quality gates, security constraints, and observability.

**Orchestrate execution, not intelligence.**

## Modes

| Mode | Default? | Session model | AI verification | Use |
|------|----------|---------------|-----------------|-----|
| **STANDARD** | Yes (target default) | One persistent primary session per FEAT; resume on fixes | None mandatory; self-test inside session | Most FEATs |
| **REVIEW** | Opt-in / triggered | Same persistent coder session | Independent AI reviewer/tester on **deterministic triggers** | High-risk, security, weak evidence, operator flag |
| **LEGACY** | Compatibility | Fragmented stock roles (current `agent-loop.sh` path) | Stock independent tester + closer + committer | Migration, A/B science, rollback |

## Control plane (deterministic)

Owns:

- Queue / state machine (FEAT → WIP → test/validate → done/archive)
- Invoking validation commands with **project-specific** budgets
- Classifying outcomes: pass / fail / timeout / infra error / agent incomplete
- Deciding STANDARD vs REVIEW (rules + evidence, not vibes)
- Telemetry emission
- Safe resume after process restart (persist session handle + FEAT id + attempt)

Does **not** own product design reasoning.

## Data plane (model)

Owns:

- Writing/editing product code inside the persistent session
- Interpreting FEAT prose
- Self-checking and fixing until gates pass (STANDARD) or until REVIEW is requested

## Quality gates (mandatory, evidence-based)

Examples (project-configurable):

- Lint / typecheck / unit / acceptance commands
- Forbidden “agent claimed done” without gate artifacts
- Timeout ≠ fail-product: surface as `validation_timeout` with suite duration hint

## Independent AI verification (conditional)

Triggers (initial proposal — tune via experiments):

- Paths touching auth, payments, migrations, secrets handling
- Gate failure after N persistent-session fix attempts
- Operator / env `AGENT_V2_FORCE_REVIEW=1`
- Diff size or risk labels from FEAT metadata (optional later)

## Observability (first-class)

Per invocation: FEAT id, mode, session id, step, model pin, input/output/cache/reasoning tokens if available, wall time, exit class, gate command, attempt index.

## Mapping from TaskFlow variants

- STANDARD ≈ experimental **C** + stronger gates/timeouts/observability  
- REVIEW ≈ experimental **B** mechanisms on demand  
- LEGACY ≈ experimental **A** / current production loop  

Research showed C matched acceptance at much lower cost; B’s extra AI review was not free (+74.8% IO, +53.6% time vs C) and did not raise acceptance.
