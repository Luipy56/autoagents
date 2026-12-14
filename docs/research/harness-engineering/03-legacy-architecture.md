# Original AutoAgents architecture (baseline)

**Pinned baseline commit:** `ffb0bdb815741e764802a3e477d27bbc83e0d276`  
Message: *Pin cursor-agent --model to stop silent grok billing.*

## Package layout

AutoAgents installs as an `agents/` tree. Core pieces at baseline:

| Component | Role |
|-----------|------|
| `agent-loop.sh` | Deterministic orchestrator; cycles FEAT/WIP/test/closing/commit and optional reviewers |
| `010-feature-coder.md` | Feature Coder prompt |
| `012-feature-coder-handoff.md` | Handoff between feature and coding stages |
| `020-test.md` | Tester prompt |
| `030-closing-reviewer.md` | Closing reviewer |
| `040-committer.md` | Committer |
| `001-gh-reviewer.md` | GitHub issue/PR sweep (optional) |
| `007-quality-monitor/` | Optional hygiene monitor |
| `008-enhancement-reviewer` | Optional enhancement review |
| `005-marketing-repos-reviewer` | Optional marketing review |
| `tasks/` | Queue filenames encode state (`FEAT-`, `WIP-`, `UNTESTED-`, `CLOSED-`, …) |
| `testing/` | In-flight tester artifacts |
| GitHub / Redmine helpers | Integrations for issues and sync (env-gated) |

Diagram: [diagrams/legacy-lifecycle.md](diagrams/legacy-lifecycle.md)

## FEAT lifecycle (conceptual)

1. FEAT/NEW task appears in queue.  
2. Feature Coder implements (Cursor session).  
3. Handoff agent prepares coding continuation.  
4. Coder works WIP.  
5. Tester validates; may bounce back.  
6. Closing reviewer archives.  
7. Committer commits when warranted.

Optional loops (001/005/007/008) run on schedules/flags, independent of a single FEAT.

## Session fragmentation rationale (historical)

Design intent at the time: isolate roles (coder vs tester vs closer), reduce cross-role prompt pollution, and allow specialized prompts. Fresh sessions were treated as a safety property. This documentation does **not** label that rationale as a "mistake"; later evidence challenges its efficiency under Cursor Auto.

## Intelligence vs deterministic work

| Typically needs a model | Can be deterministic |
|-------------------------|----------------------|
| Writing/editing product code | Queue file moves, naming, archival paths |
| Interpreting FEAT prose | Invoking pytest/build with fixed commands |
| Judging ambiguous UX | Restart services, migrations when scripted |
| Proposing commit messages (optional) | Git add/commit when policy says so |

## Telemetry note for experiments

Lab Variant A reused the stock loop with a PATH telemetry wrapper (`cursor-agent` → collector). Production AutoAgents on customer hosts was left untouched during benchmarking.
