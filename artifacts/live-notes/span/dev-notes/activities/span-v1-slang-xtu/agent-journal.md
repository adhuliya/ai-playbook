# Journal

## Created: Cross-TU slang for whole projects (→ Planning)
- goal: `slang -xtu` writes one SPIR TU for a project through Clang cross-TU; developed, tested, and run in the container on lit tests and the dev benchmarks
- from: derived-from `span-v1` (M2)
- next: file review, then `approve-plan` and `conventions-ok`

## Approved: cross-TU slang plan (Planning → Approved)
- 5 milestones (M1-M5); RD1-RD7, DD1-DD6; e2e `scripts/run_in_docker.sh make test dev-suite` (M5)
- next: `conventions-ok`, then `start-building`

## Building: start cross-TU slang (Approved → Active)
- gates passed: `kind` full, `approve-plan`, `conventions` ok; M1-M5 unchecked; `continue` auto
- next: M1 (audit and `make slang-cov`)

## Milestone: M1 audit and coverage tooling
- `make slang-cov` builds a coverage `slang`, runs the lit suite (143/143), and writes `slang/built-cov/report.txt`; baseline 44.60% of `slang/src` (5168 lines); audit in `artifacts/agent-notes.md`
- evidence: `scripts/run_in_docker.sh make slang-cov`, `make test-slang` 143/143, `scripts/check_repo_hygiene.sh` ok
- next: M2 (`-xtu` flag and definition map)

## Milestone: M2 -xtu flag and definition map
- `slang -xtu` builds ASTs in-process and a sorted definition map (`-xtu-dump-map`); statics excluded; merge not yet; per-file mode unchanged; xtu code coverage 90.09%
- evidence: `scripts/run_in_docker.sh make slang test-slang` 146/146; `make test-span test-e2e` unchanged; hygiene ok
- next: M3 (import and emit one TU)

## Milestone: M3 import and emit one TU
- `slang -xtu` imports all definitions into the host AST with an `ASTImporter` subclass and runs the generator once; statics keyed `static::<tu>::<name>`; per-file output unchanged after id normalization; xtu code coverage 96.89%
- evidence: `scripts/run_in_docker.sh make slang test-slang` 151/151; `make test-span test-e2e` unchanged; hygiene ok
- next: M4 (duplicate definitions before merge, type conflicts, agreement with `span link`)

## Milestone: M4 conflicts, diagnostics, and linker agreement
- duplicate strong definitions (checked on the map before the merge) and incompatible declarations exit 1 naming both files; undefined externals stay bodiless declarations; xtu function names equal `span link` on `foo.c`+`bar.c`; xtu coverage 92.01%
- `span link` drops global names (8 of 8 runs on `foo.c`+`bar.c`), so globals are compared as a superset (RD6 and DD4 reworded)
- evidence: `scripts/run_in_docker.sh make slang test-slang` 155/155; `make test-span test-e2e` unchanged; hygiene ok
- next: M5

## Milestone: M5 driver, dev suite, e2e, and coverage gate
- `span slang -xtu` pass-through test; `make dev-suite` xtu stage (load check, `f:` name parity, both wall times: hmmer 23.7 s per file vs 1.3 s xtu); e2e `xtu_cross_call.test` passes where `span link` XFAILs; xtu coverage 91.89% (gate 85%)
- fixed a real benchmark gap: declared-but-uncalled functions (bzip2, hmmer) were missing in the xtu output; lit case `xtu-prototype-only`
- evidence: `scripts/run_in_docker.sh make test dev-suite` (slang 156/156, span 148/148, e2e 7 + 1 XFAIL, dev suite PASS x3); `SLANG_COV_MIN=85 scripts/run_in_docker.sh make slang-cov`
- next: `mark-completed`

## Complete: Cross-TU slang for whole projects (Active → Complete)

Shipped (commits `0edd7c8`, `b622f0b`, `da8a909`, `0f6d697`, `4124eeb`, `4e25003`): `slang -p <dir> -xtu` reads a whole C project and writes one SPIR TU. It builds all ASTs in one process, builds a definition map, checks for duplicate strong definitions, imports definitions, bodiless declarations, and statics into the first AST with an `ASTImporter` subclass, and runs the unchanged generator once. Statics are keyed `static::<tu>::<name>`. Per-file mode is unchanged. Also shipped: `make slang-cov` (coverage build, lit run, `llvm-cov` report, gate `SLANG_COV_MIN`), `make bench-xtu`, the xtu stage in `make dev-suite` (load check, function-name parity, both wall times), the e2e `test/e2e/xtu_cross_call.test`, and `docs/xtu.md` in the README index.

Evidence: `scripts/run_in_docker.sh make test dev-suite` exit 0 (slang lit 156/156, span lit 148/148, e2e 7 + 1 XFAIL, dev suite PASS x3; per-file vs xtu seconds: `401.bzip2` 0.9 vs 0.2, `456.hmmer` 22.8 vs 1.2, `458.sjeng` 2.2 vs 0.3); `SLANG_COV_MIN=85 scripts/run_in_docker.sh make slang-cov` exit 0, xtu code 91.89%, baseline of `slang/src` was 44.60% and is now 48.23%; `scripts/check_repo_hygiene.sh` ok.

Decisions: whole-project scope (DC01); a flag on `slang`, per-file mode kept (DC02); `span link` untouched and used as an oracle (DC03); in-process ASTs and `ASTImporter`, not the extdef tool or lazy `.ast` files (DC06); statics named like the linker (DC07).

Discoveries and accepted gaps: `span link` also drops global names (all of them on `foo.c`+`bar.c`; some runs keep `g:x`), so `xtu-agrees-with-link` compares functions exactly and globals as a superset; tighten it when the linker is fixed. The dev-suite parity check found a real gap (functions that a file only declares were missing), fixed by importing bodiless declarations (`xtu-prototype-only`). Not done: conflicts between bare `extern` variables with no definition, `-extra-arg` on the whole-database path, a lazy design for projects of thousands of files, name parity beyond sets.
