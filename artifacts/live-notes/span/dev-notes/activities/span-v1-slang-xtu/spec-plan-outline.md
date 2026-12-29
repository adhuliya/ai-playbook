# Plan Outline

This activity teaches `slang` to read a whole C project at once and write one SPIR file for it. Today `slang` writes one file per source file and `span link` merges them slowly and, in some cases, loses function bodies. The new `-xtu` mode builds all the files' ASTs, finds every externally visible definition, imports them into one AST with Clang's importer, and runs the existing SPIR generator once. The final check runs the lit tests and the three dev benchmarks (`401.bzip2`, `456.hmmer`, `458.sjeng`) in the dev container, and requires at least 85% line coverage of the new code.

- Measure (details: `agent-activity.md` M1)
  - M1: audit `slang` and add a coverage build — parts: `Makefile`, `slang/CMakeLists.txt`, `scripts/`; tests: integration
- Build the cross-TU mode (details: `agent-activity.md` M2–M4)
  - M2: the `-xtu` flag and the definition map — parts: `slang/src`; tests: unit, extend existing
  - M3: import into one AST and emit one TU, statics named per TU — parts: `slang/src`; tests: integration slang to span
  - M4: duplicate, conflicting, and undefined names, and agreement with `span link` — parts: `slang/src`; tests: integration
- Prove it (details: `agent-activity.md` M5)
  - M5: driver pass-through, dev-suite stage with parity and timing, e2e on the case `span link` fails, coverage gate — parts: `span/pkg/cmdline`, `scripts/`, `test/e2e`; tests: unit, integration, e2e `make test dev-suite`
- Decisions: whole project, not only what `main` reaches; a flag on `slang`, per-file mode stays; ASTs in one process and the importer, not the extdef tool or lazy `.ast` files; `span link` is untouched and serves as an oracle; static names follow the linker's form.
- More: `agent-activity.md` `# Current Plan`
