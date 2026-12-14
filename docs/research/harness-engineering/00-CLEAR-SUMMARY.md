# Clear summary (start here)

Plain English. Numbers from experiment `taskflow-serial-20261214T104301Z`.

## Main idea

1. **Apply the paper** (*Unhobbling Agent Harnesses*): cut needless orchestration; keep real checks.  
2. **Test session count** on the same TaskFlow build:
   - **A** = many sessions per FEAT  
   - **B** ≈ one primary (coder) session per FEAT + AI tester sessions  
   - **C** = one session per FEAT  

We did **not** test “one session for the whole project (all FEATs).”

## Motivation

Does AutoAgents’ multi-agent loop help on Cursor Auto, or mostly spend tokens/time?

## Results (short)

**C** vs **A:** −58.3% tokens, −54.3% time, −66.7% sessions, **same** acceptance 9/10.  
**B** cost more than **C** and did not beat 9/10.  
Some late **C** “fails” were a **60s test timeout**, not “minimal can’t scale.”

## Decision (updated)

**Pause** V2 coding on `feat/autoagents-v2` (branch kept).  
**Lab next:** use **C** as reference, **A/B** as historical controls; fix evaluator defects; then one-variable experiments (prompts, sessions, context, verification, autonomy, deterministic admin). Do not assume C is maximal.  

Roadmap: [16-experimental-roadmap.md](16-experimental-roadmap.md).
