# Experimental harness comparison

```mermaid
flowchart LR
  subgraph A[Variant A Legacy]
    A1[Stock agent-loop steps]
    A2[Fragmented sessions]
    A3[Independent tester + closing + committer]
  end
  subgraph B[Variant B Persistent + Tester]
    B1[One coder session per FEAT]
    B2[Independent AI tester]
    B3[Deterministic admin ops]
  end
  subgraph C[Variant C Minimal]
    C1[One session per FEAT]
    C2[Self-test + self-fix]
    C3[Deterministic validation]
  end
```
