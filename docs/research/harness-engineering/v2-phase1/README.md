# AutoAgents V2 — Phase 1 (Architecture & Implementation Plan)

**Status:** planning milestone (no production deploy; no uncontrolled benchmarks)  
**Ticket:** [Redmine #8571](https://redmine.amvara.de/issues/8571)  
**Research baseline:** TaskFlow serial `taskflow-serial-20261214T104301Z` + docs under `docs/research/harness-engineering/`  
**Code inspected:** `Luipy56/autoagents` `main` @ `b6fdd50` (loop/prompts); research docs @ `532c5f1`  
**Principle:** Orchestrate execution, not intelligence.

## Recommended resume (from research)

Simplifying the agent harness reduced token consumption by **58.3%** and execution time by **54.3%**, without reducing the observed functional acceptance score. The results favor a minimalist, persistent-session architecture with mandatory deterministic testing and independent AI verification only when justified.

## Phase 1 deliverables (this folder)

| Doc | Content |
|-----|---------|
| [01-repository-audit.md](01-repository-audit.md) | Current orchestration surface, redundancy candidates |
| [02-v2-architecture.md](02-v2-architecture.md) | Adaptive Persistent Harness (STANDARD / REVIEW / LEGACY) |
| [03-feat-backlog.md](03-feat-backlog.md) | Ordered implementation FEATs |
| [04-prompt-redundancy-analysis.md](04-prompt-redundancy-analysis.md) | Prompt ablation plan (Phase 3 prep) |
| [05-experimental-validation-plan.md](05-experimental-validation-plan.md) | Controlled experiments (Phase 4 prep) |
| [06-compatibility-migration.md](06-compatibility-migration.md) | Legacy mode + migration |
| [07-risks-and-open-questions.md](07-risks-and-open-questions.md) | Risks and unresolved questions |
| [08-modification-proposals.md](08-modification-proposals.md) | Per-change: problem, evidence, solution, rollback |

## Explicit non-goals (this milestone)

- Do **not** deploy V2 to production.
- Do **not** start uncontrolled benchmark executions.
- Do **not** remove GitHub/Redmine integrations, Quality Monitor, Enhancement Reviewer, marketing workflows, FEAT management, multi-provider support, or unattended recovery *unless* a later FEAT proves them obsolete with evidence.
