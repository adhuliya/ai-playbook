# Requirement Definition

## Problem: Finish SPAN v1

SPAN already has SPIR, the `slang` frontend, a rudimentary linker, an intra and a call-string runner, and three analysis clients. These parts are unorganized, lightly tested, and missing layers: cross-TU support, value-context, three compound approaches, and benchmarks. Until v1 is finished, the research goal in `.dev-notes/definition.md` (compare interprocedural approaches on C benchmarks) cannot be met. This activity coordinates seven sibling activities that finish v1.

## RD1: Clean, inventoried repo
- kind: internal-behavior
- Take stock of finished work, then clean and organize the repo.
- Benchmarks (SPEC and others) live only in `not-for-git/`; no tool, script, or test copies them into git. Unneeded spec folders there are deleted after the user confirms which.
- Every test and benchmark program is inventoried with its test format.
- M1 selects 2-3 medium-sized SPEC benchmarks and builds the unit test suite. Together they are the dev suite that drives testing and development of the other siblings.

## RD2: Single, maintainable build and test environment
- kind: software-interface
- One documented environment (the dev container, Linux, LLVM 19) builds `slang` and `span` and runs all tests.
- Test tiers are separate and clear: unit (Go tests), lit tests (`span/test`, `slang/test`), and benchmark runs. Each runs with one command.
- Goto scripts exist for setup, quick tests, and benchmark runs.

## RD3: Cross-TU frontend
- kind: software-interface
- `slang` uses Clang's cross-translation-unit feature to emit one SPIR TU for a large project.
- The slow `span` linker is no longer on the large-program path.

## RD4: Reviewed SPIR and textual dump
- kind: software-interface
- The SPIR proto spec, memory representation, and IR APIs are reviewed and optimized.
- A textual dump shows detailed SPIR with compact CFG diagrams. Its format is regex-parseable.
- `span as` and `span dis` assemble and disassemble that text, like `llvm-as` and `llvm-dis`.

## RD5: Core analysis engine and four analyses
- kind: internal-behavior
- The intra engine runs Points-to, Liveness, Interval, and Reaching Definitions on SPIR.
- The engine and SPIR are the spine; every later layer builds on them.

## RD6: Context methods
- kind: internal-behavior
- k-limiting call strings and the value-context method both work on all four analyses.

## RD7: Three interprocedural approaches
- kind: internal-behavior
- SPAN, Lerner, and cascading are each a compound analysis (or analysis sequence) that orchestrates other analyses on the IR.

## RD8: One `span` driver
- kind: end-user-interface
- One `span` command, like the clang/opt drivers, runs every pipeline and tool as a subcommand (`span analyze`, `span as`, `span dis`, ...).
- It is configurable from the command line and, where needed, by build-time settings.

## RD9: Benchmark comparison
- kind: end-user-interface
- Points-to with Liveness, and Points-to with Interval, run on all three approaches.
- The full benchmark suite, its setup, and the result-collection criteria are not fixed yet. The agent and the user decide them together when this stage starts (SPEC programs, plus SIR benchmarks and coreutils programs the user adds).
- Output is one table of precision and time per benchmark, pair, and approach, in the agreed form.
- The dev suite from RD1 is what other siblings use day to day. The full suite runs only for the final comparison.

## RD10: Strong tests in every sibling
- kind: internal-behavior
- Each sibling passes a strong test suite with good coverage before it is Complete: unit tests per part, integration tests per boundary, and its e2e.
- The sibling measures coverage for its layer (for example `go test -cover`), sets and records its target in its own records, and reports the result at completion.
- A parent milestone is not checked while its sibling's suite is red or below the sibling's recorded target.
