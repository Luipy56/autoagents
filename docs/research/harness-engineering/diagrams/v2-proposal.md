# AutoAgents V2 proposal (not implemented)

```mermaid
flowchart TD
  FEAT[FEAT released] --> MODE{Review policy}
  MODE -->|STANDARD| S[Persistent primary session<br/>implement + self-review + tests]
  MODE -->|REVIEW| R[Persistent coder + independent AI reviewer]
  MODE -->|LEGACY| L[Original fragmented loop]
  S --> G[Deterministic quality gates]
  R --> G
  L --> G
  G -->|pass| DONE[Close + commit]
  G -->|fail| FIX[Resume primary session]
  FIX --> G
```
