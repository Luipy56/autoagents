# Experimental harness comparison (stack, not results)

Same product (TaskFlow), same FEATs, same Cursor Auto. Differences are **orchestration only**.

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

| Dimension | A Legacy | B Persistent + Tester | C Minimal |
|-----------|----------|----------------------|-----------|
| Lab driver | `harness_a.py` → `agent-loop.sh` | `harness_b.py` | `harness_c.py` |
| Sessions / FEAT | Many fresh role sessions | 1 persistent coder + separate AI tester | 1 persistent session |
| AI implementer | Coder + handoff + WIP roles | Persistent coder | Same single session |
| AI tester | Stock independent tester | Independent AI tester (mandatory) | No mandatory AI tester (self-test) |
| Close / commit | Closer + committer agents | Dropped as routine AI roles | Dropped as routine AI roles |
| Admin / gates | Model-heavy stock loop | Deterministic harness ops | Deterministic validation gates |

**Memory aid:** A = fragmented specialists · B = persistent coder + AI reviewer · C = one agent + deterministic gates.
