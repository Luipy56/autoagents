# Experimental failures and infrastructure lessons

Documented failure classes:

1. Cursor auth / HOME / ACL issues for bench users.
2. Stale uvicorn serving skeleton APIs after restores.
3. Variant A telemetry attribution gap in collector invocations.
4. Fixed 60s pytest timeout false failures.
5. Parallel host contention vs serial clarity.
6. External CSV fixture defect affecting all variants equally.
7. Post-experiment human deployment interventions (restarts, migrations, admin seed, htaccess).

Failed experiments were not discarded; they informed methodology changes leading to the serial primary run.

**Benchmark harness overhead** itself became a lesson: orchestration and validation infrastructure can mislabel success/failure and dominate narratives. That mirrors the original research motivation.
