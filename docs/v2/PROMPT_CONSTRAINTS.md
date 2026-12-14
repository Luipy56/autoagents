# Prompt vs orchestrator vs gate (V2-010 bill of materials)

| Constraint | STANDARD prompt | Deterministic orchestrator | Validation gate |
|---|---|---|---|
| Implement FEAT requirements | yes | — | — |
| Create/update tests | yes | — | runs tests |
| No secrets in git | yes | commit allowlists | — |
| Do not weaken auth | yes | REVIEW triggers on auth diffs | — |
| Queue rename / archive | — | admin_ops | — |
| Session resume | — | session_registry | — |
| Timeout ≠ product fail | — | — | validation_timeout class |
| Agent claim-done insufficient | — | completion_gate | requires evidence |
| Independent AI review | — | review_triggers + 020 | — |

Do not remove security/quality rows from the STANDARD prompt merely to shorten it.
