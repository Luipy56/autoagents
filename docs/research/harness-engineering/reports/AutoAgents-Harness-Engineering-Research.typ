// AutoAgents Harness Engineering — AMVARA Investigation Report
// Opens with executive findings (operator brief). Data ≠ layout: data.json
// No em dash (U+2014). Inside [...], function calls need #.

#import "../../templates/amvara/common.typ": *

#let data = json("data.json")

#let section(title) = section-title(title)

#let callout(title, body) = {
  block(
    width: 100%,
    breakable: false,
    fill: amvara-bg,
    stroke: (left: 3pt + amvara-red),
    inset: (x: 10pt, y: 8pt),
    {
      text(weight: "bold", size: 9.5pt, fill: amvara-navy)[#title]
      v(3pt)
      text(size: 9.5pt)[#body]
    },
  )
}

#let data-table(headers, rows, col-frs) = {
  block(breakable: false, {
    table(
      columns: col-frs,
      stroke: 0.45pt + amvara-line,
      inset: (x: 6pt, y: 4.5pt),
      fill: (_, row) => if row == 0 { amvara-navy } else if calc.odd(row) { amvara-bg } else { white },
      ..headers.map(h => text(fill: white, weight: "bold", size: 8pt)[#h]),
      ..rows.map(r => r.map(c => text(size: 8pt)[#c])).flatten(),
    )
  })
}

#amvara-page({
  grid(
    columns: (28mm, 1fr),
    column-gutter: 12pt,
    align(left + top)[
      #image(assets-dir + "/amvara_web_logo.svg", width: 100%)
    ],
    align(left + top)[
      #text(size: 15pt, weight: "bold", fill: amvara-navy)[#data.title]
      #v(3pt)
      #text(size: 9.5pt, fill: amvara-gray)[#data.subtitle]
      #v(2pt)
      #text(size: 8.5pt, fill: amvara-gray)[#data.org_line]
      #v(6pt)
      #grid(
        columns: (auto, auto, auto),
        column-gutter: 8pt,
        block(
          fill: amvara-navy,
          inset: (x: 8pt, y: 4pt),
          text(fill: white, size: 8pt, weight: "bold")[REF · #data.doc_id],
        ),
        align(horizon)[#text(size: 8pt, fill: amvara-gray)[Date: #data.date]],
        align(horizon)[#text(size: 8pt, fill: amvara-gray)[Ticket: \##data.ticket]],
      )
    ],
  )
  v(8pt)
  line(length: 100%, stroke: 2.5pt + amvara-red)
  v(8pt)

  // --- Executive findings (first) ---
  section[Executive findings]

  text(weight: "bold", size: 9.5pt, fill: amvara-navy)[Harness stack differences (not results)]
  v(0.15em)
  [
    Same TaskFlow app, same FEAT backlog, same Cursor Auto. Only the *AutoAgents orchestration*
    around the agent changes — not the product stack.
  ]
  v(0.2em)
  data-table(
    ([Dimension], [A Legacy], [B Persist+Tester], [C Minimal]),
    (
      ([Sessions / FEAT], [Many fresh role sessions], [1 persistent coder + AI tester sessions], [1 persistent session only]),
      ([AI implementer], [Coder + handoff + WIP roles], [Persistent coder], [Same single session]),
      ([AI tester], [Stock independent tester], [Independent AI tester (mandatory)], [No mandatory AI tester (self-test)]),
      ([Close / commit], [Closer + committer agents], [Dropped as routine AI roles], [Dropped as routine AI roles]),
      ([Admin / gates], [Model-heavy stock loop], [Deterministic harness ops], [Deterministic validation gates]),
      ([Lab driver], [harness_a / agent-loop], [harness_b.py], [harness_c.py]),
    ),
    (1.15fr, 1.2fr, 1.35fr, 1.35fr),
  )
  text(size: 8pt, fill: amvara-gray)[
    Memory aid: *A* = fragmented specialists · *B* = persistent coder + AI reviewer · *C* = one agent + deterministic gates.
  ]

  v(0.45em)
  callout(
    "Main finding",
    [
      Reducing harness complexity reduced recorded input and output token consumption by
      *#str(data.reductions.C_vs_A_io_pct)%*, end-to-end execution time by
      *#str(data.reductions.C_vs_A_time_pct)%*, and unique sessions by
      *#str(data.reductions.C_vs_A_sessions_pct)%*, while maintaining the same observed
      external acceptance score. Experiment #raw(data.experiment_id).
    ],
  )

  v(0.35em)
  data-table(
    ([Metric], [Legacy], [Persistent + Tester], [Minimal]),
    (
      ([Input + output tokens], [2,768,162], [2,015,793], [1,153,440]),
      ([Execution time], [94.2 min], [66.1 min], [43.0 min]),
      ([Unique sessions], [36], [25], [12]),
      ([Backend tests passed], [72], [61], [91]),
      ([External acceptance], [9/10], [9/10], [9/10]),
    ),
    (2.0fr, 1fr, 1.15fr, 1fr),
  )
  text(size: 7.5pt, fill: amvara-gray)[
    Sessions: A ≈ stream files in window; B/C = collector unique sessions (B window streams = 28).
    IO tokens: A stream recovery; B/C collector (reconciled). Time: SERIAL_STATE.
  ]

  v(0.25em)
  align(center)[
    #image("executive-abc-bars.png", width: 78%)
  ]

  v(0.3em)
  text(weight: "bold", size: 9pt, fill: amvara-navy)[Unexpected discovery · verification · recommendation]
  v(0.12em)
  [
    C’s late FEAT fails were a fixed *60s* pytest timeout (91 tests ~157s later). B used
    ~*#str(data.reductions.B_vs_C_io_more_pct)%* more IO tokens and
    ~*#str(data.reductions.B_vs_C_time_more_pct)%* more time vs C at the same *9/10*
    acceptance — keep independent AI review *conditional*. *C* is the V2 foundation;
    *B* when risk justifies; *A* fragmentation not justified by available functional eval.
  ]
  v(0.25em)
  [
    *AutoAgents V2 — Adaptive Persistent Harness:* one persistent session per FEAT;
    deterministic gates; conditional AI review; configurable validation budgets;
    evidence-based completion; observability; Legacy compatibility. Default minimalist;
    add orchestration when justified.
  ]
  v(0.25em)
  callout(
    "Scientific qualification",
    [
      TaskFlow evidence only. Limited acceptance coverage; no billing export; Legacy
      telemetry recovered retrospectively; post-experiment deploy ops. Do not claim A/B/C
      functional or security equivalence, nor cash savings from tokens.
      *Orchestrate execution, not intelligence.*
    ],
  )

  // --- Supporting detail ---
  section[1. Document control]
  kv-table((
    ([Document type], [#data.doc_type]),
    ([Brand], [AMVARA]),
    ([Experiment], raw(data.experiment_id)),
    ([Baseline commit], raw(data.baseline_commit)),
    ([Full docs], link(data.docs_url)[docs/research/harness-engineering]),
  ))

  section[2. Motivation (brief)]
  [
    Triggered by Lance Martin, _Unhobbling Agent Harnesses_ (Anthropic / claude.dev, Dec 2026).
    Does AutoAgents improve Cursor Agent, or does excess orchestration waste time/tokens and
    create false completion signals? Also: Cemri et al., arXiv:2503.13657. Unverified titles
    from planning notes were not cited.
  ]

  section[3. Architectures (detail)]
  [
    See executive stack table above. Legacy FEAT path conceptually:
    Feature Coder → Handoff → WIP Coder → Tester → Closing → Committer (each typically a fresh
    Cursor session). B collapses implementer into one resumed coder and keeps an independent
    AI tester. C collapses implementer and tester into one resumed session and moves pass/fail
    authority toward deterministic harness gates.
  ]

  section[4. Extended metrics]
  data-table(
    ([Metric], [A], [B], [C]),
    (
      ([End-to-end (SERIAL_STATE)], data.metrics.A.e2e, data.metrics.B.e2e, data.metrics.C.e2e),
      ([Window stream files], str(data.metrics.A.inv), str(data.metrics.B.inv), str(data.metrics.C.inv)),
      ([Unique sessions], str(data.metrics.A.sessions), str(data.metrics.B.sessions), str(data.metrics.C.sessions)),
      ([Input tokens], [2,423,600], [1,822,088], [1,019,792]),
      ([Output tokens], [344,562], [193,705], [133,648]),
      ([Cache read (not in IO)], [19,441,664], [11,284,096], [8,190,720]),
      ([Reasoning], [54,675], [42,909], [3,499]),
      ([Harness FEAT pass], data.metrics.A.feat, data.metrics.B.feat, data.metrics.C.feat),
    ),
    (2.2fr, 1fr, 1fr, 1fr),
  )

  pagebreak()

  section[5. Quality findings]
  list(
    [Harness FEAT pass (A 4/12, B 9/12, C 7/12) ≠ functional ranking: acceptance #data.acceptance.],
    [Fixed 60s pytest timeout biased late FEATs (C FEAT-008..012 especially).],
    [Independent AI verification is optional, not mandatory, on current evidence.],
    [Shared CSV acceptance fixture defect hit all variants. Post-experiment manual deploy fixes are ops, not agent credit.],
  )

  section[6. Hypotheses]
  data-table(
    ([Hypothesis], [Assessment], [Note]),
    (
      ([Legacy adds overhead], [Supported (efficiency)], [A slowest / most IO]),
      ([Persistent sessions help], [Tentatively supported], [B/C better efficiency]),
      ([Independent AI verify always], [Not mandatory], [Acceptance parity]),
      ([Minimal fails with complexity], [Challenged], [Timeout explanation]),
      ([More sessions ⇒ better software], [Not supported], [A most sessions]),
    ),
    (2.0fr, 1.35fr, 1.6fr),
  )

  section[7. V2 modes (recommendation only)]
  data-table(
    ([Mode], [Basis]),
    (
      ([STANDARD], [From C: persistent session + deterministic gates]),
      ([REVIEW], [From B: + independent reviewer on deterministic triggers]),
      ([LEGACY], [Keep fragmented loop for compatibility / benchmarks]),
    ),
    (1fr, 2.4fr),
  )
  v(0.2em)
  [
    *This milestone documents V2; it does not implement it.* Gates must not accept
    "agent claimed done". Validation budgets must scale with suite size.
  ]

  section[8. Limitations]
  [
    Few comparable runs; one app domain; Cursor Auto routing opacity; serial-order confound;
    no billing export; retrospective A telemetry; limited acceptance coverage; post-experiment
    deploy ops; no full ablation; no security certification; no statistical significance.
  ]

  section[9. Documentation index]
  kv-table((
    ([Executive MD], raw("00-executive-findings.md")),
    ([Docs URL], link(data.docs_url)[#data.docs_url]),
    ([Evidence ZIP], raw("autoagents-harness-engineering-research-docs.zip")),
  ))
})
