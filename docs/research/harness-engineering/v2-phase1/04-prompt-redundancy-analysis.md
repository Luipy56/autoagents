# Prompt redundancy analysis (Phase 3 prep)

## Inventory (current)

| Prompt | Approx lines | Role |
|--------|-------------:|------|
| `010-feature-coder.md` | 56 | Implement FEAT |
| `012-feature-coder-handoff.md` | 15 | Bridge to WIP coder |
| `020-test.md` | 88 | Independent AI test |
| `030-closing-reviewer.md` | 66 | Close/archive judgment |
| `040-committer.md` | 69 | Commit message / git via agent |
| `001-gh-reviewer.md` | 85 | GH sweep |
| `005-marketing-repos-reviewer.md` | 37 | Marketing (optional) |
| `008-enhancement-reviewer.md` | 59 | Enhancement (optional) |

## Likely redundancy classes (to verify in ablation)

1. **Cross-role repetition** — “read FEAT”, “explore repo”, “do not invent APIs”, security sermons duplicated in 010/020/030.  
2. **Already enforced by software** — queue naming, when to commit, docker restart recipes that belong in scripts.  
3. **Prescribing reasoning** — step-by-step “think about X” that newer models may not need.  
4. **Emphatic stacking** — multiple ALL-CAPS / “MUST” lines that do not add new constraints.  
5. **Handoff prompt** — candidate for removal on STANDARD if session persistence replaces role handoff.

## Ablation rules (mandatory)

- Do **not** remove security, functional, or quality requirements merely to shorten text.  
- Do **not** assume shorter ⇒ better.  
- Evaluate variants independently with frozen acceptance + telemetry.  
- Keep a prompt bill of materials: which constraint lives in prompt vs gate vs script.

## Proposed Phase 3 experiments (later)

| ID | Change | Control |
|----|--------|---------|
| P-A | STANDARD prompt = slim 010 only | Legacy multi-prompt path |
| P-B | Remove 012 on STANDARD | STANDARD with 012 still called |
| P-C | Move commit policy fully to script; 040 unused on STANDARD | 040 still AI |
| P-D | Condensed 020 used only in REVIEW | Full 020 always |

## Security hold-backs

Never ablate away: secrets handling, auth boundaries, “do not disable tests to make FEAT green”, license/IP constraints already in prompts.
