# Plan Outline

This activity builds the analysis engine that sits on SPIR so that the interprocedural work can start on it. It gives SPAN one general analysis interface, defined so that single analyses and the compound approaches (SPAN, Lerner, cascading) share it. It adds a fast intra engine with compact data-flow values, and a clean call-site scheme: split what the callee can see from the caller's private frame, bind arguments through the analysis's own transfer, Meet the per-return assignments onto the call result, overlay, and drop the callee's locals. The intended scheme has no return cell. Engine Meet stays the confluence operator. Four analyses follow, one at a time and each finished before the next: Liveness, Reaching Definitions, Interval, and Points-to. The final check runs all four on the three dev benchmarks, with a coverage gate (90% new code, 80% remaining existing code) in the dev container. The replan updates this handoff only; shipped code stays as built.

- Audit (details: `agent-activity.md` M1)
  - M1: review report, coverage and speed baselines — parts: `scripts/`, `Makefile`, `artifacts/`; tests: integration
- Interface, runner, and call scheme (details: `agent-activity.md` M2–M3)
  - M2: stateless spec with optional capabilities, runner with one fact per branch edge, `botbot` repaired, value-path spike (concrete types favored) — parts: `span/pkg/analysis`, `span/pkg/clients`; tests: unit, integration
  - M3: fact containers, toolkit, call-site protocol with a test-only driver — parts: `span/pkg/analysis`, `lattice`; tests: unit, benchmark, integration
- The four analyses, one full slice each (details: `agent-activity.md` M4–M7)
  - M4: Liveness (first slice; adds the dev-suite stage) — parts: `span/pkg/clients`, `scripts/`; tests: unit, integration, dev suite
  - M5: Reaching definitions — parts: `span/pkg/clients`, `lattice`; tests: unit, integration, dev suite
  - M6: Interval with widening and per-edge refinement — parts: `span/pkg/clients`, `lattice`; tests: unit, integration, dev suite
  - M7: Points-to with heap sites, array summaries, and function pointers as regular pointers — parts: `span/pkg/clients`, `lattice`; tests: unit, integration, dev suite
- Finish (details: `agent-activity.md` M8)
  - M8: analysis names in `span analyze`, docs and quirks catalog, final gates — e2e: `engine-dev-suite`
- Decisions: heap sites, array summary, function pointers as regular pointers, and sound call stubs (the user's); the general stateless interface, compact sparse values, the call-site protocol, and the one-analysis-at-a-time order are the user's directions with the agent's shapes; Liveness first, one fact per edge, widening without narrowing, reaching definitions independent of points-to, the gates, and porting the interprocedural files are agent choices to check. Rules out: identity stubs, whole-fact flow into a callee, resolving call targets in the engine, redesigning call strings here.
- More: `agent-activity.md` `# Current Plan`; the reasoning is in `artifacts/engine-interface-scheme.md`.
