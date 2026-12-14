# AutoAgents Harness Engineering Research

**Status:** documentation milestone (AutoAgents V2 not implemented)  
**Primary comparative experiment:** `taskflow-serial-20261214T104301Z`  
**Legacy baseline commit:** `ffb0bdb815741e764802a3e477d27bbc83e0d276`  
**Lab:** https://test.ldeluipy.es/{A,B,C}

This directory preserves the AutoAgents harness investigation: motivation, literature, experimental designs, chronology (including failed runs), verified quantitative results, quality findings, hypotheses, limitations, and a **proposed** Adaptive Persistent Harness direction.

## Navigation

| Doc | Topic |
|-----|-------|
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

- [AutoAgents-Harness-Engineering-Research.pdf](reports/AutoAgents-Harness-Engineering-Research.pdf) (max 4 pages)

## Evidence

Quantitative claims for the serial experiment are sourced from collector exports and mtime-window stream recovery under `data/`. Large raw archives remain in protected host storage (`/var/lib/autoagents-benchmark/audits/`) with checksums referenced in the research archive manifest. Do not publish credentials or Cursor tokens.

## Non-goals of this milestone

- No AutoAgents V2 implementation.
- No production AutoAgents behavior change on `main` beyond this documentation branch.
