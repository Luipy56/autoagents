# Repository audit (Phase 1)

**Inspected:** `/root/Repos/autoagents` on `main` (`b6fdd50`)  
**Focus:** orchestration waste and reliability gaps identified by TaskFlow research — not a full security certification.

## Layout

| Path | Role |
|------|------|
| `agent-loop.sh` (~1094 lines) | Deterministic orchestrator; FEAT/WIP/test/closing/commit + optional 001/005/007/008 |
| `010-feature-coder.md` | Feature coder prompt |
| `012-feature-coder-handoff.md` | Handoff between feature and coding stages |
| `020-test.md` | Independent AI tester |
| `030-closing-reviewer.md` | Closing reviewer |
| `040-committer.md` | Committer (cursor by default) |
| `001-gh-reviewer.md` + helpers | GitHub sweep / optional local log reviewer |
| `005-marketing-repos-reviewer*` | Optional marketing (env-gated, default off) |
| `007-quality-monitor/` | Optional hygiene monitor (default off) |
| `008-enhancement-reviewer*` | Optional enhancement review (default on) |
| `tasks/`, `testing/active/` | Queue and in-flight tester artifacts |
| `redmine_sync.py`, GH helpers | Integrations |
| `IFNEWMUST.md`, `autoagents.env.example` | Install / env contract |

## Identified problem classes

### 1. Redundant LLM invocations (high confidence)

- Stock FEAT path still uses **fresh sessions** for coder → handoff → tester → closer → committer.
- Research Variant A paid for that fragmentation (36 unique sessions / FEAT path aggregate vs 12 for Minimal).
- Handoff (`012`) is a short prompt but still a full Cursor invocation + context rebuild.

### 2. Administrative work still near the model (high)

- Queue file renames, archival paths, and many lifecycle transitions are orchestrator-owned, but committer/closer still call the model for work that can be policy scripts (stamp commits already partially constrained on `main`).
- Closing + committer as mandatory AI steps were removed in experimental B/C with no acceptance loss at 9/10.

### 3. Excessively fragmented / role-prescriptive prompts (medium)

- Multiple agents repeat “read the FEAT”, explore the repo, and restate quality/security rules.
- Research favors fewer sessions so the model keeps working memory; prompts still assume amnesia between roles.

### 4. Repeated repository exploration / context reconstruction (high)

- Each fresh session re-discovers tree, stack, and FEAT intent.
- Persistent session (B/C) is the primary mitigation; V2 should resume the **same** session id/transcript for corrections.

### 5. Mandatory verification that can become conditional (high)

- Independent AI tester (`020`) is always on the Legacy path.
- B kept it mandatory; C dropped it and matched acceptance. V2: **REVIEW** mode on deterministic triggers only.

### 6. Recovery / retry inefficiencies (medium)

- Wall-clock timeouts per step exist (`AGENT_*_TIMEOUT_MINUTES`); loop continues non-fatally on timeout — good for uptime, weak for evidence-based gates.
- TaskFlow lab used a **fixed 60s pytest** gate that mislabeled C failures; production loop must not confuse infrastructure timeout with product failure.

### 7. Fragile validation timeouts (high — lab; verify per install)

- Configurable project validation commands/timeouts are a hard V2 requirement.
- Need explicit distinction: `TimeoutExpired` vs test assertion failure vs agent claim-done.

### 8. Observability gaps (high)

- Token/session/timing were reconstructed post-hoc for Variant A (collector gap).
- V2 needs first-class invocation logging (session id, step, FEAT, tokens, wall time, exit class) without relying on ad-hoc stream recovery.

## What to preserve (do not strip in V2)

- GitHub / Redmine integrations  
- Quality Monitor / Enhancement / Marketing as **optional** scheduled paths  
- FEAT queue file protocol and unattended loop  
- Multi-provider / pinned `AGENT_CURSOR_MODEL` behavior  
- Recovery across process restarts (strengthen, do not delete)

## Audit caveats

- This audit is architecture-oriented from research + static loop/prompt inspection.
- It is **not** a line-by-line security review of every host install’s `autoagents.env`.
- Production installs may diverge via env flags; V2 must keep LEGACY selectable.
