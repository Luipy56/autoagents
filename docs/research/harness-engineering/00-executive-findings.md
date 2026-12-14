# Executive findings

Readers should understand what we discovered, why it matters, and which architecture we recommend before the detailed methodology.

## Recommended resume

**Simplifying the agent harness reduced token consumption by 58.3% and execution time by 54.3%, without reducing the observed functional acceptance score. The results favor a minimalist, persistent-session architecture with mandatory deterministic testing and independent AI verification only when justified.**

**Primary experiment:** `taskflow-serial-20261214T104301Z`  
**Numbers below** were checked against `data/FINAL_METRICS.md`, `data/recovered_from_streams_by_window.json`, `data/SERIAL_STATE.json`, and `08-functional-evaluation.md`.

## Harness stack differences (A / B / C)

All three variants used the **same** product target (TaskFlow FEAT set), the **same** Cursor Auto model route, and equivalent starting trees. What changed was only the **AutoAgents orchestration stack** around the agent — not the application stack (FastAPI / React / SQLite) and not the FEAT backlog.

| | **A — Legacy** | **B — Persistent + Tester** | **C — Minimal** |
|---|---|---|---|
| **Idea** | Stock AutoAgents loop | Keep a coder brain; keep a separate AI reviewer | One brain per FEAT; harness validates |
| **Lab driver** | `harness_a.py` → stock `agent-loop.sh` steps | `harness_b.py` | `harness_c.py` |
| **Cursor sessions per FEAT** | Many **fresh** sessions (role-fragmented) | **One persistent coder** session + **separate AI tester** sessions | **One persistent** session only |
| **Who implements** | Feature coder (+ handoff + WIP coder roles) | Persistent coder | Same single session |
| **Who tests (AI)** | Stock independent tester agent | Independent AI tester (mandatory in path) | **No** mandatory independent AI tester (self-test inside the session) |
| **Who closes / commits** | Closing reviewer + committer agents (fresh sessions) | Dropped as routine AI roles for the FEAT path | Dropped as routine AI roles |
| **Admin / queue / restarts** | Mostly model-driven stock roles | Prefer **deterministic** harness ops | Prefer **deterministic** harness ops + validation gates |
| **Optional side agents** | Stock optional reviewers remain in the legacy design (001/005/007/008) | Not part of the B FEAT critical path | Not part of the C FEAT critical path |

**One-line memory aid**

- **A** = many short-lived specialist agents (coder → handoff → tester → closer → committer).  
- **B** = one long-lived coder + a second AI that only reviews/tests.  
- **C** = one long-lived agent that codes, self-checks, and fixes; the harness runs deterministic gates.

Detail: [03-legacy-architecture.md](03-legacy-architecture.md), [04-experimental-architectures.md](04-experimental-architectures.md), [diagrams/abc-comparison.md](diagrams/abc-comparison.md).

## Main finding

**Reducing harness complexity reduced recorded input and output token consumption by 58.3%, end-to-end execution time by 54.3%, and unique sessions by 66.7%, while maintaining the same observed external acceptance score.**

All three architectures used Cursor Auto and developed the same TaskFlow application from equivalent starting conditions.

| Metric | Legacy | Persistent + Tester | Minimal |
|---|---:|---:|---:|
| Input + output tokens | 2,768,162 | 2,015,793 | 1,153,440 |
| Execution time | 94.2 min | 66.1 min | 43.0 min |
| Unique sessions | 36 | 25 | 12 |
| Backend tests passed | 72 | 61 | 91 |
| External acceptance tests | 9/10 | 9/10 | 9/10 |

![A/B/C bar chart: IO tokens and end-to-end time](diagrams/executive-abc-bars.png)

*Figure: recorded input+output tokens (millions) and end-to-end time (minutes). Minimal (C) highlighted.*

### Code quality comparison (not a quality score)

Quantitative counts and qualitative observations are shown separately. Do not invent composite scores; do not equate LOC or test quantity with software quality.

| Metric | A | B | C |
|---|---:|---:|---:|
| Application lines of code | 6,572 | 5,366 | 7,189 |
| Backend tests passed | 72 | 61 | 91 |
| Frontend test files | 6 | 0 | 1 |
| External acceptance tests | 9/10 | 9/10 | 9/10 |
| Frontend modularity | Low | High | High |
| Code conciseness | Medium | High | Medium |
| Observed authentication security | Best | Moderate | Moderate |
| Observed UX | Best | Moderate | Partially evaluated |

![Code quality comparison chart](diagrams/executive-code-quality.png)

- **A:** Stronger observed security and UX, but monolithic ~2,039-line `App.tsx` and higher orchestration overhead.
- **B:** Most compact code and good modularity; no frontend test suite in the audited package.
- **C:** Good modular architecture and largest backend test suite, with no independent AI reviewer.

**Quality conclusion:** Extra AI orchestration did not show a consistent code-quality gain. Minimal stayed competitive with −58.3% IO tokens and −54.3% time vs Legacy.

**Provenance notes**

- IO tokens: A recovered from stream usage in the SERIAL_STATE window; B/C from collector invocations (reconciled with streams).
- Execution time: SERIAL_STATE start/end (A 1h 34m 11s ≈ 94.2 min; B 1h 06m 03s ≈ 66.1 min; C 43m 00s).
- Unique sessions: A ≈ stream files in window (36); B/C from collector unique sessions (25 / 12). Window stream files for B were 28 (usage events); the executive table uses the collector unique-session count.
- Backend tests / acceptance: audit-time frozen suite (`08-functional-evaluation.md`).

## The unexpected discovery

The minimalist architecture initially appeared to lose reliability as project complexity increased.

The independent audit demonstrated that its final five recorded FEAT failures in the serial experiment were caused by a fixed 60-second validation timeout.

Its complete suite of 91 backend tests subsequently passed in approximately 157 seconds.

The harness was incorrectly interpreting validation infrastructure limitations as agent failures.

This discovery fundamentally changed our interpretation of the experiment.

## Independent verification

The persistent architecture with an independent tester produced more compact code and reported more completed FEATs.

However, compared with the minimalist architecture, it required approximately 74.8% more recorded input and output tokens and 53.6% more end-to-end execution time without demonstrating a higher external acceptance score.

Independent AI verification remains potentially valuable, particularly for sensitive or high-risk changes, but the available evidence does not justify making it mandatory for every FEAT.

## Which architecture is better?

Variant C is the observed efficiency winner and the recommended foundation for AutoAgents V2.

Variant B provides useful additional verification capabilities that should be available conditionally.

Variant A demonstrated some stronger security and user experience decisions, but its routine session fragmentation and orchestration overhead were not justified by a corresponding improvement in the available functional evaluation.

## Recommended architecture

**AutoAgents V2 — Adaptive Persistent Harness**

- One persistent primary session per FEAT.
- Mandatory deterministic quality gates.
- Conditional independent AI verification.
- Deterministic administrative operations.
- Configurable validation budgets.
- Evidence-based completion criteria.
- Complete observability.
- Legacy compatibility during migration.

Use the minimalist architecture by default and introduce additional orchestration when justified by risk, complexity, or insufficient validation evidence.

## Scientific qualification

These findings represent empirical evidence from the TaskFlow benchmark, not universal proof.

The external acceptance suite had limited coverage, monetary billing data was unavailable, Legacy telemetry was recovered retrospectively, and post-experiment deployment interventions complicate some quality comparisons.

Do not claim that all three implementations are functionally equivalent or equally secure.

Do not claim that independent verification is useless.

Do not equate token reductions with confirmed monetary savings.

Present the recommendation as the strongest architectural direction supported by the available evidence, pending further validation.

## Closing principle

**Orchestrate execution, not intelligence.**

AutoAgents should provide persistence, reliability, testing, recovery, security and observability while avoiding unnecessary interference with the model's problem-solving capabilities.

Less orchestration. More autonomy. Evidence-based verification.
