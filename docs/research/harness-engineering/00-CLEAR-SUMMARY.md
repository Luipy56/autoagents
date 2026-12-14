# Clear summary (start here)

Plain English. Numbers checked against experiment `taskflow-serial-20261214T104301Z`.

## 1. Motivation

AutoAgents runs several Cursor agents in a loop (code, test, close…).  
Question: does that setup improve the product, or does it mostly cost time/tokens and sometimes lie with “FEAT OK”?

## 2. Origin

We read *Unhobbling Agent Harnesses* (Dec 2026): too much orchestration can be waste when the model is already capable.  
We set up a lab on `test.ldeluipy.es` and built the same TaskFlow app three times (A/B/C), changing only the harness.

## 3. A / B / C differences

| | A Legacy | B Sticky coder + tester | C Minimal |
|---|---|---|---|
| Team | Many roles, new session each time | One coder that continues + AI that only tests | One AI end-to-end |
| AI tester | Yes, always | Yes, always | Not mandatory |
| Admin (queues, restarts…) | Often via agents | More harness scripts | More scripts + automatic validation |

## 4. Results

**C** used **58.3%** fewer tokens and **54.3%** less time than **A**, with the **same** external acceptance **9/10**.  
**B** sat in the middle on cost and did **not** beat C on 9/10 (it used ~75% more tokens and ~54% more time than C).

C’s late “failures” were mostly a **60s test timeout**, not “C can’t handle complexity.”

## 5. Decision

Move toward a V2 minimalist harness (like C), with AI review only when risk justifies it. Do not ship V2 to production until the plan and controlled experiments say so.
