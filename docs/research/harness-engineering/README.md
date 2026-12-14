# AutoAgents Harness Engineering Research

**Status:** documentation milestone (AutoAgents V2 not implemented)  
**Primary comparative experiment:** `taskflow-serial-20261214T104301Z`  
**Legacy baseline commit:** `ffb0bdb815741e764802a3e477d27bbc83e0d276`  
**Lab:** https://test.ldeluipy.es/{A,B,C}  
**Ticket:** [Redmine #8571](https://redmine.amvara.de/issues/8571)

This directory preserves the AutoAgents harness investigation. Start with the executive findings; methodology and chronology follow.

---

## Executive findings (read first)

**Main finding:** Reducing harness complexity reduced recorded input and output token consumption by **58.3%**, end-to-end execution time by **54.3%**, and unique sessions by **66.7%**, while maintaining the same observed external acceptance score (**9/10** for A, B, and C).

| Metric | Legacy (A) | Persistent + Tester (B) | Minimal (C) |
|---|---:|---:|---:|
| Input + output tokens | 2,768,162 | 2,015,793 | 1,153,440 |
| Execution time | 94.2 min | 66.1 min | 43.0 min |
| Unique sessions | 36 | 25 | 12 |
| Backend tests passed | 72 | 61 | 91 |
| External acceptance | 9/10 | 9/10 | 9/10 |

![A/B/C bar chart: IO tokens and end-to-end time](diagrams/executive-abc-bars.png)

*Figure: recorded input+output tokens and end-to-end time (Minimal in red).*

**Unexpected discovery:** C’s late harness FEAT failures were driven by a fixed **60s** pytest timeout; the full 91-test suite later passed in ~157s. The harness treated an infrastructure limit as agent failure.

**Recommendation:** Variant **C** is the efficiency foundation for **AutoAgents V2 — Adaptive Persistent Harness** (persistent session + deterministic gates + *conditional* independent review). Variant B’s extra verification is valuable when risk justifies the ~74.8% higher IO tokens and ~53.6% higher time vs C. Do not equate token cuts with cash savings; do not claim functional or security equivalence across A/B/C.

**Closing principle:** *Orchestrate execution, not intelligence.* Less orchestration. More autonomy. Evidence-based verification.

Full narrative: [00-executive-findings.md](00-executive-findings.md)

---

## Navigation

| Doc | Topic |
|-----|-------|
| [00-executive-findings.md](00-executive-findings.md) | **Executive findings (start here)** |
| [01-research-background.md](01-research-background.md) | Motivation and research questions |
| [02-literature-review.md](02-literature-review.md) | Verified bibliography |
| [03-legacy-architecture.md](03-legacy-architecture.md) | Production AutoAgents baseline |
| [04-experimental-architectures.md](04-experimental-architectures.md) | Variants A / B / C |
| [05-methodology.md](05-methodology.md) | Lab, TaskFlow, scoring |
| [06-experiment-chronology.md](06-experiment-chronology.md) | Phases and experiment IDs |
| [07-quantitative-results.md](07-quantitative-results.md) | Tokens, time, sessions |
| [08-functional-evaluation.md](08-functional-evaluation.md) | Acceptance vs harness completion |
| [09-code-quality.md](09-code-quality.md) | Architecture / size notes |
| [10-testing-and-security.md](10-testing-and-security.md) | Tests, timeouts, auth |
| [11-design-and-ux.md](11-design-and-ux.md) | Screenshots / UX |
| [12-experimental-failures.md](12-experimental-failures.md) | Invalid runs and infra defects |
| [13-hypotheses-and-findings.md](13-hypotheses-and-findings.md) | Hypothesis table |
| [14-autoagents-v2-proposal.md](14-autoagents-v2-proposal.md) | Recommended next architecture |
| [15-limitations-and-future-work.md](15-limitations-and-future-work.md) | Limits and next steps |
| [references.md](references.md) | Citation list |

## Reports

- [AutoAgents-Harness-Engineering-Research.pdf](reports/AutoAgents-Harness-Engineering-Research.pdf) — AMVARA Investigation Report (≤4 pages; opens with executive findings)

## Evidence

Quantitative claims for the serial experiment are sourced from collector exports and mtime-window stream recovery under `data/`. Large raw archives remain in protected host storage (`/var/lib/autoagents-benchmark/audits/`). Do not publish credentials or Cursor tokens.

## Non-goals of this milestone

- No AutoAgents V2 implementation.
- No production AutoAgents behavior change on `main` beyond this documentation branch.
