# AutoAgents harness research — plain English

**Ticket:** [Redmine #8571](https://redmine.amvara.de/issues/8571)  
**Lab:** https://test.ldeluipy.es/A/ · /B/ · /C/  
**Status:** documentation done · AutoAgents V2 **not** deployed to production

---

## One-sentence takeaway

Simplifying the agent harness cut token use by **58.3%** and runtime by **54.3%**, **without lowering** the functional acceptance score (9/10). Prefer a minimalist harness: one persistent session, mandatory automatic tests, and independent AI review **only when justified**.

---

## Why we did this (origin & motivation)

AutoAgents is the “orchestra conductor” around Cursor. It splits work across several agents (code, test, close, commit…).

After the article *Unhobbling Agent Harnesses* (Anthropic / claude.dev, Dec 2026), we asked:

> Does that harness actually help — or does it mostly burn time/tokens and sometimes mark things “OK” too early?

To answer, on `test.ldeluipy.es` we built **the same** TaskFlow app **three times**, with the **same** Cursor Auto model and the **same** feature list (FEATs). We only changed **how AutoAgents organizes the agents**. Those three setups are **A, B, and C**.

---

## What A, B, and C are (harness only — not results)

Think of three ways to staff a team:

| | **A — Legacy (current style)** | **B — Sticky coder + AI tester** | **C — Minimal** |
|---|---|---|---|
| Idea | Many specialists; each one starts a **new** chat, does its job, leaves | One coder that **keeps** the same conversation; another AI only tests/reviews | **One** AI that codes, self-checks, and fixes |
| Cursor sessions | Many **fresh** sessions per FEAT | 1 long coder session + tester sessions | 1 long session only |
| AI tester | Yes, always | Yes, always | Not mandatory (same agent self-tests) |
| Close / commit | Also AI agents | More scripts / harness | More scripts + automatic checks |
| Lab entry | `harness_a` / classic `agent-loop` | `harness_b` | `harness_c` |

**Memory aid:**  
A = fragmented team · B = sticky coder + AI reviewer · C = one agent + automatic harness rules.

The product stack (FastAPI + React + SQLite) and the FEAT backlog were the same. We did **not** compare three different products — only three orchestration styles.

---

## Results (what matters)

Main experiment: `taskflow-serial-20261214T104301Z`.

| | A | B | C |
|---|---:|---:|---:|
| Tokens (input + output) | 2,768,162 | 2,015,793 | **1,153,440** |
| Total time | 94.2 min | 66.1 min | **43.0 min** |
| Unique sessions | 36 | 25 | **12** |
| Backend tests passed | 72 | 61 | 91 |
| External acceptance (frozen suite) | 9/10 | 9/10 | 9/10 |

**C vs A:** −58.3% tokens · −54.3% time · −66.7% sessions · **same** 9/10 acceptance.

![A/B/C efficiency chart](diagrams/executive-abc-bars.png)

### Important finding (C’s “fake failures”)

Near the end, the harness marked several C FEATs as failed.  
The real cause was a **fixed 60-second pytest timeout**: C’s suite (~91 tests) needs ~157 seconds. The harness treated “tests took too long” as “the agent failed.”

### Code quality (rough notes — not a magic score)

![Code quality chart](diagrams/executive-code-quality.png)

- **A:** sometimes stronger observed security/UX, but a huge `App.tsx` (~2039 lines).  
- **B:** more compact and modular; **no** frontend test suite in the audited package.  
- **C:** good modularity and the largest backend test suite, **without** an independent AI reviewer.

**Quality takeaway:** more AI orchestration did **not** clearly buy better code quality. C competed well while costing much less.

---

## What we recommend (AutoAgents V2)

1. Default: style **C** (persistent session + automatic test gates).  
2. Independent AI review: style **B**, **only** when risk justifies it (auth, repeated failures, etc.).  
3. Keep mode **A / Legacy** for compatibility and future benchmarks.

Principle: **orchestrate execution, not intelligence.**

V2 Phase 1 plan (no production deploy): [v2-phase1/](v2-phase1/).

---

## Caveats (no hype)

- TaskFlow evidence only — not a universal law.  
- Same 9/10 ≠ “all three apps are equally secure.”  
- Fewer tokens ≠ proven cash savings (no billing export).  
- Independent AI review is **not** useless — it just should not be **always on**.

---

## More detail

- Short page: [00-CLEAR-SUMMARY.md](00-CLEAR-SUMMARY.md)  
- Longer English findings (legacy file): [00-executive-findings.md](00-executive-findings.md)  
- Chapters 01–15: deep dive  
- AMVARA PDF: [reports/AutoAgents-Harness-Engineering-Research.pdf](reports/AutoAgents-Harness-Engineering-Research.pdf)
