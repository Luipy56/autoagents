# Hypotheses, findings, and uncertainty

| Original hypothesis | Supporting evidence | Contradictory evidence | Final assessment | Confidence |
|---------------------|---------------------|------------------------|------------------|------------|
| Legacy AutoAgents adds unnecessary overhead | A used more IO tokens and wall time than B/C | A had some stronger UX/session choices | **Supported for efficiency** under this lab | Medium |
| Persistent per-FEAT sessions improve efficiency | B/C faster and cheaper on IO tokens | Serial order confound; single app domain | **Supported tentatively** | Medium |
| Independent AI verification improves software quality | B higher harness FEAT pass rate; compact code | External acceptance 9/10 equal to C; no clear functional win | **Not supported as unconditional requirement** | Medium |
| Minimalist harnesses fail as complexity grows | Early narrative after C late FEAT fails | Pytest timeout explanation; C more tests | **Challenged / largely withdrawn** for that cause | Medium-high on timeout cause |
| More agent sessions → better software | — | A most sessions, weakest efficiency; acceptance parity | **Not supported** | Medium |
| Cursor Auto needs heavy prescriptive orchestration | Historical AutoAgents design | C competitive functionally with less orchestration | **Doubtful; needs more trials** | Low-medium |
| Deterministic admin ops reduce model waste | B/C design intent + lower IO | Hard to isolate from persistence | **Plausible; not isolated** | Low-medium |

Interpretation **changed** during the study: we initially overweighted harness FEAT completion and underweighted evaluation-infra defects.
