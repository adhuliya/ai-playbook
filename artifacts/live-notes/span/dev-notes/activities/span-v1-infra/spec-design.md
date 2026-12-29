# Design

## Current Design

Shipped: one container (`span-dev`) is the only supported environment (`scripts/run_in_docker.sh`). Every action is a `make` target listed in `docs/dev-usage.md`. Four tiers, one command each: `make test-unit`, `test-slang`, `test-span` (`ir`, `analyze`, `transform`), `test-e2e`; `make test` runs all four. C programs live once in `test/programs`; lit `.test` files are thin wrappers using `%corpus` and `%t`. The driver is `span/pkg/cmdline` (table `Subcommands`: `analyze`, `load`, `link`, `slang`) behind a thin `span/cmd/span/main.go`. The 11 SPEC benchmarks have `src/`, `compile_commands.json`, `out/`; `bench/manifest.tsv` names the dev suite run by `make dev-suite`. Agent dev-guides and the README index are kept honest by `scripts/check_repo_hygiene.sh`.

Must not break: no tracked path under `not-for-git/`; the inventory counts match the tree; every `%corpus` program is used; the dev-guides name only existing paths; the README index lists every human doc and no dev-guide; `span/cmd/span` and `span/pkg/cmdline` stay at 80% coverage or more (now 100% and 86%).

Gaps: `span link` drops function bodies in some multi-TU links (`test/e2e/multi_file_cross_call.test` is XFAIL); `reachingdefs` and `interval` are not implemented; `span/pkg/transform` is empty.

## Decisions

### DD1: Container is the single environment
- cites: DC01, DC02
- `docker-build` and `docker-run` use `.devcontainer/`. `scripts/run_in_docker.sh` builds the image when absent and passes `-it` only on a TTY. All build and test commands in docs and scripts run in the container; Go-only unit tests may run natively.

### DD2: Make owns actions; scripts only for multi-step logic
- cites: DC05
- Targets exist for each tier and for the dev suite. `docs/dev-usage.md` lists each goto command with a one-line description. A script exists only for multi-step logic (`scripts/run_in_docker.sh`, the hygiene check, the dev-suite run), and a `make` target fronts it.

### DD3: Driver structure
- cites: DC05, DC12
- `span/pkg/cmdline` registers subcommands in one table (`span/cmd/span/main.go` only calls `cmdline.Main`); each subcommand is a function that parses flags into a config struct and calls a library. Flags override defaults. This structure is what later siblings extend (`as`, `dis`, approach flags, `compare`). The driver also invokes `slang` (DC12): `span slang <args>` runs the `slang` binary (found by `--slang`, then `SLANG_BIN`, then `slang/built/slang`), and `span analyze <file.c>` runs it first, then analyzes the SPIR.

### DD4: Dev suite
- cites: DC03, DC11
- `make dev-suite` (a one-line target that calls `scripts/dev-suite.sh`) builds `slang` and `span`, runs the unit suite, then runs `slang` and `span` on the manifest entries of class `dev`: the three benchmarks in `not-for-git/spec-2006-c-lang`. Benchmarks are read in place and never copied into tracked paths (CONV1). The run reports pass or fail per benchmark.

### DD5: Coverage target
- cites: DC04
- The baseline `go test -cover` for `span/cmd/span` and `span/pkg/cmdline` is recorded in the activity first. The sibling is done at 80% line coverage for those packages.

### DD6: Project-shape dev-guides
- cites: DC06, DC07
- Dev-guides are for agents and are separate from the human docs for users and developers (DC07). The repo-root `dev-guide.md` states the layers (`slang`, `span`, `tools`), the directory map, the one environment, the build and test commands, the dev suite, and the benchmark rule. Each main directory (`span/`, `slang/`, `scripts/`, `docs/`, `tools/`) gets a short `dev-guide.md` for its own shape. `.dev-notes/` guides change only where facts changed. `.agents/dev-guide.md` is untouched.
- `dev-guide.md` is in the user's global gitignore, so these files are added with `git add -f` (DC07).

### DD7: README documentation index
- cites: DC08
- The root `README.md` serves users and developers, so it gets one `## Documentation index` section for both: links grouped by area (usage, tests, per-directory READMEs, `docs/`), each with a one-line description. Dev-guides are not listed. The user's existing edits in the file are untouched. A check compares the index with the tracked human docs (`*.md` and `docs/` files, not `dev-guide.md`) and resolves every link.

### DD8: Test layout and e2e tier
- cites: DC09, DC10
- Homes: unit tests next to the code; `slang/test` (wrappers); `span/test/{ir,analyze,transform}`; `test/e2e`. Targets: `test-unit`, `test-slang`, `test-span`, `test-e2e`; `make test` runs all four.
- `span/test/ir` takes the current `load` and `link` cases (and the dump case from `llvm-lit-tests`). `span/test/analyze` keeps the analysis cases. `span/test/transform` gets one case per transformation that exists after the M1 audit; if none exists yet, the suite directory and runner entry exist and the approaches sibling adds the cases. The transformation cases check the transformation only, not the Lerner or cascading approach.
- `test/e2e` cases are thin `.test` wrappers with `RUN` and `CHECK` lines that call only `span` (it invokes `slang`) on programs in `test/programs` (DD11). The seed set is one case per analysis (four), one interprocedural case, and one multi-file case. An existing `span/test/analyze` case moves to e2e only when it runs the full C-to-results path and covers an aspect no span lit case covers; otherwise it stays.
- The legacy `slang/test/src` directory is removed in M3 after the M1 audit: a program covered by a current case is dropped, an uncovered one is ported into its category in the current format (CONV4, CONV7). The audit found 4 of the 35 programs identical to a current case; the rest are different programs and need a per-feature check.
- The M1 inventory and the hygiene check use these homes: a test file outside its tier's home fails the check.

### DD9: Benchmark manifest
- cites: DC11
- `bench/manifest.tsv` holds one row per benchmark: name, path under `not-for-git/`, class (`dev` or `full`), and build hint (the benchmark's `compile_commands.json`). The check confirms each path exists and the `dev` rows are the three chosen programs. The `full` class stays empty until `span-v1-bench`.

### DD10: Benchmark layout
- cites: DC13
- Each benchmark in `not-for-git/spec-2006-c-lang/<NNN.name>/` has `src/` (sources and headers only), `compile_commands.json`, and `out/` (generated). `401.bzip2` is refactored first: sources move from `not-for-git/src/` to `src/` without the generated `*.c.c`, `*.spanreport`, and object files; `compile_commands.json` is built from `files.txt` and `includes.txt`; the old scripts, logs, `spanir_files/`, and `reports_*` move to `not-for-git/misc/legacy-spec-2006/401.bzip2/`.
- The other ten benchmarks follow the same layout. Where a benchmark lacks `files.txt` and `includes.txt` (`403.gcc`, `445.gobmk`, `458.sjeng`, `464.h264ref`, `400.perlbench`), the translation-unit list is every `.c` in `src/` except files another `.c` includes by name and Windows-only files; the old `build/` object lists were partial and did not confirm it (`464.h264ref`'s build log did). Flags are SPEC's own where all files compile with clang 19, plus the extras each program needs (found by compiling). Each translation unit must pass `clang -fsyntax-only` through the compile database; a `slang` failure is not a layout failure and belongs to the later siblings.
- The one-time conversion script lives in the activity `artifacts/`, not in the repo. `span` plus the compile database replaces the per-benchmark scripts, so no benchmark script is kept.

### DD11: Shared test programs
- cites: DC14
- `test/programs/<category>/<name>.c` holds each program once. Wrappers (`slang/test/<category>/<name>.test`, `span/test/ir/<category>/<name>.test`, `span/test/analyze/...`, `test/e2e/...`) hold the tier's `RUN` and `CHECK` lines and use `%corpus`. `test/lit.common.py` defines `%span`, `%slang`, `%dslang`, `%FileCheck`, `%protoc`, and `%corpus`; both lit configs load it. `test/tools/gen_spir.sh` builds the compile database and runs `slang` into `%t`, the per-test directory (`%T` is shared by all tests in a folder and races under parallel lit); after the driver milestone it calls `span slang`. `test/lit.common.py` also defines `%gen_spir` and `%decode_spir`. Test files use `.test`, one per tier and program.
- The one-time conversion (in the activity `artifacts/`) splits each current `slang/test` case into a program (body only) and a wrapper (header, `RUN`, `CHECK`), keeps the checks unchanged, and maps `%s` and `%S` to the corpus path. The `span/test/load` wrappers switch from `%slang_test_root` to `%corpus` and their `manifest.txt` goes away because the wrappers are the list.
- No case is lost: the M1 inventory lists every pre-move case, and each has a wrapper after the move.

## Test Plan

- TC1 (RD1, clean repo): integration repo: `repo-hygiene-check`
- TC2 (RD2, environment): integration: `docker-targets-resolve`; e2e: `container-make-test`
- TC3 (RD3, tiers and documented commands): integration: `tier-commands-run`; integration: `usage-doc-targets-exist`; integration: `span-lit-suites-present`
- TC4 (RD4, driver): unit driver: `config-flags`; unit driver: `subcommand-table`; unit driver: `slang-invocation`
- TC5 (RD5, dev suite): integration: `dev-suite-runs`
- TC6 (RD6, strong tests): integration: `coverage-target-met`
- TC7 (RD7, dev-guides): integration: `dev-guide-paths-exist`
- TC8 (RD8, README index): integration: `readme-index-complete`
- TC9 (RD9, e2e tier): integration: `e2e-suite-runs`
- TC10 (RD10, manifest): integration: `bench-manifest-valid`
- TC11 (RD11, benchmark layout): integration: `bench-layout-valid`
- TC12 (RD12, shared programs): integration: `corpus-wrappers-resolve`; integration: `slang-suite-preserved`; integration: `span-load-suite-preserved`

## Traceability

| RD | TC | Test cases | Paths |
|---|---|---|---|
| RD1 | TC1 | integration repo: `repo-hygiene-check` (done by M1; checks tier homes after M4) | `scripts/check_repo_hygiene.sh`, `docs/test-inventory.md` |
| RD2 | TC2 | integration: `docker-targets-resolve` (done by M2); e2e: `container-make-test` (done by M8; rerun at M9) | `Makefile`, `scripts/run_in_docker.sh`, `.devcontainer/` |
| RD3 | TC3 | integration: `tier-commands-run`, `usage-doc-targets-exist`, `span-lit-suites-present` (done by M4; e2e tier done by M7) | `Makefile`, `span/Makefile.test`, `docs/dev-usage.md`, `span/test/{ir,analyze,transform}`, `scripts/check_repo_hygiene.sh` |
| RD4 | TC4 | unit driver: `config-flags`, `subcommand-table`, `slang-invocation` (done by M5) | `span/pkg/cmdline`, `span/cmd/span`, `span/test/ir/dump` |
| RD5 | TC5 | integration: `dev-suite-runs` (done by M8) | `scripts/dev-suite.sh`, `Makefile` |
| RD6 | TC6 | integration: `coverage-target-met` (done by M5, rechecked at M8) | `span/pkg/cmdline/*_test.go`, `span/cmd/span/main_test.go` |
| RD7 | TC7 | integration: `dev-guide-paths-exist` (done by M9) | `dev-guide.md`, `{span,slang,scripts,docs,tools}/dev-guide.md`, `scripts/check_repo_hygiene.sh` |
| RD8 | TC8 | integration: `readme-index-complete` (done by M9) | `README.md`, `scripts/check_repo_hygiene.sh` |
| RD9 | TC9 | integration: `e2e-suite-runs` (done by M7) | `test/e2e`, `Makefile` |
| RD10 | TC10 | integration: `bench-manifest-valid` (done by M7) | `bench/manifest.tsv`, `scripts/check_repo_hygiene.sh` |
| RD11 | TC11 | integration: `bench-layout-valid` (done by M6) | `scripts/check_repo_hygiene.sh --bench`, `not-for-git/spec-2006-c-lang/*` |
| RD12 | TC12 | integration: `corpus-wrappers-resolve`, `slang-suite-preserved`, `span-load-suite-preserved` (done by M3) | `test/programs/`, `test/lit.common.py`, `test/tools/gen_spir.sh`, `slang/test/**/*.test`, `span/test/ir/load/**/*.test`, `scripts/check_repo_hygiene.sh` |
