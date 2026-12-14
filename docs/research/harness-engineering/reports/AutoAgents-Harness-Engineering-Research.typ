// AutoAgents Harness Engineering — AMVARA Investigation Report
// Doc type / theme: same pattern as CMDIP investigation reports
// Data: data.json · Brand helpers: templates/amvara/common.typ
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
      inset: (x: 6pt, y: 5pt),
      fill: (_, row) => if row == 0 { amvara-navy } else if calc.odd(row) { amvara-bg } else { white },
      ..headers.map(h => text(fill: white, weight: "bold", size: 8.5pt)[#h]),
      ..rows.map(r => r.map(c => text(size: 8.5pt)[#c])).flatten(),
    )
  })
}

#let bar(label, val, maxv, unit) = {
  let w = 100% * (val / maxv)
  grid(
    columns: (2.1cm, 1fr, 2.2cm),
    gutter: 0.3em,
    text(size: 8pt, weight: "bold", fill: amvara-navy)[#label],
    box(width: 100%, height: 0.48cm, fill: amvara-bg, radius: 1pt)[
      #box(width: w, height: 100%, fill: amvara-navy, radius: 1pt)
    ],
    align(right, text(size: 8pt)[#unit]),
  )
  v(0.12em)
}

#amvara-page({
  // Header (Investigation Report doc type)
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
  v(10pt)

  callout(
    "Executive result",
    [
      In primary experiment #raw(data.experiment_id), Variant C (Minimal) used
      *#str(data.reductions.C_vs_A_io_pct)%* fewer recorded input+output tokens and
      *#str(data.reductions.C_vs_A_time_pct)%* less end-to-end time than Legacy A.
      Frozen external acceptance scored *#data.acceptance*.
      Token cuts are not confirmed cash savings (billing unavailable).
      AutoAgents V2 is proposed only; *not implemented* in this milestone.
    ],
  )

  section[1. Document control]
  kv-table((
    ([Document type], [#data.doc_type]),
    ([Brand], [AMVARA]),
    ([Experiment], raw(data.experiment_id)),
    ([Baseline commit], raw(data.baseline_commit)),
    ([Lab], link("https://test.ldeluipy.es/A/")[test.ldeluipy.es/A|B|C]),
    ([Full docs], link(data.docs_url)[GitHub docs/research/harness-engineering]),
  ))

  section[2. Motivation]
  [
    Triggered by Lance Martin, _Unhobbling Agent Harnesses_ (Anthropic / claude.dev, Dec 2026).
    Question: does AutoAgents improve Cursor Agent, or does excess orchestration waste time/tokens
    and create false completion signals? Frontier-Claude harness advice does not automatically
    transfer to Cursor Auto (routed models). Verified literature also includes Cemri et al.,
    _Why Do Multi-Agent LLM Systems Fail?_ (arXiv:2503.13657). Unverified titles from planning
    notes were not cited.
  ]

  section[3. Architectures under test]
  [
    Complete harness comparison on TaskFlow (12 progressive FEATs; FastAPI + React + SQLite),
    isolated lab trees A/B/C.
  ]
  v(0.25em)
  data-table(
    ([ID], [Variant], [Design]),
    (
      ([*A*], [Legacy], [Stock fragmented sessions (coder / handoff / tester / closing / committer)]),
      ([*B*], [Persistent + Tester], [One coder session per FEAT + independent AI tester + deterministic admin]),
      ([*C*], [Minimal], [One session per FEAT; self-test; deterministic validation; no mandatory AI tester]),
    ),
    (0.7fr, 1.4fr, 2.2fr),
  )

  section[4. Quantitative results (verified)]
  [
    Times from `SERIAL_STATE`. B/C tokens from collector invocations (match stream windows).
    *A tokens recovered from stream files* in the A window (collector had 0 A invocation rows;
    not treated as zero). Cache counters reported separately; not merged into IO totals.
  ]
  v(0.25em)
  data-table(
    ([Metric], [A], [B], [C]),
    (
      ([End-to-end time], data.metrics.A.e2e, data.metrics.B.e2e, data.metrics.C.e2e),
      ([Invocations], str(data.metrics.A.inv), str(data.metrics.B.inv), str(data.metrics.C.inv)),
      ([Input tokens], [2,423,600], [1,822,088], [1,019,792]),
      ([Output tokens], [344,562], [193,705], [133,648]),
      ([Input + output], [2,768,162], [2,015,793], [1,153,440]),
      ([Cache read], [19,441,664], [11,284,096], [8,190,720]),
      ([Reasoning], [54,675], [42,909], [3,499]),
      ([Harness FEAT pass], data.metrics.A.feat, data.metrics.B.feat, data.metrics.C.feat),
    ),
    (2.3fr, 1fr, 1fr, 1fr),
  )

  v(0.45em)
  align(center)[
    #text(size: 10.5pt, weight: "bold", fill: amvara-navy)[
      C vs A: #str(data.reductions.C_vs_A_io_pct)% lower IO tokens · #str(data.reductions.C_vs_A_time_pct)% lower time
    ]
  ]
  text(size: 8pt, fill: amvara-gray)[
    B vs A: −#str(data.reductions.B_vs_A_io_pct)% IO tokens, −#str(data.reductions.B_vs_A_time_pct)% time.
  ]

  v(0.5em)
  text(weight: "bold", size: 9pt, fill: amvara-navy)[Recorded input + output tokens]
  v(0.2em)
  bar("A Legacy", 2768162, 2768162, "2.77M")
  bar("B Persist", 2015793, 2768162, "2.02M")
  bar("C Minimal", 1153440, 2768162, "1.15M")
  v(0.25em)
  text(weight: "bold", size: 9pt, fill: amvara-navy)[End-to-end time]
  v(0.15em)
  bar("A Legacy", 5651, 5651, "1h34m")
  bar("B Persist", 3963, 5651, "1h06m")
  bar("C Minimal", 2580, 5651, "43m")

  pagebreak()

  section[5. Quality findings]
  list(
    [Harness FEAT pass (A 4/12, B 9/12, C 7/12) did not match functional ranking: acceptance #data.acceptance.],
    [Fixed 60s pytest timeout biased late FEATs. Audit suite durations ~43s (A, 72 tests), ~97s (B, 61), ~157s (C, 91). Official logs show TimeoutExpired especially for C FEAT-008..012.],
    [Independent AI verification (B) is not justified as unconditional from available evidence; C was competitive on acceptance with lower cost.],
    [Shared CSV acceptance fixture defect hit all variants. Post-experiment manual deploy fixes (restarts, migrations, frontend rebuild, SPA routing, admin seed) are ops, not agent credit.],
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
    (2.1fr, 1.3fr, 1.8fr),
  )

  section[7. Proposed AutoAgents V2 (recommendation only)]
  [
    *Adaptive Persistent Harness:* one persistent primary session per FEAT; deterministic lifecycle;
    evidence-based quality gates; conditional independent review.
  ]
  v(0.2em)
  data-table(
    ([Mode], [Basis]),
    (
      ([STANDARD], [From C: persistent session + deterministic gates]),
      ([REVIEW], [From B: persistent coder + independent reviewer on deterministic triggers]),
      ([LEGACY], [Keep fragmented loop for compatibility and future benchmarks]),
    ),
    (1fr, 2.2fr),
  )
  v(0.25em)
  [
    Gates must not accept "agent claimed done". Validation timeouts must scale with suite size.
    Observability is first-class. *This milestone documents V2; it does not implement it.*
  ]

  section[8. Limitations]
  [
    Few comparable runs; one app domain; Cursor Auto routing opacity; serial-order confound;
    no billing export; retrospective A telemetry; limited acceptance coverage; post-experiment
    manual deploy ops; no full ablation; no security certification; no statistical significance.
  ]

  section[9. Full documentation (source of truth)]
  [
    This PDF is the executive Investigation Report. Complete research documentation:
  ]
  v(0.2em)
  kv-table((
    ([Docs URL], link(data.docs_url)[#data.docs_url]),
    ([Branch], raw(data.docs_branch)),
    ([Path], raw("docs/research/harness-engineering/")),
    ([Evidence ZIP], raw("autoagents-harness-engineering-research-docs.zip (ticket attachment)")),
  ))
})
