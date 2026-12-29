# Plan Outline

This activity finishes SPAN version 1 by coordinating seven sibling activities, one per layer. Each sibling audits the existing code, fills the gaps, and proves its layer with its own tests. The layers stack from repo infrastructure up through the frontend, the IR, the analysis engine, the context methods, and the three interprocedural approaches. Every sibling must pass a strong test suite with good coverage. The first sibling also builds a dev suite (2-3 medium SPEC programs plus the unit tests) that drives the others. The final check runs two analysis pairs on all three approaches over a full benchmark suite, chosen with you at that stage, and writes one comparison table.

- Foundation (details: `agent-activity.md` M1)
  - M1: clean repo, one container environment, clear test tiers, goto scripts, driver structure, and the dev suite (2-3 medium SPEC programs plus unit tests) — parts: repo root, scripts, test dirs, `span/cmd/span`; tests: integration, unit, e2e
- Frontend and IR, in parallel after M1 (details: M2-M3)
  - M2: cross-TU `slang` emits one TU for a project — parts: `slang`, loader; tests: integration
  - M3: reviewed SPIR, regex-parseable textual dump, `span as`, `span dis` — parts: `span/pkg/spir`, driver; tests: unit, integration
- Analysis stack, in sequence (details: M4-M6)
  - M4: core engine and four analyses (Points-to, Liveness, Interval, Reaching Definitions) — parts: `span/pkg/analysis`, `span/pkg/clients`; tests: unit, integration
  - M5: call strings and value-context on all four analyses — parts: `span/pkg/analysis`; tests: unit
  - M6: SPAN, Lerner, and cascading approaches — parts: `span/pkg/analysis`, driver; tests: integration
- Final check (details: M7)
  - M7: decide the full suite, setup, and result criteria with the user, then produce the comparison table — parts: scripts, driver; e2e: `bench-v1-compare`
- Decisions: siblings are split by layer, not by task item, and are created in waves so each design uses real results. The parent writes no product code. Builds and tests run in the dev container only. Each sibling records its own coverage target and must meet it. Day-to-day work uses the dev suite; the full suite runs only for the final comparison.
- More: `agent-activity.md` `# Current Plan`
