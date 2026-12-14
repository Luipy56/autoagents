# AutoAgents harness research — plain English

**Ticket:** [Redmine #8571](https://redmine.amvara.de/issues/8571)  
**Lab:** https://test.ldeluipy.es/A/ · /B/ · /C/  
**Status:** documentation done · AutoAgents V2 **not** deployed to production

---

## One-sentence takeaway

Simplifying the agent harness cut token use by **58.3%** and runtime by **54.3%**, **without lowering** the functional acceptance score (9/10). Prefer a minimalist harness: one persistent session, mandatory automatic tests, and independent AI review **only when justified**.

---

## Main idea (read this first)

Two goals, side by side:

1. **Take the paper’s recommendations seriously** (*Unhobbling Agent Harnesses*, Dec 2026): less useless orchestration; let the model work; keep deterministic checks where they matter.  
2. **Measure how session design changes cost and quality** on the same TaskFlow job — especially *how many Cursor sessions* the harness opens.

| Session strategy we tested | Variant | In plain words |
|---|---|---|
| **Many sessions per FEAT** | **A** | New chat for coder, handoff, tester, closer, committer… |
| **~One primary session per FEAT** (+ optional extra tester) | **B** | Sticky coder chat for that FEAT; separate AI tester chats |
| **One session per FEAT** (no mandatory AI tester) | **C** | Single chat does code + self-check + fix for that FEAT |

**Not tested:** one single session for the *entire project* (all FEATs in one endless chat). Our “minimal” case is **one session per FEAT**, not one session for everything.

Same app, same FEATs, same Cursor Auto — only the harness / session policy changed.

---

## Why we did this (origin & motivation)

AutoAgents is the “orchestra conductor” around Cursor. It splits work across several agents (code, test, close, commit…).

The paper argues that heavy harness rituals can waste money once models are strong. We asked, on Cursor Auto (not a fixed frontier Claude):

> If we follow that idea and also change session count (many vs one per FEAT), what happens to tokens, time, and acceptance?

Lab: `test.ldeluipy.es`. Variants: **A, B, C**.

---

## What A, B, and C are (harness only — not results)

| | **A — Legacy** | **B — Sticky coder + AI tester** | **C — Minimal** |
|---|---|---|---|
| **Sessions (the core axis)** | **Many** fresh sessions **per FEAT** | **1** sticky coder **per FEAT** + tester sessions | **1** session **per FEAT** |
| Idea | Fragmented specialists | Sticky implementer + independent AI review | One agent + automatic harness gates |
| AI tester | Yes, always | Yes, always | Not mandatory (self-test) |
| Close / commit | AI agents | More scripts / harness | Scripts + automatic checks |
| Lab entry | `harness_a` / classic `agent-loop` | `harness_b` | `harness_c` |

**Memory aid:** A = many chats/FEAT · B = one coder chat/FEAT + reviewer · C = one chat/FEAT.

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

## Next research (V2 coding paused)

AutoAgents V2 implementation on `feat/autoagents-v2` is **paused and preserved**.  
Next work is **lab-first** on `test.ldeluipy.es`: fix evaluator defects, then controlled experiments with **C as reference** (A/B historical controls).

→ **[16-experimental-roadmap.md](16-experimental-roadmap.md)** (read before launching any new benchmark)

## More detail

- Short page: [00-CLEAR-SUMMARY.md](00-CLEAR-SUMMARY.md)  
- Longer English findings (legacy file): [00-executive-findings.md](00-executive-findings.md)  
- Chapters 01–15: deep dive  
- V2 Phase 1 plan (kept for later): [v2-phase1/](v2-phase1/)  
- AMVARA PDF: [reports/AutoAgents-Harness-Engineering-Research.pdf](reports/AutoAgents-Harness-Engineering-Research.pdf)

## Next research

Phase 1 lab defect fixes (D1–D5) are done on `test.ldeluipy.es` (see [lab-defect-fixes/](lab-defect-fixes/)).
**Next:** fresh defect-corrected **C reference baseline**, then E-series one-variable experiments.
Do not compare new runs directly to historical serial scores. V2 remains paused.
