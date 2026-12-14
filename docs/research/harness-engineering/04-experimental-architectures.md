# Experimental architectures A / B / C

The experiment compares **complete harness systems**, not isolated single-factor changes. All variants targeted the same TaskFlow FEAT dataset and product API contract.

**Short executive summary of stack differences (not results):** [00-executive-findings.md — Harness stack differences](00-executive-findings.md#harness-stack-differences-a--b--c).

See [diagrams/abc-comparison.md](diagrams/abc-comparison.md).

## Variant A — Legacy (control)

- Stock `agent-loop.sh` steps via lab `harness_a.py`.
- Independent sessions for lifecycle stages (no persistent resume optimization).
- Existing verification/admin agents retained in the loop.
- Telemetry: PATH wrapper + `BENCHMARK_FORCE_STREAM=1`.
- Known issue: collector `invocations` attribution gap for A in the serial run; tokens recovered from stream files (see quantitative docs).

## Variant B — Persistent coder + independent AI tester

- One persistent primary coder session per FEAT (`harness_b.py`).
- Separate AI tester sessions; coder resumed when fixes needed.
- Deterministic administrative operations (queue/state) outside the model where possible.
- Removed routine standalone handoff/closing/committer sessions for the FEAT path.

## Variant C — Minimal single session

- One persistent AI session per FEAT (`harness_c.py`).
- Implementation, testing, self-review, and correction inside that session.
- Deterministic validation gates in the harness.
- No mandatory independent AI tester.

## Intentional differences

| Dimension | A | B | C |
|-----------|---|---|---|
| Primary session persistence | No | Yes (coder) | Yes (single) |
| Independent AI tester | Yes (stock) | Yes | No |
| Admin/lifecycle | Model-heavy stock roles | Mostly deterministic | Mostly deterministic |
| Goal | Control | Efficiency + review | Maximum efficiency |

Recovery behavior, retries, and max-cycle/retry budgets were harness-defined and logged per FEAT.
