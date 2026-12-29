# Plan Outline

This activity adds the two context methods the later approaches need. It builds an interprocedural runner on the Spec engine and the intended call exit. It then finishes k-limiting call strings and adds value contexts. Both methods run on Liveness, Reaching Definitions, Interval, and Points-to. The final check runs both methods on the three dev benchmarks. Call strings use k=2. Equal value contexts are reused across call sites in a caller until the fixed point.

- Audit and the inter runner (details: `agent-activity.md` M1–M2)
  - M1: review the existing call-string IPA — parts: `span/pkg/analysis`, `span/pkg/cmdline`; tests: integration
  - M2: Spec inter runner and the intended call exit — parts: `span/pkg/analysis`; tests: unit, integration
- The two methods (details: `agent-activity.md` M3–M4)
  - M3: k-limiting call strings on the four analyses — parts: `span/pkg/analysis`, `span/pkg/clients`; tests: unit, integration
  - M4: value contexts, reuse, and recursion summary — parts: `span/pkg/analysis`, `span/pkg/clients`; tests: unit, integration
- Finish (details: `agent-activity.md` M5)
  - M5: `--context` flag, docs, coverage gates, and the dev-suite check — e2e: `contexts-dev-suite`
- Decisions: Spec runner and the intended call exit; `--context` with default call strings; sound stub for indirect calls; coverage gates 90 and 80; value-context reuse. Rules out: the legacy runner as the new inter path, a return cell as the handoff, and resolving indirect call targets.
- More: `agent-activity.md` `# Current Plan`
