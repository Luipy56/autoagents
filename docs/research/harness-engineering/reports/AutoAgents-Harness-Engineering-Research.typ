// AutoAgents Harness Engineering research report (Luipy brand)
// Data: data.json · Layout: templates/luipy/common.typ helpers
// No em dash (U+2014). Inside [...], function calls need #.

#import "../../templates/luipy/common.typ": *

#let data = json("data.json")

#luipy-page({
  luipy-header(
    data.title,
    subtitle: data.subtitle,
    meta: [REF · #data.doc_id · #data.date · Redmine \##data.ticket],
    badge: [Research],
  )

  block(
    width: 100%,
    fill: luipy-bg,
    stroke: (left: 3pt + luipy-black),
    inset: (x: 10pt, y: 8pt),
    {
      text(weight: "bold", size: 9.5pt)[Executive result]
      v(3pt)
      text(size: 9.5pt)[
        In primary experiment #raw(data.experiment_id), Variant C (Minimal) used
        *#str(data.reductions.C_vs_A_io_pct)%* fewer recorded input+output tokens and
        *#str(data.reductions.C_vs_A_time_pct)%* less end-to-end time than Legacy A.
        Frozen external acceptance scored *#data.acceptance*.
        Token cuts are not confirmed cash savings (billing unavailable).
        AutoAgents V2 is proposed only; *not implemented* in this milestone.
      ]
    },
  )

  section-title[1. Motivation]
  [
    Triggered by Lance Martin, _Unhobbling Agent Harnesses_ (Anthropic / claude.dev, Dec 2026).
    Question: does AutoAgents improve Cursor Agent, or does excess orchestration waste time/tokens
    and create false completion signals? Frontier-Claude harness advice does not automatically
    transfer to Cursor Auto (routed models). Verified literature also includes Cemri et al.,
    _Why Do Multi-Agent LLM Systems Fail?_ (arXiv:2503.13657). Unverified titles from planning
    notes were not cited.
  ]

  section-title[2. Architectures under test]
  [
    Complete harness comparison on TaskFlow (12 progressive FEATs; FastAPI + React + SQLite),
    isolated lab trees A/B/C. Baseline AutoAgents commit: #raw(data.baseline_commit).
  ]
  v(0.3em)
  table(
    columns: (0.7fr, 1.4fr, 2.2fr),
    stroke: 0.45pt + luipy-line,
    inset: 5.5pt,
    fill: (_, row) => if row == 0 { luipy-black } else if calc.odd(row) { luipy-bg } else { white },
    text(fill: white, weight: "bold", size: 8.5pt)[ID],
    text(fill: white, weight: "bold", size: 8.5pt)[Variant],
    text(fill: white, weight: "bold", size: 8.5pt)[Design],
    text(size: 8.5pt)[*A*], text(size: 8.5pt)[Legacy], text(size: 8.5pt)[Stock fragmented sessions (coder / handoff / tester / closing / committer)],
    text(size: 8.5pt)[*B*], text(size: 8.5pt)[Persistent + Tester], text(size: 8.5pt)[One coder session per FEAT + independent AI tester + deterministic admin],
    text(size: 8.5pt)[*C*], text(size: 8.5pt)[Minimal], text(size: 8.5pt)[One session per FEAT; self-test; deterministic validation; no mandatory AI tester],
  )

  section-title[3. Quantitative results (verified)]
  [
    Times from `SERIAL_STATE`. B/C tokens from collector invocations (match stream windows).
    *A tokens recovered from stream files* in the A window (collector had 0 A invocation rows;
    not treated as zero). Cache counters reported separately; not merged into IO totals.
  ]
  v(0.25em)
  table(
    columns: (2.3fr, 1fr, 1fr, 1fr),
    stroke: 0.45pt + luipy-line,
    inset: 4.8pt,
    fill: (_, row) => if row == 0 { luipy-black } else if calc.odd(row) { luipy-bg } else { white },
    text(fill: white, weight: "bold", size: 8pt)[Metric],
    text(fill: white, weight: "bold", size: 8pt)[A],
    text(fill: white, weight: "bold", size: 8pt)[B],
    text(fill: white, weight: "bold", size: 8pt)[C],
    ..(
      ([End-to-end time], data.metrics.A.e2e, data.metrics.B.e2e, data.metrics.C.e2e),
      ([Invocations], str(data.metrics.A.inv), str(data.metrics.B.inv), str(data.metrics.C.inv)),
      ([Input tokens], "2,423,600", "1,822,088", "1,019,792"),
      ([Output tokens], "344,562", "193,705", "133,648"),
      ([Input + output], "2,768,162", "2,015,793", "1,153,440"),
      ([Cache read], "19,441,664", "11,284,096", "8,190,720"),
      ([Reasoning], "54,675", "42,909", "3,499"),
      ([Harness FEAT pass], data.metrics.A.feat, data.metrics.B.feat, data.metrics.C.feat),
    ).map(r => r.map(c => text(size: 8pt)[#c])).flatten(),
  )

  v(0.45em)
  align(center)[
    #text(size: 10.5pt, weight: "bold")[
      C vs A: #str(data.reductions.C_vs_A_io_pct)% lower IO tokens · #str(data.reductions.C_vs_A_time_pct)% lower time
    ]
  ]
  text(size: 8pt, fill: luipy-muted)[
    B vs A: −#str(data.reductions.B_vs_A_io_pct)% IO tokens, −#str(data.reductions.B_vs_A_time_pct)% time.
  ]

  // Simple bars (IO tokens)
  v(0.5em)
  text(weight: "bold", size: 9pt)[Recorded input + output tokens]
  v(0.2em)
  let bar(label, val, maxv, unit) = {
    let w = 100% * (val / maxv)
    grid(
      columns: (2.1cm, 1fr, 2.2cm),
      gutter: 0.3em,
      text(size: 8pt, weight: "bold")[#label],
      box(width: 100%, height: 0.48cm, fill: luipy-bg, radius: 1pt)[
        #box(width: w, height: 100%, fill: luipy-black, radius: 1pt)
      ],
      align(right, text(size: 8pt)[#unit]),
    )
    v(0.12em)
  }
  bar("A Legacy", 2768162, 2768162, "2.77M")
  bar("B Persist", 2015793, 2768162, "2.02M")
  bar("C Minimal", 1153440, 2768162, "1.15M")
  v(0.25em)
  text(weight: "bold", size: 9pt)[End-to-end time]
  v(0.15em)
  bar("A Legacy", 5651, 5651, "1h34m")
  bar("B Persist", 3963, 5651, "1h06m")
  bar("C Minimal", 2580, 5651, "43m")

  pagebreak()

  section-title[4. Quality findings]
  list(
    [Harness FEAT pass (A 4/12, B 9/12, C 7/12) did not match functional ranking: acceptance #data.acceptance.],
    [Fixed 60s pytest timeout biased late FEATs. Audit suite durations ~43s (A, 72 tests), ~97s (B, 61), ~157s (C, 91). Official logs show TimeoutExpired especially for C FEAT-008..012.],
    [Independent AI verification (B) is not justified as unconditional from available evidence; C was competitive on acceptance with lower cost.],
    [Shared CSV acceptance fixture defect hit all variants. Post-experiment manual deploy fixes (restarts, migrations, frontend rebuild, SPA routing, admin seed) are ops, not agent credit.],
  )

  section-title[5. Hypotheses]
  table(
    columns: (2.1fr, 1.3fr, 1.8fr),
    stroke: 0.45pt + luipy-line,
    inset: 5pt,
    fill: (_, row) => if row == 0 { luipy-black } else if calc.odd(row) { luipy-bg } else { white },
    text(fill: white, weight: "bold", size: 8pt)[Hypothesis],
    text(fill: white, weight: "bold", size: 8pt)[Assessment],
    text(fill: white, weight: "bold", size: 8pt)[Note],
    ..(
      ([Legacy adds overhead], [Supported (efficiency)], [A slowest / most IO]),
      ([Persistent sessions help], [Tentatively supported], [B/C better efficiency]),
      ([Independent AI verify always], [Not mandatory], [Acceptance parity]),
      ([Minimal fails with complexity], [Challenged], [Timeout explanation]),
      ([More sessions ⇒ better software], [Not supported], [A most sessions]),
    ).map(r => r.map(c => text(size: 8pt)[#c])).flatten(),
  )

  section-title[6. Proposed AutoAgents V2 (recommendation only)]
  [
    *Adaptive Persistent Harness:* one persistent primary session per FEAT; deterministic lifecycle;
    evidence-based quality gates; conditional independent review.
  ]
  v(0.2em)
  table(
    columns: (1fr, 2.2fr),
    stroke: 0.45pt + luipy-line,
    inset: 5.5pt,
    fill: (_, row) => if calc.even(row) { luipy-bg } else { white },
    text(weight: "bold", size: 8.5pt)[STANDARD], text(size: 8.5pt)[From C: persistent session + deterministic gates],
    text(weight: "bold", size: 8.5pt)[REVIEW], text(size: 8.5pt)[From B: persistent coder + independent reviewer on deterministic triggers],
    text(weight: "bold", size: 8.5pt)[LEGACY], text(size: 8.5pt)[Keep fragmented loop for compatibility and future benchmarks],
  )
  v(0.25em)
  [
    Gates must not accept "agent claimed done". Validation timeouts must scale with suite size.
    Observability is first-class. *This milestone documents V2; it does not implement it.*
  ]

  section-title[7. Limitations]
  [
    Few comparable runs; one app domain; Cursor Auto routing opacity; serial-order confound;
    no billing export; retrospective A telemetry; limited acceptance coverage; post-experiment
    manual deploy ops; no full ablation; no security certification; no statistical significance.
  ]

  section-title[8. Full documentation (source of truth)]
  [
    Complete research documentation lives in GitHub (not only this PDF summary):
  ]
  v(0.2em)
  kv-table((
    ([Docs URL], link(data.docs_url)[#data.docs_url]),
    ([Branch], raw(data.docs_branch)),
    ([Path], raw("docs/research/harness-engineering/")),
    ([Evidence ZIP], raw("autoagents-harness-engineering-research.zip (ticket attachment)")),
    ([Lab], link("https://test.ldeluipy.es/A/")[test.ldeluipy.es/A|B|C]),
  ))
})
