# Research background and motivation

> **Read first:** [00-executive-findings.md](00-executive-findings.md) (and the README executive block). This chapter is motivation and research questions only.

## Origin

The investigation was initiated after Lance Martin's engineering article **Unhobbling Agent Harnesses** (Anthropic / claude.dev, December 2026). The article argues that harness structure that patched older model weaknesses can become cost without benefit as models improve, and that teams should remove obsolete verification rituals, redundant reviews, and over-prescriptive workflows.

AutoAgents is a multi-role, queue-driven coding harness around Cursor Agent. The central research question was:

> Does AutoAgents improve Cursor Agent outcomes, or does excess orchestration constrain the model, waste tokens/time, and produce misleading success signals?

## Original research questions

1. Are we wasting execution time?
2. Are we consuming unnecessary tokens (and therefore money)?
3. Does additional orchestration produce better software?
4. Does independent AI verification justify its overhead?
5. Do conclusions obtained with frontier Claude-class models apply to **Cursor Auto** (router / unknown underlying model)?
6. Should sessions be fragmented by FEAT state?
7. Should a session persist for the full FEAT lifecycle?
8. What belongs to the LLM versus deterministic software?

## Why Cursor Auto is not a frontier-Claude proxy

Published harness guidance is often measured on named frontier models with stable behavior. Cursor Auto routes among models; the effective model identity is not always exposed. Token pricing, tool-use style, and self-check behavior can differ. Therefore empirical results for Claude Opus-class agents **must not** be treated as automatic proof for AutoAgents-on-Cursor-Auto. This study measures AutoAgents against Cursor Auto in a controlled lab.

## Methodological stance

We compare **complete harness architectures** (A/B/C), not single-variable ablations. Failed experiments are retained as scientific evidence. We distinguish measured, recovered, derived, and unavailable quantities. We do not present token reductions as confirmed billing savings.
