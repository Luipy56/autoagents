// Informe claro AMVARA — AutoAgents Harness Engineering
// Castellano conciso. Sin em dash. data.json = hechos.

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
      #text(size: 15pt, weight: "bold", fill: amvara-navy)[Informe de investigación]
      #v(3pt)
      #text(size: 9.5pt, fill: amvara-gray)[AutoAgents: ¿el arnés ayuda o solo gasta?]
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
        align(horizon)[#text(size: 8pt, fill: amvara-gray)[Fecha: #data.date]],
        align(horizon)[#text(size: 8pt, fill: amvara-gray)[Ticket: \##data.ticket]],
      )
    ],
  )
  v(8pt)
  line(length: 100%, stroke: 2.5pt + amvara-red)
  v(8pt)

  callout(
    "Resumen",
    [
      Simplificar el arnés bajó los tokens un *#str(data.reductions.C_vs_A_io_pct)%* y el tiempo un
      *#str(data.reductions.C_vs_A_time_pct)%*, *sin bajar* la aceptación funcional (9/10).
      Conviene un arnés minimalista con sesión persistente, tests automáticos obligatorios,
      y revisión AI independiente *solo cuando haga falta*.
    ],
  )

  section[1. Origen y motivación]
  [
    AutoAgents es el director de orquesta alrededor de Cursor (varios agentes: programar, probar,
    cerrar…). Tras el artículo _Unhobbling Agent Harnesses_ (dic 2026) preguntamos: ¿ese montaje
    mejora el software, o gasta tiempo/tokens y a veces marca OK de más?
  ]
  v(0.25em)
  [
    En `test.ldeluipy.es` construimos *la misma* app TaskFlow *tres veces*, con el *mismo*
    Cursor Auto y los *mismos* FEATs. Solo cambió cómo AutoAgents organiza a los agentes: A, B y C.
  ]

  section[2. Qué es A, B y C]
  data-table(
    ([], [A Legacy], [B Coder + tester], [C Minimal]),
    (
      ([Idea], [Muchos especialistas; sesión nueva cada vez], [Un coder que continúa + AI que solo prueba], [Un solo AI de punta a punta]),
      ([Sesiones], [Muchas y cortas], [1 larga de coder + tester], [1 larga solamente]),
      ([Tester AI], [Sí, siempre], [Sí, siempre], [No obligatorio]),
      ([Admin], [Bastante vía agentes], [Más scripts del arnés], [Scripts + validación automática]),
    ),
    (0.9fr, 1.3fr, 1.4fr, 1.4fr),
  )
  text(size: 8pt, fill: amvara-gray)[
    Truco: A = equipo fragmentado · B = programador fijo + revisor · C = un agente + reglas del arnés.
  ]

  section[3. Resultados]
  data-table(
    ([Métrica], [A], [B], [C]),
    (
      ([Tokens entrada+salida], [2.768.162], [2.015.793], [1.153.440]),
      ([Tiempo total], [94,2 min], [66,1 min], [43,0 min]),
      ([Sesiones únicas], [36], [25], [12]),
      ([Tests backend OK], [72], [61], [91]),
      ([Aceptación externa], [9/10], [9/10], [9/10]),
    ),
    (1.8fr, 1fr, 1fr, 1fr),
  )
  v(0.2em)
  [
    *C vs A:* −58,3% tokens · −54,3% tiempo · −66,7% sesiones · misma aceptación.
    *B vs C:* B gastó ~74,8% más tokens y ~53,6% más tiempo *sin* mejorar el 9/10.
  ]
  v(0.25em)
  align(center)[#image("executive-abc-bars.png", width: 78%)]

  pagebreak()

  callout(
    "Falso fracaso de C",
    [
      Varios FEATs finales de C fallaron en el arnés por un *timeout fijo de 60 s* en pytest.
      La suite de C (~91 tests) tarda ~157 s. No era “C no aguanta la complejidad”: el cronómetro
      era demasiado corto.
    ],
  )

  section[4. Calidad de código (orientativo)]
  [
    No inventamos una “nota de calidad”. Separar conteos y opiniones:
  ]
  v(0.2em)
  align(center)[#image("executive-code-quality.png", width: 95%)]
  v(0.2em)
  list(
    [A: a veces mejor seguridad/UX a ojo; `App.tsx` monolítico (~2039 líneas).],
    [B: más compacto y modular; sin suite frontend en el paquete auditado.],
    [C: modular + más tests backend; sin revisor AI independiente.],
  )
  [
    Más orquestación AI *no* demostró mejor calidad de forma clara.
  ]

  section[5. Recomendación V2]
  [
    Por defecto, estilo *C* (sesión persistente + puertas automáticas). Revisión AI estilo *B*
    solo con riesgo justificado. Mantener Legacy (A) por compatibilidad. Principio:
    *orquesta la ejecución, no la inteligencia.* V2 *no* está desplegado en producción.
  ]

  section[6. Límites]
  [
    Evidencia TaskFlow, no ley universal. Mismo 9/10 ≠ misma seguridad. Menos tokens ≠ euros
    (sin billing). La revisión AI no es inútil; solo no hace falta siempre.
  ]

  section[7. Dónde está el detalle]
  kv-table((
    ([Resumen claro], raw("docs/.../00-RESUMEN-CLARO.md")),
    ([README], raw("docs/research/harness-engineering/README.md")),
    ([Plan V2 fase 1], raw("docs/.../v2-phase1/")),
    ([GitHub], link(data.docs_url)[rama docs/harness-engineering-research]),
  ))
})
