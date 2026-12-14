# Experimental validation plan (Phase 4 prep)

## Preconditions (fix first)

From TaskFlow research, fix evaluator defects before new science:

1. **Validation timeout ≠ product failure** — scale budgets with suite size; classify `TimeoutExpired`.  
2. Shared CSV / acceptance fixture defects that hit all variants.  
3. Collector attribution for all modes (no silent zero-token Legacy).  
4. Frozen external acceptance suite versioned with checksum.  
5. No post-experiment manual deploy credit to agents.

## Design rules

- Identical starting repositories  
- Identical FEAT requirements  
- Identical model pin (`AGENT_CURSOR_MODEL`)  
- Equivalent resource budgets  
- Complete telemetry  
- Repeat runs where practical  
- Test **individual** modifications before combining  
- Do **not** optimize exclusively for tokens  

## Primary comparisons

| Experiment | A | B | Hypothesis |
|------------|---|---|------------|
| E1 | LEGACY | STANDARD | STANDARD ≤ tokens/time at ≥ acceptance |
| E2 | STANDARD | REVIEW-always | Always-on AI review not worth cost for all FEATs |
| E3 | STANDARD | REVIEW-triggered | Triggers catch high-risk without full B cost |
| E4 | STANDARD + old 60s gate | STANDARD + scaled gate | Timeout bug reproduces / disappears |

## Metrics

Functional acceptance, security smoke, test suite health, maintainability notes (qualitative), tokens, wall time, sessions, recovery success, autonomy (fewer forced restarts).

## Scope expansion

After TaskFlow lab is clean: one or two **real** AutoAgents host projects (representative, non-destructive FEATs).

## Explicit bans

- Uncontrolled parallel benches  
- Production default flip mid-experiment  
- Declaring victory on a single run  
