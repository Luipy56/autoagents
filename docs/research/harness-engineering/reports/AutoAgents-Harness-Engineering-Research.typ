// AMVARA Investigation Report — AutoAgents Harness Engineering
// Clear plain English. No em dash. Facts in data.json.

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
      inset: (x: 5.5pt, y: 4.5pt),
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
      #text(size: 15pt, weight: "bold", fill: amvara-navy)[Investigation Report]
      #v(3pt)
      #text(size: 9.5pt, fill: amvara-gray)[AutoAgents: does the harness help, or only spend?]
      #v(2pt)
      #text(size: 8.5pt, fill: amvara-gray)[AMVARA CONSULTING S.L. · Systems & Software]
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

  callout(
    "Takeaway",
    [
      Simplifying the harness cut tokens by *#str(data.reductions.C_vs_A_io_pct)%* and time by
      *#str(data.reductions.C_vs_A_time_pct)%*, *without lowering* functional acceptance (9/10).
      Prefer a minimalist harness: persistent session, mandatory automatic tests, and independent
      AI review *only when justified*.
    ],
  )

  section[1. Main idea]
  [
    Two goals together:
  ]
  enum(
    [Take the recommendations from _Unhobbling Agent Harnesses_ (Dec 2026): less useless orchestration; keep real deterministic checks.],
    [Measure how *session count* changes cost and quality on the *same* TaskFlow job.],
  )
  v(0.2em)
  data-table(
    ([Session strategy], [Variant], [Plain words]),
    (
      ([Many sessions per FEAT], [A], [New chat per role: coder, handoff, tester, closer…]),
      ([~1 primary session per FEAT], [B], [Sticky coder chat + separate AI tester chats]),
      ([1 session per FEAT], [C], [One chat: code + self-check + fix]),
    ),
    (1.4fr, 0.55fr, 2.2fr),
  )
  text(size: 8pt, fill: amvara-gray)[
    Not tested: one session for the *entire project* (all FEATs). Minimal = one session *per FEAT*.
  ]

  section[2. Origin]
  [
    AutoAgents orchestrates several Cursor agents. The paper says heavy rituals can waste money.
    On Cursor Auto we asked: if we follow that idea *and* change sessions (many vs one per FEAT),
    what happens to tokens, time, and acceptance? Lab: `test.ldeluipy.es`.
  ]

  section[3. A / B / C (harness)]
  data-table(
    ([], [A Legacy], [B Coder + tester], [C Minimal]),
    (
      ([Sessions], [Many per FEAT], [1 sticky coder/FEAT + tester], [1 session/FEAT]),
      ([AI tester], [Always], [Always], [Not mandatory]),
      ([Admin], [Often via agents], [More scripts], [Scripts + auto gates]),
    ),
    (0.9fr, 1.3fr, 1.5fr, 1.3fr),
  )
  text(size: 8pt, fill: amvara-gray)[
    Memory aid: A = many chats/FEAT · B = one coder chat/FEAT + reviewer · C = one chat/FEAT.
  ]

  section[4. Results]
  data-table(
    ([Metric], [A], [B], [C]),
    (
      ([Tokens in+out], [2,768,162], [2,015,793], [1,153,440]),
      ([Total time], [94.2 min], [66.1 min], [43.0 min]),
      ([Unique sessions], [36], [25], [12]),
      ([Backend tests OK], [72], [61], [91]),
      ([External acceptance], [9/10], [9/10], [9/10]),
    ),
    (1.8fr, 1fr, 1fr, 1fr),
  )
  v(0.2em)
  [
    *C vs A:* −58.3% tokens · −54.3% time · −66.7% sessions · same acceptance.
    *B vs C:* B used ~74.8% more tokens and ~53.6% more time *without* beating 9/10.
  ]
  v(0.25em)
  align(center)[#image("executive-abc-bars.png", width: 78%)]

  pagebreak()

  callout(
    "C’s fake failures",
    [
      Several late C FEATs failed in the harness because of a *fixed 60s pytest timeout*.
      C’s suite (~91 tests) needs ~157s. That was not “C cannot handle complexity” — the clock
      was too short.
    ],
  )

  section[5. Code quality (rough)]
  [
    We do not invent a single “quality score”. Counts and judgments stay separate:
  ]
  v(0.2em)
  align(center)[#image("executive-code-quality.png", width: 95%)]
  v(0.2em)
  list(
    [A: sometimes stronger observed security/UX; monolithic `App.tsx` (~2039 lines).],
    [B: more compact and modular; no frontend test suite in the audited package.],
    [C: modular + largest backend suite; no independent AI reviewer.],
  )
  [
    Extra AI orchestration did *not* clearly buy better code quality.
  ]

  section[6. V2 recommendation]
  [
    Default to style *C* (persistent session + automatic gates). Use AI review style *B* only
    when risk justifies it. Keep Legacy (*A*) for compatibility. Principle:
    *orchestrate execution, not intelligence.* V2 is *not* in production.
  ]

  section[7. Limits]
  [
    TaskFlow evidence only. Same 9/10 ≠ same security. Fewer tokens ≠ cash (no billing).
    AI review is not useless — it just should not always be on.
  ]

  section[8. Where to read more]
  kv-table((
    ([Clear summary], raw("00-CLEAR-SUMMARY.md")),
    ([README], raw("docs/research/harness-engineering/README.md")),
    ([V2 Phase 1 plan], raw("docs/.../v2-phase1/")),
    ([GitHub], link(data.docs_url)[branch docs/harness-engineering-research]),
  ))
})
