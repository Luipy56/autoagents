# Experimental roadmap — post–TaskFlow research (lab first)

**Status:** Phase 1 complete; **clean C0 baseline** `c0-baseline-20261214T234109Z` launched detached after preflight (2026-12-14). E-series still gated.  
**Lab:** `https://test.ldeluipy.es` (isolated AutoAgents benchmark stack)  
**Hub:** [Redmine #8571](https://redmine.amvara.de/issues/8571)  
**Production AutoAgents:** do **not** modify; do **not** merge `feat/autoagents-v2`  
**V2 code:** paused and preserved on `feat/autoagents-v2` for later transfer after lab validation  

## Stance

1. **Research first → validate improvements → implement in the real repo afterwards.**  
2. **Variant C** is the initial experimental **reference** (minimalist / one session per FEAT).  
3. **Variants A and B** remain **historical controls** (do not delete; use for baselines / spot checks, not as the default mutation target).  
4. Do **not** assume C cannot be improved further.  
5. Prefer **one primary variable** per experiment.  
6. Measure: tokens, execution time, functional correctness, code quality, testing, security, reliability.  

---

## Main idea (unchanged)

We apply ideas from *Unhobbling Agent Harnesses* and we measure **session / orchestration design** on the same TaskFlow job. Next wave: improve the **lab harness around C**, fix evaluator defects, then run controlled ablations.

---

## Phase 0 — Freeze & pause (now)

| Action | Detail |
|--------|--------|
| Pause V2 implementation | Stop new FEATs on `feat/autoagents-v2`; keep branch + Phase 2 report |
| Preserve A/B/C lab trees | Historical serial run remains the control archive |
| No production changes | No merge, no `AGENT_HARNESS_MODE` flips on real installs |
| Deliverable | This roadmap + #8571 update |

**Gate to Phase 1:** roadmap accepted (this document).

---

## Phase 1 — Fix benchmark defects (before new science)

Correct defects discovered in `taskflow-serial-20261214T104301Z` **before** launching new comparative runs.

| ID | Defect | Fix objective | Success criteria |
|----|--------|---------------|------------------|
| **D1** | Fixed **60s pytest** timeout mislabeled agent failure (esp. C) | Configurable validation budgets; classify `validation_timeout` ≠ `test_fail` ≠ success | Late FEATs no longer fail solely because suite > 60s; timeout class visible in logs |
| **D2** | Thin / ambiguous **acceptance** suite (shared CSV fixture, 9/10 ceiling) | Expand frozen acceptance coverage; fix fixture; version + checksum suite | Acceptance suite published under lab `evals/`; known shared fail removed or isolated |
| **D3** | **Telemetry** gaps (A collector 0 rows; retrospective stream recovery) | All variants emit attribution (variant, FEAT, session, invocation); missing tokens = null not 0 | Fresh smoke: A/B/C each have invocation rows or explicit “unavailable” — never silent zero |
| **D4** | **Deployment verification** gaps / post-hoc manual ops credit | Deterministic deploy-check step in harness; record pre/post health | Eval report separates “agent output” vs “ops intervention” |
| **D5** | Harness FEAT pass ≠ functional pass | Keep dual scoring; never rank by harness rc alone | Dashboards show both metrics |

**Deliverable:** `lab-defect-fixes` note + patched lab scripts under `test.ldeluipy.es/scripts` (lab only).  
**Gate to Phase 2:** D1–D5 signed off on #8571 (or explicitly waived with reason).

---

## Phase 1.5 — C0 clean reference baseline

Defect-corrected **minimalist** reference (`C0`, port 9104) from frozen TaskFlow skeleton.

| Item | Value |
|------|-------|
| Contaminated prior run | `c0-baseline-20261214T201129Z` (invalid — harness targeted C); evidence preserved |
| Clean rerun | `c0-baseline-20261214T234109Z` (detached; preflight gates green) |
| Gate to E-series | C0 report complete + operator authorize E3 cohort |

## Phase 2 — Controlled experiment portfolio (C-centric)

**Reference stack:** Variant **C** (minimal, one session per FEAT) + defect-fixed evaluator.  
**Controls:** frozen **A** and **B** artifacts from the serial experiment; optional short **A/B spot re-runs** only when a result needs cross-check (not every experiment).

### Design rules (every experiment)

- Identical starting TaskFlow tree (or documented fork).  
- Identical FEAT set (or documented subset with rationale).  
- Identical model pin (`AGENT_CURSOR_MODEL` / lab equivalent).  
- Identical resource budgets after D1.  
- Frozen acceptance suite after D2.  
- Complete telemetry after D3.  
- **Change one primary variable**; list confounders.  
- Prefer ≥2 repeats when cost allows; otherwise mark “n=1 exploratory”.  
- Do **not** retune success criteria after seeing results.  

### Experiment catalog

| Exp | Primary variable | Hold constant | Hypotheses (directional) | Primary metrics |
|-----|------------------|---------------|--------------------------|-----------------|
| **E1 Prompt simplification** | Coder prompt length / emphasis only | C session policy, tools, gates, model, FEATs | Shorter prompts may cut tokens; must not drop acceptance/security | Tokens, time, acceptance, security smoke |
| **E2 Instruction ablation** | Remove one instruction *class* at a time (e.g. “prescribe reasoning”) | Same as E1 | Some instructions are redundant; security/quality constraints are not | Same + qualitative diff review |
| **E3 Persistent vs fresh (within C family)** | Resume same chat vs **new chat during corrections within the same FEAT** (not cross-FEAT context sharing) | Prompt pack, gates, model | Persistence lowers tokens/time on retries; fresh may reduce context pollution | Tokens, time, sessions, acceptance, recovery fails |
| **E4 Context management** | Explicit context trim / summary / file-pointer policy | Persistence setting from best of E3 | Managed context beats naive long chat | Tokens, cache, acceptance, “lost requirement” incidents |
| **E5 Redundant verification** | Remove or keep an extra self-check ritual inside C | Persistence + prompt from prior winners | Extra AI self-check may not pay for itself | Tokens, time, acceptance, escaped bugs |
| **E6 Conditional independent reviewer** | Off vs on-trigger vs always-on (B-like) **on top of C** | C base | Always-on review costs more without acceptance gain; triggers catch high-risk | Tokens, time, acceptance, security findings |
| **E7 Model autonomy** | Fewer harness interrupts / tool denials / step splits | C + best prompt | More autonomy improves speed; risk of drift without gates | Time, cycles, gate fails, acceptance |
| **E8 Deterministic admin ops** | Queue/archive/commit stamps by script vs AI closer/committer | C implementer session | Scripts reduce tokens with no acceptance loss | Tokens, sessions, commit hygiene |

**Suggested sequence:** D-fixes → **fresh defect-corrected C reference baseline** → **E3** (session) → **E1/E2** (prompts) → **E4** (context) → **E5/E6** (verification) → **E8** (admin) → **E7** (autonomy).  
Rationale: evaluator integrity first; then re-baseline C under the fixed evaluator (historical serial scores are **not** directly comparable); then one-variable experiments.

### Methodological locks (operator 2026-12-14)

1. **E3** = persistent vs fresh sessions during **corrections within the same FEAT**. It must **not** introduce context sharing between unrelated FEATs.  
2. **Fresh C baseline required** after D1–D5 before any optimization comparison. The improved evaluator changes measurement; do not compare new runs to historical 9/10 / token tables as if identical.

### What we will not do yet

- Transfer winners into production AutoAgents or merge `feat/autoagents-v2`.  
- Multi-variable “kitchen sink” C′ without single-factor evidence.  
- Optimize solely for token count.  
- Declare C maximal or unimprovable.  

---

## Phase 3 — Lab package & promotion criteria

After experiments with positive evidence:

1. Document **C′** (improved minimalist lab harness) = C + accepted deltas.  
2. Optional confirmation re-run: C′ vs frozen C vs spot A/B.  
3. Update research docs + #8571 with promotion recommendation.  
4. **Only then** authorize mapping onto `feat/autoagents-v2` / production AutoAgents.

**Promotion bar (draft):**

- Acceptance ≥ reference C (defect-fixed suite).  
- No security smoke regression.  
- Tokens/time ≤ C or justified trade (e.g. +review on auth-only).  
- Telemetry complete; no silent zero.  
- Reproducible lab scripts + config checked in under the lab tree.  

---

## Mapping to paused V2 plan

| Lab learning | Later V2 use (do not implement now) |
|--------------|-------------------------------------|
| E1–E2 prompt results | V2-010 prompt pack |
| E3–E4 session/context | V2-002 / V2-009 / STANDARD path |
| E5–E6 verification | V2-007 REVIEW triggers |
| E8 admin | V2-006 / V2-013 |
| D1–D3 evaluator/telemetry | V2-003 / V2-004 / V2-008 |

Keep `docs/v2/PHASE2_REPORT.md` on `feat/autoagents-v2` as the implementation snapshot for later.

---

## Deliverables checklist (this research return)

- [x] Pause V2 implementation (preserve branch)  
- [x] Experimental roadmap (this file)  
- [x] Phase 1 defect fixes in lab (D1–D5) — see `reports/defect-fixes/` on test.ldeluipy.es  
- [ ] Fresh defect-corrected **C0 reference baseline** (contaminated run preserved; clean rerun required after path-isolation fix — see C0_CORRECTION_REPORT.md)  
- [ ] Launch E-series experiments (only after baseline + explicit go)  

---

## Immediate next ask for the operator

Authorize a **fresh C reference baseline** under the defect-corrected evaluator (lab only).  
Do **not** launch E-series, merge V2, or touch production AutoAgents until that baseline is recorded.

See also: [lab-defect-fixes/E3_EXPERIMENT_DESIGN.md](lab-defect-fixes/E3_EXPERIMENT_DESIGN.md) (design only; not launched).
