#set page(
  paper: "a4",
  margin: (x: 1.4cm, y: 1.3cm),
  numbering: "1 / 1",
  number-align: center,
)
#set text(font: "DejaVu Sans", size: 9.2pt, fill: rgb("#111"))
#set par(justify: true, leading: 0.95em)
#set heading(numbering: none)

#let accent = rgb("#0a7a2f")
#let muted = rgb("#555")
#let rule = rgb("#cfd5d1")

#let hline() = {
  v(0.25em)
  line(length: 100%, stroke: 0.6pt + rule)
  v(0.25em)
}

#align(center)[
  #text(size: 15pt, weight: "bold")[AutoAgents Harness Engineering]
  #v(0.15em)
  #text(size: 10.5pt, fill: muted)[Empirical comparison of Legacy, Persistent+Tester, and Minimal harnesses on Cursor Auto]
  #v(0.2em)
  #text(size: 8.5pt, fill: muted)[Research report · Primary experiment `taskflow-serial-20261214T104301Z` · Documentation milestone (V2 not implemented)]
]
#hline()

== 1. Motivation and questions
Triggered by Lance Martin's engineering article _Unhobbling Agent Harnesses_ (Anthropic / claude.dev, Dec 2026): as models improve, harness structure that once patched weaknesses can add cost without benefit. AutoAgents is a multi-role, queue-driven coding harness around Cursor Agent. We asked whether orchestration improves outcomes or wastes time and tokens; whether independent AI verification justifies overhead; whether frontier-Claude lessons apply to *Cursor Auto*; and which work belongs to the LLM versus deterministic software.

Literature used as background (verified): Unhobbling Agent Harnesses (engineering article); Cemri et al., _Why Do Multi-Agent LLM Systems Fail?_ (arXiv:2503.13657, preprint; MAST taxonomy). Several other titles from planning notes were *not* independently verified and are not cited. Results on named frontier models do not automatically transfer to Cursor Auto's routed models.

== 2. Architectures under test
We compared *complete harnesses*, not single-variable ablations, on the same TaskFlow FEAT dataset (12 progressive full-stack features; FastAPI + React + SQLite) in isolated lab trees A/B/C.

#grid(
  columns: (1fr, 1fr, 1fr),
  gutter: 0.6em,
  [
    #text(weight: "bold", fill: accent)[A · Legacy]
    #v(0.15em)
    Stock AutoAgents loop (`ffb0bdb…`). Fragmented sessions per lifecycle role (coder, handoff, tester, closing, committer). Control condition with telemetry wrapper.
  ],
  [
    #text(weight: "bold", fill: accent)[B · Persistent + Tester]
    One persistent coder session per FEAT; independent AI tester; deterministic admin ops; resume coder for fixes.
  ],
  [
    #text(weight: "bold", fill: accent)[C · Minimal]
    One persistent session per FEAT for implement / self-test / fix; deterministic validation; no mandatory independent AI tester.
  ],
)

#hline()
== 3. Quantitative results (verified)
End-to-end times from `SERIAL_STATE`. Token counters: B/C from collector `invocations` (matches stream windows); *A tokens recovered from stream files* in the A time window because collector stored 0 A invocation rows for this experiment (attribution gap — *not* treated as zero).

#table(
  columns: (2.4fr, 1fr, 1fr, 1fr),
  inset: 0.35em,
  stroke: 0.4pt + rule,
  align: (left, right, right, right),
  [*Metric*], [*A*], [*B*], [*C*],
  [End-to-end time], [1h 34m 11s], [1h 06m 03s], [43m 00s],
  [Invocations (streams)], [36], [28], [12],
  [Input tokens], [2,423,600], [1,822,088], [1,019,792],
  [Output tokens], [344,562], [193,705], [133,648],
  [Input + output], [2,768,162], [2,015,793], [1,153,440],
  [Cache read (not summed into IO)], [19,441,664], [11,284,096], [8,190,720],
  [Reasoning tokens], [54,675], [42,909], [3,499],
  [Harness FEAT pass], [4/12], [9/12], [7/12],
)

#v(0.3em)
#align(center)[
  #text(size: 11pt, weight: "bold", fill: accent)[C vs A: 58.3% lower recorded input+output tokens · 54.3% lower end-to-end time]
]
#text(size: 8pt, fill: muted)[B vs A: −27.2% IO tokens, −29.9% time. Monetary billing was unavailable — token cuts are not confirmed cash savings. Cache counters are reported separately and are not merged into a single unsupported total.]



== Comparative charts (derived from verified table)
IO tokens = input + output only (cache excluded).

#let bar(label, val, maxv, unit: "") = {
  let w = 100% * (val / maxv)
  grid(columns: (2.2cm, 1fr, 2.4cm), gutter: 0.35em,
    text(size: 8pt, weight: "bold")[#label],
    box(width: 100%, height: 0.55cm, fill: rgb("#e8eee9"), radius: 1pt)[
      #box(width: w, height: 100%, fill: rgb("#0a7a2f"), radius: 1pt)
    ],
    align(right, text(size: 8pt)[#unit]),
  )
  v(0.15em)
}

#text(weight: "bold", size: 9pt)[Recorded input + output tokens]
#bar("A Legacy", 2768162, 2768162, unit: "2.77M")
#bar("B Persist", 2015793, 2768162, unit: "2.02M")
#bar("C Minimal", 1153440, 2768162, unit: "1.15M")
#v(0.35em)
#text(weight: "bold", size: 9pt)[End-to-end execution time (seconds)]
#bar("A Legacy", 5651, 5651, unit: "1h34m")
#bar("B Persist", 3963, 5651, unit: "1h06m")
#bar("C Minimal", 2580, 5651, unit: "43m")


#pagebreak()


== 4. Quality findings and surprises
*Harness completion ≠ functional completion.* Despite uneven FEAT pass rates, audit-time frozen external acceptance scored *9/10 for A, B, and C*. FEAT state alone is a weak product-quality metric.

*Pytest timeout (60s) biased late FEATs.* Audit suite durations: A ~43s (72 tests), B ~97s (61), C ~157s (91). Official logs show `TimeoutExpired` especially for C FEAT-008..012. This challenges the earlier hypothesis that the minimalist harness "could not handle complexity"; the evaluation gate penalized larger/slower suites.

*Independent AI verification (B vs C).* B had higher harness FEAT completion and more compact code, but available external acceptance did not show a general functional advantage over C. Evidence does *not* justify requiring an independent AI tester for every FEAT; it also does not prove verification is useless.

*Evaluator and deploy caveats.* A shared CSV-import acceptance failure affected all variants (fixture/project-context defect). HTTP 500 / skeleton backends after restores required *manual* restarts, migrations, frontend rebuilds, SPA routing fixes, and an operator admin seed — not autonomous agent credit.

== 5. Hypotheses (summary)

#table(
  columns: (2.2fr, 1.4fr, 2fr),
  inset: 0.32em,
  stroke: 0.4pt + rule,
  [*Hypothesis*], [*Assessment*], [*Note*],
  [Legacy adds overhead], [Supported (efficiency)], [A slowest / most IO tokens],
  [Persistent sessions help], [Tentatively supported], [B/C better efficiency],
  [Independent AI verify always helps], [Not supported as mandatory], [Acceptance parity A/B/C],
  [Minimal fails with complexity], [Challenged], [Timeout explanation],
  [More sessions ⇒ better software], [Not supported], [A most sessions],
)

== 6. Proposed AutoAgents V2 (recommendation only)
*Adaptive Persistent Harness:* one persistent primary session per FEAT; deterministic lifecycle; evidence-based quality gates; *conditional* independent review.

#grid(
  columns: (1fr, 1fr, 1fr),
  gutter: 0.5em,
  [*STANDARD* (from C): persistent session + deterministic gates.],
  [*REVIEW* (from B): persistent coder + independent reviewer when deterministic policy triggers (authz, migrations, destructive ops, repeated gate fails).],
  [*LEGACY*: retain fragmented loop for compatibility and future benchmarks.],
)

Gates must not accept "agent claimed done". Validation timeouts must scale with suite size. Observability (tokens, timing, attribution) is first-class. *This milestone documents V2; it does not implement it.*

== 7. Limitations
Few comparable runs; one app domain; Cursor Auto routing opacity; serial-order confound; no billing export; retrospective A telemetry; limited acceptance coverage; post-experiment manual deploy ops; no full ablation; no security certification; no statistical significance. Findings are useful engineering evidence, not universal proof.

== 8. Artifacts
Full technical docs: `docs/research/harness-engineering/` on branch `docs/harness-engineering-research`. Evidence archive and PDF attached to the Redmine milestone ticket. Lab: https://test.ldeluipy.es/{A,B,C}.

#align(center)[
  #v(0.6em)
  #text(size: 8pt, fill: muted)[AutoAgents · Luipy / AMVARA research documentation · English · Max 4 pages]
]
