# Literature review

Sources were independently checked before citation. Types: engineering article, preprint, peer-reviewed (when applicable). Our TaskFlow results are **empirical engineering evidence**, not a peer-reviewed replication of these papers.

## Primary motivation

| Work | Type | Access | Relevance |
|------|------|--------|-----------|
| Lance Martin, *Unhobbling Agent Harnesses*, Anthropic / claude.dev, Dec 2026 | Engineering article | https://claude.dev/blog/unhobbling-agent-harnesses/ | Remove obsolete harness structure; verification rituals can raise cost without quality gains on stronger models. |

Caveat (third-party commentary): some write-ups note the public demos are Claude-centric and may not generalize to smaller / routed models (e.g. Jasper Haynes summary).

## Multi-agent failure taxonomy

| Work | Type | Access | Relevance |
|------|------|--------|-----------|
| Cemri et al., *Why Do Multi-Agent LLM Systems Fail?*, arXiv:2503.13657 (2025; HTML update 2025-10) | Preprint | https://arxiv.org/abs/2503.13657 | MAST taxonomy: system design, inter-agent misalignment, weak verification. Supports treating "agent said done" as insufficient. |

## Other titles named in the brief

The following titles appeared in internal planning notes. **Verification status for this documentation pack:**

| Title (as named in brief) | Status in this pack |
|---------------------------|---------------------|
| An Empirical Study of Harness Design for Coding Agents | Not independently located with matching stable bibliographic record during this pass; **not cited as a verified source**. |
| Beyond the Model: Demystifying Harness Effects in Software Engineering Agents | Not independently verified here; **not cited**. |
| Rethinking Verification in Agent Harnesses | Not independently verified here; **not cited**. |
| The Complexity Trap | Ambiguous title without author/year; **not cited**. |
| LLMs Get Lost in Multi-Turn Conversation | Commonly discussed multi-turn degradation theme; specific paper match not locked for this pack; treat as background motivation only, **not a formal citation**. |

If later verification confirms these works, add them to [references.md](references.md) with authors, dates, and URLs.

## Synthesis for AutoAgents

Literature and industry practice suggest: (1) more agents and more sessions are not automatically better; (2) verification quality matters more than ritual; (3) orchestration can encode stale assumptions. Our experiment tests these ideas under Cursor Auto with a progressive full-stack application (TaskFlow), not toy single-file tasks.
