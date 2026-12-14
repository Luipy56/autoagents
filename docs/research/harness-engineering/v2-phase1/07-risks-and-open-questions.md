# Risks and unresolved questions

## Risks

| Risk | Severity | Mitigation |
|------|----------|------------|
| STANDARD regresses security/UX vs Legacy (TaskFlow: A looked stronger on observed auth/UX) | High | Keep REVIEW triggers for auth paths; do not claim equivalence; security smoke in E1 |
| Persistent sessions accumulate bad context | Medium | Soft reset after N fails; optional session recycle policy |
| Observability still incomplete on some Cursor builds | High | Fail closed on missing telemetry in science runs; never invent zeros |
| Prompt ablation removes a real constraint | High | Hold-back list; dual control experiments |
| Operators flip production default early | High | Docs + Redmine gate; LEGACY default until sign-off |
| Lab timeout bug returns in new form | High | Explicit timeout taxonomy in V2-003 |
| Real projects ≠ TaskFlow | High | Expand Phase 4 scope before org-wide default |

## Open questions

1. Exact session resume API stability for `cursor-agent` across versions?  
2. Which REVIEW triggers are worth their token cost on real repos?  
3. Should committer remain AI on LEGACY only, or also optional narrative commits on STANDARD?  
4. How to score “autonomy” without rewarding skipped gates?  
5. Billing export still unavailable — how to report cost ethically (tokens only)?  
6. Is there a separate implementation ticket, or is #8571 both research + implementation hub?

## Research findings that constrain claims

- Same acceptance 9/10 ≠ functional/security equivalence.  
- Token cuts ≠ confirmed cash savings.  
- Independent verification is not useless — only “not mandatory always.”
