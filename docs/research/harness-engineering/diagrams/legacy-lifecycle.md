# Legacy AutoAgents FEAT lifecycle

```mermaid
flowchart TD
  Q[FEAT / NEW queue] --> FC[Feature Coder<br/>fresh session]
  FC --> HO[Handoff Agent<br/>fresh session]
  HO --> COD[Coder WIP<br/>fresh session]
  COD --> TST[Tester<br/>fresh session]
  TST -->|fail| COD
  TST -->|pass| CL[Closing Reviewer<br/>fresh session]
  CL --> CM[Committer<br/>fresh session]
  CM --> DONE[Archive done/YYYY/MM/DD]
  OPT1[001 GH Reviewer] -.-> Q
  OPT2[007 Quality / 008 Enhancement / 005 Marketing] -.-> Q
```
