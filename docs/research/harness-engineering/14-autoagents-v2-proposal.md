# Proposed direction: AutoAgents V2 (not implemented)

**Working title:** AutoAgents V2 — Adaptive Persistent Harness  
**Status:** recommendation requiring further validation.

## Primary principle

One persistent primary model session per FEAT, with deterministic lifecycle orchestration and **conditional** independent AI verification.

## Modes

### STANDARD (from C)

Persistent session; implement; self-review; tests; autonomous correction; mandatory deterministic gates; deterministic lifecycle.

### REVIEW (from B)

Persistent coder + independent AI reviewer/tester; resume coder for fixes; deterministic gates. Triggers should prefer **deterministic policies** (authz, migrations, destructive ops, repeated gate failures, explicit FEAT flags)—not a mandatory LLM classifier that only decides to call another LLM.

### LEGACY

Keep original fragmented architecture for compatibility, rollback, and future benchmarks.

## Mandatory quality gate

FEAT success must not be "agent claimed done". Require evidence: unit/integration/regression tests, build, runtime/browser/deploy checks as applicable. Validation timeouts must be configurable and proportional to suite size.

## Component directions

| Component | Direction |
|-----------|-----------|
| FEAT queue / lifecycle | Retain |
| GitHub / Redmine integrations | Retain |
| Feature Coder | Persistent session |
| Handoff | Exceptional recovery only |
| Tester | Conditional independent verification |
| Closing Reviewer | Primarily deterministic |
| Committer | Primarily deterministic |
| Quality / Enhancement monitors | Retain; evaluate separately |
| Marketing reviewer | Optional independent workflow |
| Observability | First-class |

Diagram: [diagrams/v2-proposal.md](diagrams/v2-proposal.md)

**This milestone does not implement V2.**
