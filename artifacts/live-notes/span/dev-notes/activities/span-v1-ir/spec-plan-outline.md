# Plan Outline

This activity makes SPIR, the spine of SPAN, safe to build on. Today the IR can be loaded and written, but it cannot be checked as a whole, read from text, edited safely, or drawn on demand, and the proto and packed layout were never reviewed. After this activity `span` has five new subcommands (`verify`, `dis`, `as`, `opt`, `viz`), a documented text form that regular expressions can parse, an editing API with a small pass pipeline, and a reviewed, versioned proto. The final check runs the lit and Go tests, the three dev benchmarks, and a coverage gate (90% new code, 80% remaining existing code) in the dev container.

- Review and harden (details: `agent-activity.md` M1–M2)
  - M1: audit, review report, `make go-cov`, baseline — parts: `scripts/`, `Makefile`, `artifacts/`; tests: integration
  - M2: additive proto changes, versioning, hardened packed layout — parts: `spir.proto`, `span/pkg/spir`; tests: unit, integration
- Check, read, and write the IR (details: `agent-activity.md` M3–M5)
  - M3: whole-IR verifier and `span verify` — parts: `span/pkg/spir`, `cmdline`; tests: unit per rule, integration on corpus and benchmarks
  - M4: text form spec and `span dis` — parts: `span/pkg/spir`, `docs/spir-text.md`; tests: unit, goldens, integration
  - M5: `span as`, `Equivalent`, round trip, fuzz — parts: `span/pkg/spir`, `cmdline`; tests: unit, integration
- Change and draw the IR (details: `agent-activity.md` M6–M8)
  - M6: editor with atomic commit — parts: `span/pkg/spir`; tests: unit
  - M7: pass pipeline, three passes, `span opt` — parts: `span/pkg/transform`, `cmdline`; tests: unit, integration
  - M8: `span viz` CFG and call graph with call-site labels — parts: `span/pkg/spir`, `cmdline`; tests: unit goldens, integration
- Finish (details: `agent-activity.md` M9)
  - M9: retire old dumps (list confirmed first), e2e, coverage gate — parts: all above, docs; tests: integration, e2e `make test dev-suite go-cov`
- Decisions (user): mutation API with passes and `span opt`; lossless named text; additive proto; keep the packed layout and harden it; linker untouched; old dumps retired; `span viz` with DOT; split coverage gate. Agent defaults to check: package layout, `.spirt`, text shape, corpora and fuzzing, `slang` findings recorded not fixed.
- More: `agent-activity.md` `# Current Plan`
