# Compatibility and migration strategy

## Compatibility

- `AGENT_HARNESS_MODE=legacy|standard|review` (names TBD; document in `IFNEWMUST.md`).  
- Fresh installs may default to LEGACY until STANDARD passes Phase 4 gates.  
- Optional agents (001/005/007/008) remain env-gated as today.

## Migration steps (operator)

1. Upgrade AutoAgents; leave mode=LEGACY.  
2. Enable telemetry; confirm logs.  
3. Run STANDARD on a non-critical FEAT in a lab clone.  
4. Compare gates/acceptance vs LEGACY.  
5. Enable REVIEW triggers for sensitive paths.  
6. Flip default only after signed-off evidence on #8571.

## Rollback

- Set mode=LEGACY (immediate).  
- Git revert of V2 FEAT commits if loop broken.  
- Session registry files are additive; deleting them returns to fresh-session behavior.

## Data / queue

- Keep existing `tasks/` filename protocol.  
- Do not require operators to rewrite in-flight FEATs mid-loop; document drain-then-upgrade.
