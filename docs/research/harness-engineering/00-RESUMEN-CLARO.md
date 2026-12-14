# Resumen claro (empieza aquí)

Este texto es la versión fácil de leer. Los números están comprobados con el experimento `taskflow-serial-20261214T104301Z`.

## 1. Motivación

AutoAgents mete varios agentes de Cursor en un bucle (programar, probar, cerrar…).  
Pregunta: ¿ese montaje mejora el resultado, o solo encarece y a veces miente con “FEAT OK”?

## 2. Origen del experimento

Leímos *Unhobbling Agent Harnesses* (dic 2026): demasiada orquestación puede sobrar cuando el modelo ya es capaz.  
Montamos un laboratorio en `test.ldeluipy.es` y construimos la misma app TaskFlow tres veces (A/B/C), cambiando solo el arnés.

## 3. Diferencias A / B / C

| | A Legacy | B Persistente + tester | C Minimal |
|---|---|---|---|
| Equipo | Muchos roles, sesión nueva cada vez | Un coder que continúa + un AI que solo prueba | Un solo AI de principio a fin |
| Tester AI | Sí, siempre | Sí, siempre | No obligatorio |
| Admin (colas, reinicios…) | Bastante vía agentes | Más scripts del arnés | Más scripts + validación automática |

## 4. Resultados

C gastó **58,3%** menos tokens y **54,3%** menos tiempo que A, con la **misma** aceptación externa **9/10**.  
B quedó entre medias en coste y no mejoró el 9/10 respecto a C (sí costó ~75% más tokens y ~54% más tiempo que C).

Falso negativo en C: timeout de tests a 60 s, no “el agente no pudo con la complejidad”.

## 5. Decisión

Ir hacia V2 minimalista (como C), con revisión AI solo cuando justifique el riesgo. No desplegar V2 a producción hasta tener el plan y más pruebas controladas.
