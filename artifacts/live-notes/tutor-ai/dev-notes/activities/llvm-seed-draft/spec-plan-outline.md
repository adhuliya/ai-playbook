# Plan outline

This activity creates and grows the personal LLVM working reference under `learning/llvm/docs/` (dev-doc report and html). The approach is scaffold, research packs, then one stitched draft, then surgical review extensions that keep the tool-first plus map spine. One extension adds a few diagrams, a short code walk beside the IR ladder, and a table-style fix. Another adds Clang driver target selection and a basic precompile example. The pass-manager chapter prose stays as the other activity wrote it. The final check is the report PDF and HTML build.

- Scaffold and research (details: `agent-activity.md` M1–M2)
  - M1: Scaffold `learning/llvm/docs/` for report and html — parts: `learning/llvm/docs/` scaffold tree; tests: unit, integration
  - M2: Research packs for tools, phases/model, IR, lowering/RISCV — parts: activity `artifacts/` packs; tests: unit
- Draft and verify (details: `agent-activity.md` M3–M4)
  - M3: Stitch first draft into `learning/llvm/docs/` on the tool-first plus map spine — parts: report Markdown in `learning/llvm/docs/`; tests: unit, integration
  - M4: e2e build of the seed report — e2e: `docs` report PDF and HTML build
- Review extensions (details: `agent-activity.md` M5–M6)
  - M5: Apply RU1 surgical skeleton extensions — parts: `learning/llvm/docs/report.md`; tests: unit, e2e
  - M6: Apply RU2 linker passthrough and per-stage ops — parts: `learning/llvm/docs/report.md`; tests: unit, e2e
  - M7: Apply diagrams, the IR-ladder excerpt walk, BOLT and profiling sentences, and the table inline-code fix — parts: seed report and shared report style; tests: unit, e2e
  - M8: Apply Clang driver target selection and a basic precompile example — parts: seed report; tests: unit, e2e
- Decisions: keep skeleton; linker knobs via `-Wl,`/`-Xlinker` only; diagrams plus excerpts; body font 8pt; table code stays inside its line; Clang `--target` / `-march` / `-mcpu` / `-mabi`; `-mattr` stays on `llc`; pin + official docs
- More: `agent-activity.md` `# Current Plan`
