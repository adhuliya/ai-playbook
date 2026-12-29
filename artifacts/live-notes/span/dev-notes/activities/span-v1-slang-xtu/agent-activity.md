# Cross-TU slang for whole projects

| Key | Value |
|---|---|
| status | Complete |
| kind | full |
| stage | design |
| conventions | ok |
| review-comments | on |
| continue | auto |
| slug | span-v1-slang-xtu |
| branch | none |
| base-branch | main |
| ticket | none |
| notes | |

# Goal

Give `slang` a `-xtu` mode that reads a whole C project through Clang's cross-TU support and writes one SPIR TU (every function and global of the project), so the slow, defective `span link` is off the large-program path. The work is developed, tested, and run on the lit tests and on the dev benchmarks (`401.bzip2`, `456.hmmer`, `458.sjeng`), all in the `span-dev` container, and ends with a green suite and at least 85% line coverage of the new code.

# Scope

In: `slang/src` (the new mode), `slang/CMakeLists.txt`, a `make slang-cov` target and its script, `slang/test/xtu`, `test/programs/xtu`, `test/e2e/xtu_cross_call.test`, the xtu stage of `scripts/dev-suite.sh`, the `span slang` pass-through test in `span/pkg/cmdline`, `make bench-xtu` (`scripts/bench-xtu.sh`), `docs/xtu.md`, and the docs and dev-guides that name these. Out: `span link` and `span/pkg/spir` (the user fixes the linker later), the SPIR proto, analyses, the full benchmark suite, languages other than C, and unrelated edits (`misc/notes.txt`, `AGENTS.md`, `README.md` edits of the user).

# Background and Special Notes

- Shipped in five commits: `0edd7c8` (M1), `b622f0b` (M2), `da8a909` (M3), `0f6d697` (M4), `4124eeb` (M5), plus `4e25003` (`docs/xtu.md`, `make bench-xtu`). The human doc is `docs/xtu.md`.
- `test/e2e/multi_file_cross_call.test` stays XFAIL because `span link` drops function bodies and global names; the user fixes the linker later. `test/e2e/xtu_cross_call.test` shows the xtu path works on the same program. Once the linker is fixed, tighten `slang/test/xtu/xtu-agrees-with-link.test` to require equal global names.
- Parent: `span-v1` (M2 maps to this activity).
- Details of the importer, limits, and error wording: `artifacts/agent-notes.md`.

# Current Design

See `spec-design.md`.

# Current Plan

Done. Five milestones ran in order: audit and coverage tooling (M1), the `-xtu` flag and definition map (M2), import and one-TU emit (M3), conflicts and linker agreement (M4), driver test, dev-suite xtu stage, e2e, and coverage gate (M5). Evidence per milestone is in `agent-journal.md`.

# Milestones

- [x] M1: Audit and coverage tooling
  Read the `slang` entry path and the generator's single-context assumptions; record them in `artifacts/agent-notes.md`. Add `make slang-cov`: a coverage build of `slang`, a run of the slang lit suite, and an `llvm-cov` report with a filter for the new cross-TU code. Record the baseline. Touches `Makefile`, `slang/CMakeLists.txt`, `scripts/`, `docs/dev-usage.md`, `slang/dev-guide.md`.
  - reads: RD4, RD5, DD5, DD6
  - tests:
    - integration: `slang-cov-report`: `make slang-cov` in the container writes a report that lists the per-file coverage of `slang/src`
  - evidence:
    - `scripts/run_in_docker.sh make slang-cov`
- [x] M2: `-xtu` flag and definition map
  Parse `-xtu` and `-xtu-out` in `main.cpp`; put the new code in `slang/src/xtu.cpp` and `xtu.h` and add `xtu.cpp` to `add_executable` in `slang/CMakeLists.txt` (the coverage gate looks for `slang/src/xtu*.cpp`); build the ASTs of the named files (or all database entries); build the definition map of externally visible functions and variables; add a debug dump of the map for tests. No merge yet. Touches `slang/src`, `slang/test/xtu`, `test/programs/xtu`.
  - reads: RD1, RD2, DD1, DD2, DD3
  - tests:
    - unit slang: `xtu-flag-errors`: `-xtu` with no database or no source exits non-zero with a message
    - unit slang: `xtu-map-dump`: the map lists the externally visible definitions of the multi corpus
    - unit slang: `xtu-map-static-excluded`: a static function does not appear as a shared definition
    - extend `slang/test/multi/multi_two_tus.test`: `xtu-default-per-file-unchanged`: without `-xtu` the per-file outputs are as before
  - evidence:
    - `scripts/run_in_docker.sh make test-slang`
- [x] M3: Import and emit one TU
  Spike first: import the multi corpus into the host AST and run the generator once. Then complete the import (functions, globals, types), name statics `static::<tu>::<name>`, and write the one output file. Touches `slang/src`, `slang/test/xtu`, `test/programs/xtu`.
  - reads: RD1, RD2, DD1, DD2
  - tests:
    - integration slang to span: `xtu-multi-tu-single-tu`: foo, bar, and main_calls give one TU that `span load --check` accepts and that holds `f:main`, `f:foo`, `f:bar`
    - integration slang to span: `xtu-global-shared`: an extern variable defined in one TU and used in another is one entity
    - integration slang to span: `xtu-function-pointer`: an address-taken function of another TU is one entity
    - integration slang to span: `xtu-static-clash`: two TUs with a static `f` both appear, named `static::<tu>::f`
  - evidence:
    - `scripts/run_in_docker.sh make test-slang`
- [x] M4: Conflicts, diagnostics, and linker agreement
  Handle duplicate strong definitions, incompatible declarations, and externals without a definition; compare name sets with `span link` on the multi cases where it is right. Touches `slang/src`, `slang/test/xtu`, `test/programs/xtu`.
  - reads: RD2, RD6, DD2, DD4
  - tests:
    - integration slang to span: `xtu-duplicate-definition`: two strong definitions exit non-zero and the message names both TUs
    - integration slang to span: `xtu-type-conflict`: incompatible declarations exit non-zero with a clear message
    - integration slang to span: `xtu-undefined-external`: a libc call stays an external declaration
    - integration: `xtu-agrees-with-link`: function names of the xtu output equal the `span link` output on `foo.c`+`bar.c`; global names equal the union of the per-file outputs, and every global name `span link` keeps is in the xtu set (`span link` drops global names, so equality with it is not required)
  - evidence:
    - `scripts/run_in_docker.sh make test-slang`
- [x] M5: Driver, dev suite, e2e, and coverage gate
  Add the `span slang -xtu` pass-through test; add the xtu stage to `scripts/dev-suite.sh` with the parity check and both wall times; add the e2e; run the coverage gate. Touches `span/pkg/cmdline`, `scripts/dev-suite.sh`, `test/e2e`, `docs/dev-usage.md`, `slang/dev-guide.md`.
  - reads: RD3, RD4, RD5, RD6, RD7, DD3, DD5, DD6
  - tests:
    - unit driver: `slang-xtu-args`: extend `slang-invocation`: `span slang -xtu -xtu-out x` passes the flags to `slang` unchanged
    - integration bench: `xtu-bench-function-parity`: for each dev benchmark the xtu result loads and its function names equal the union of the per-file outputs
    - integration bench: `xtu-bench-timing-report`: the dev suite prints both wall times
    - e2e: `xtu-e2e-cross-call`: `test/e2e/xtu_cross_call.test` runs an inter analysis from `main` over the xtu output of the three-file program and passes
    - e2e: `xtu-container-make-test`: `make test` and `make dev-suite` pass in the container
    - integration: `coverage-target-met`: `make slang-cov` reports at least 85% line coverage of the new cross-TU code
  - evidence:
    - `scripts/run_in_docker.sh make test dev-suite`
    - `scripts/run_in_docker.sh make slang-cov`

# Next Steps

1. `resume-work` to reopen. First `create-guide` (no `artifacts/guide-for-users.md` yet).
2. Minor-fix runway:
   - Fastest check: `scripts/run_in_docker.sh make test-slang` (lit, about 1 min) and `scripts/run_in_docker.sh make bench-xtu` (xtu on the dev benchmarks, seconds).
   - Full check: `scripts/run_in_docker.sh make test dev-suite`; coverage gate: `SLANG_COV_MIN=85 scripts/run_in_docker.sh make slang-cov`.
   - A benchmark failure: reduce it to a program in `test/programs/xtu/` and a lit test in `slang/test/xtu/` first (CONV2). Safest edit targets: `slang/src/xtu.cpp` (map, importer, merge) and `generateProjectSpir` in `slang/src/main.cpp`.
   - Known gaps (accepted): bare `extern` variable conflicts with no definition are not reported; `-extra-arg` is not applied on the whole-database path; all ASTs live in memory at once (fine up to 57 files); the dev-suite name parity compares sets.
