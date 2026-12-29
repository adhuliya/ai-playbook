# Design

## Current Design

`span-v1` is a coordination activity. It writes no product code. Seven siblings each own one layer and are created in waves (DD1, DD2). The layers stack: `slang` emits SPIR (proto contract `span/pkg/spir/spir.proto`), `span/pkg/spir` loads it, `span/pkg/analysis` runs analyses, context methods extend the runner, three approaches orchestrate analyses, and `span/cmd/span` wires every step as a subcommand. Builds and tests run in the dev container (DD3). Benchmarks live only in `not-for-git/`. A parent milestone is done when its sibling is Complete, its suite is green at its coverage target, and its e2e passes (DD7). M1 builds the dev suite that drives the other siblings (DD6). v1 is done when the comparison table exists (DD4).

## Decisions

### DD1: Sibling set, scope, and order
- cites: DC01, DC02
- Siblings, created in waves. Prerequisites in parentheses.
  - A `span-v1-infra`: repo cleanup, test and benchmark inventory, test infra, goto scripts, driver structure (none).
  - B `span-v1-slang-xtu`: cross-TU `slang` (A).
  - C `span-v1-ir`: SPIR proto, memory, API review; textual dump; `span as`, `span dis` (A).
  - D `span-v1-engine`: core engine and four analyses (A, C).
  - E `span-v1-contexts`: call strings and value-context (D).
  - F `span-v1-approaches`: SPAN, Lerner, cascading (E).
  - G `span-v1-bench`: benchmark comparison (F; B for large programs).
- B and C may run in parallel after A. The parent creates a sibling when its prerequisites are Complete.

### DD2: Parent role and sibling contract
- cites: DC05
- The parent writes no product code. A sibling is standalone, starts by auditing existing code for its layer, then fills gaps. Existing work counts toward its scope.
- The parent checks a milestone when the sibling is Complete and its e2e passes.

### DD3: Single environment
- cites: DC03
- The dev container (Linux, LLVM 19) builds `slang` and `span` and runs all tiers. Scripts wrap `docker run`. Go-only unit tests may run natively. Sibling A makes the container setup match the repo (`.devcontainer/`).

### DD4: v1 done condition
- cites: DC04, DC06
- Points-to with Liveness and Points-to with Interval run on SPAN, Lerner, and cascading over the full benchmark suite. One table reports precision and time.
- The suite, its setup, and the result-collection criteria are decided with the user when `span-v1-bench` is planned (DC06). The user adds SIR and coreutils programs then. Until then only the dev suite exists.

### DD5: Driver ownership
- cites: DC01
- `span/cmd/span` is the one driver (CONV5). A reviews its subcommand structure and config. C adds `as` and `dis`. D adds analysis flags. F adds approach selection. G adds the compare command.

### DD6: Dev suite
- cites: DC07
- M1 selects 2-3 medium-sized SPEC benchmarks (the user confirmed `401.bzip2`, `458.sjeng`, `456.hmmer`) and builds the unit test suite. This pair is the dev suite. Siblings M2-M6 run it routinely; the full suite runs only for the final comparison. A benchmark failure becomes a small unit or lit test before the fix (CONV2).

### DD7: Test quality gate
- cites: DC08
- Each sibling ends with unit tests per part, integration tests per boundary, and its e2e, all green. It measures coverage for its layer, sets its own target in its planning, and reports the result at completion. The parent does not check a milestone until this holds.

## Test Plan

- TC1 (RD1, clean repo and dev suite): integration repo: `repo-hygiene-check`; integration: `dev-suite-runs` (2-3 medium SPEC programs plus the unit suite run with one command)
- TC2 (RD2, environment): e2e: `container-make-test`
- TC3 (RD3, cross-TU): integration slang to span: `xtu-multi-tu-single-tu`
- TC4 (RD4, IR and dump): unit dump: `spir-dump-parse`; integration: `as-dis-roundtrip`
- TC5 (RD5, engine): unit: `intra-pointsto`, `intra-liveness`, `intra-interval`, `intra-reachdefs`; integration engine to SPIR: `engine-spir-boundary`
- TC6 (RD6, contexts): unit: `kcs-four-analyses`, `valuectx-four-analyses`
- TC7 (RD7, approaches): integration: `span-approach-smoke`, `lerner-approach-smoke`, `cascading-approach-smoke`
- TC8 (RD8, driver): unit: `config-flags`; integration: `span-subcommand-help`
- TC9 (RD9, comparison): e2e: `bench-v1-compare` (runs the agreed full suite)
- TC10 (RD10, strong tests): integration: `coverage-target-met` (one per sibling milestone M1-M6: suite green, coverage at the sibling's recorded target)

## Traceability

| RD | TC | Test cases | Paths |
|---|---|---|---|
| RD1 | TC1 | integration: `repo-hygiene-check` (planned for M1); integration: `dev-suite-runs` (planned for M1) | TBD |
| RD2 | TC2 | e2e: `container-make-test` (planned for M1) | TBD |
| RD3 | TC3 | integration: `xtu-multi-tu-single-tu` (done in M2, sibling `span-v1-slang-xtu`) | TBD |
| RD4 | TC4 | unit: `spir-dump-parse` (planned for M3); integration: `as-dis-roundtrip` (planned for M3) | TBD |
| RD5 | TC5 | unit: `intra-pointsto`, `intra-liveness`, `intra-interval`, `intra-reachdefs` (done by M4); integration: `engine-spir-boundary` (done by M4) | `span/pkg/analysis`, `span/pkg/clients`, `span/test/analyze` |
| RD6 | TC6 | unit: `kcs-four-analyses`, `valuectx-four-analyses` (planned for M5) | TBD |
| RD7 | TC7 | integration: `span-approach-smoke`, `lerner-approach-smoke`, `cascading-approach-smoke` (planned for M6) | TBD |
| RD8 | TC8 | unit: `config-flags` (planned for M1); integration: `span-subcommand-help` (planned for M7) | TBD |
| RD9 | TC9 | e2e: `bench-v1-compare` (planned for M7) | TBD |
| RD10 | TC10 | integration: `coverage-target-met` (done by M4 for the engine sibling; planned for M5-M6) | `scripts/go-cov.sh` |
