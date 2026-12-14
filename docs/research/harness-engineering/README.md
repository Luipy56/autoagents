# Investigación AutoAgents — qué pasó y qué decidimos

**Ticket:** [Redmine #8571](https://redmine.amvara.de/issues/8571)  
**Lab:** https://test.ldeluipy.es/A/ · /B/ · /C/  
**Estado:** documentación lista · AutoAgents V2 **aún no** implementado en producción

---

## En una frase

Simplificar el arnés de agentes bajó el consumo de tokens un **58,3%** y el tiempo un **54,3%**, **sin bajar** la nota de aceptación funcional (9/10). Conviene un arnés minimalista con sesión persistente, tests deterministas obligatorios, y revisión AI independiente **solo cuando haga falta**.

---

## De dónde sale esto (origen y motivación)

AutoAgents es el “director de orquesta” alrededor de Cursor: reparte el trabajo en varios agentes (programar, probar, cerrar, commit…).

Surge la duda, tras el artículo *Unhobbling Agent Harnesses* (Anthropic / claude.dev, dic 2026):

> ¿Ese arnés ayuda de verdad, o solo gasta tiempo y tokens y a veces marca “OK” cuando no debería?

Para responderlo, en el lab `test.ldeluipy.es` hicimos **la misma app** (TaskFlow) **tres veces**, con el **mismo** Cursor Auto y los **mismos** requisitos (FEATs), cambiando **solo** cómo AutoAgents organiza a los agentes. Eso son las variantes **A, B y C**.

---

## Qué es A, B y C (solo el arnés, no el resultado)

Imagina tres formas de montar un equipo:

| | **A — Legacy (lo de siempre)** | **B — Coder fijo + tester AI** | **C — Minimal** |
|---|---|---|---|
| Idea | Muchos especialistas; cada uno entra, hace su papel y se va | Un programador que **sigue** en la misma conversación; otro AI solo revisa/prueba | **Un solo** AI que programa, se auto-prueba y corrige |
| Sesiones Cursor | Muchas sesiones **nuevas** por FEAT | 1 sesión larga de coder + sesiones del tester | 1 sesión larga solamente |
| Quién prueba (AI) | Tester independiente (siempre) | Tester independiente (siempre) | No hay tester AI obligatorio (el mismo agente se revisa) |
| Cierre / commit | También van agentes AI | Eso lo hace más el script / arnés | Igual: más script / arnés |
| En el lab | `harness_a` / `agent-loop` clásico | `harness_b` | `harness_c` |

**Truco para acordarte:**  
A = equipo fragmentado · B = programador fijo + revisor AI · C = un solo agente + reglas automáticas del arnés.

La app (FastAPI + React + SQLite) y la lista de FEATs eran las mismas. No comparamos “tres productos distintos”; comparamos **tres formas de orquestar**.

---

## Resultados (lo que importa)

Experimento principal: `taskflow-serial-20261214T104301Z`.

| | A | B | C |
|---|---:|---:|---:|
| Tokens (entrada+salida) | 2.768.162 | 2.015.793 | **1.153.440** |
| Tiempo total | 94,2 min | 66,1 min | **43,0 min** |
| Sesiones únicas | 36 | 25 | **12** |
| Tests backend que pasaron | 72 | 61 | 91 |
| Aceptación externa (suite fija) | 9/10 | 9/10 | 9/10 |

**C frente a A:** −58,3% tokens · −54,3% tiempo · −66,7% sesiones · **misma** aceptación 9/10.

![Gráfico eficiencia A/B/C](diagrams/executive-abc-bars.png)

### Hallazgo importante (el “falso fracaso” de C)

Al final del run, el arnés marcó varios FEATs de C como fallidos.  
La causa real fue un **timeout fijo de 60 s** en pytest: la suite de C (~91 tests) tarda ~157 s. El arnés confundió “el test tardó demasiado” con “el agente lo hizo mal”.

### Calidad de código (orientativo, no es una nota mágica)

![Gráfico calidad](diagrams/executive-code-quality.png)

- **A:** a veces mejor seguridad/UX vistas a ojo, pero un `App.tsx` enorme (~2039 líneas).  
- **B:** código más compacto y modular; en el paquete auditado **no** había suite de tests frontend.  
- **C:** buena modularidad y la suite backend más grande, **sin** revisor AI independiente.

**Conclusión de calidad:** más orquestación AI **no** demostró mejor calidad de forma clara. C compitió bien gastando mucho menos.

---

## Qué recomendamos (AutoAgents V2)

1. Por defecto: estilo **C** (sesión persistente + puertas de test automáticas).  
2. Revisión AI independiente: estilo **B**, **solo** si el riesgo lo pide (auth, fallos repetidos, etc.).  
3. Mantener el modo **A/Legacy** por compatibilidad y para seguir midiendo.

Principio: **orquesta la ejecución, no la inteligencia.**

Detalle del plan V2 (fase 1, sin desplegar): [v2-phase1/](v2-phase1/).

---

## Matizaciones (para no vender humo)

- Esto es evidencia en TaskFlow, no una ley universal.  
- 9/10 iguales ≠ “las tres apps son igual de seguras”.  
- Menos tokens ≠ euros ahorrados (no teníamos factura de billing).  
- La revisión AI independiente **no** es inútil; solo no hace falta **siempre**.

---

## Índice (detalle técnico, en inglés)

Si hace falta profundizar: [00-executive-findings.md](00-executive-findings.md) y capítulos 01–15.  
Informe PDF AMVARA: [reports/AutoAgents-Harness-Engineering-Research.pdf](reports/AutoAgents-Harness-Engineering-Research.pdf).
