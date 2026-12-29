# Slice M4

## Current Design

The engine is `span/pkg/analysis` (the spec interface, the runner), the fact containers and values (`span/pkg/analysis/lattice` and the analysis files), and the clients in `span/pkg/clients`; `registry.go` maps a name to a client and `span analyze` drives it. The engine reads a loaded TU (`span/pkg/spir`) and never edits it. An analysis is a stateless spec; the runner owns the graph, the worklist, and the fact maps (DD2). Facts are compact and sparse with a default (DD4). A call follows one protocol: split shared and private, bind through the analysis's own transfer, overlay, drop the callee's locals (DD5); without an interprocedural engine a call is a sound stub. Every analysis reaches a fixed point on every function, in both directions, deterministically (DD3). Analyses are built one at a time as full slices (DD6). The reasoning and the open points are in `artifacts/engine-interface-scheme.md`. Builds and tests run in the dev container. The evidence signals are the unit and lit tests, `make dev-suite` with its analyze stage, and `make go-cov` with the gates of DD9.


- [ ] M4: Liveness, the first full slice
  Rebuild the backward live-variables client on the new interface with the compact bit value, fields, arrays, the escaped-variable rule, and the sound stub. Add the dev-suite analyze stage and run Liveness on the three benchmarks; record time and allocations; meet the coverage gate for its files; write its doc section. Touches `span/pkg/clients`, `span/test/analyze`, `scripts/`, and `docs/`.
  - reads: RD6, RD11, RD12, DD6, DD7, DD9
  - tests:
    - unit: `intra-liveness`: straight line, branch, loop, struct field, array element, escaped variable across a call
    - integration: `liveness-programs`: expected facts on small corpus programs through `span analyze`
    - integration: `liveness-dev-suite`: fixed point on every function of the three benchmarks, two runs equal
  - evidence:
    - `scripts/run_in_docker.sh make test dev-suite go-cov GO_COV_GATE=1`

## RD6: Liveness
- kind: internal-behavior
- Backward live variables on locals and globals; a use of a field or an array element uses the base variable; an escaped variable is live across a call. The call stub follows RD5.
- It is the first analysis built and finished (DC04): unit tests, lit tests, a full run on the dev suite, and its coverage gate, before the next analysis starts.


## RD11: Strong tests and coverage
- kind: internal-behavior
- The sibling ends with unit tests per part, integration tests per boundary, and its e2e, all green, and reports its coverage at completion.
- Coverage is measured by `make go-cov` for the engine packages, without generated code and without the files that belong to the next siblings (DC10). New files reach 90% and the other existing files reach 80%. Each analysis meets its gate in its own milestone.


## RD12: The analyses run on real programs
- kind: internal-behavior
- `make dev-suite` gets an analyze stage. Each analysis, when finished, runs intra on the xtu output of `401.bzip2`, `456.hmmer`, and `458.sjeng`: every function reaches a fixed point, nothing panics, and two runs give equal facts.
- Run time and allocations per analysis and benchmark are recorded in `artifacts/engine-baseline.md`.

## Cases
- RD6: integration: `liveness-programs`, `liveness-dev-suite` (planned for M4)

### DD6: Order and the vertical slice
- cites: DC04
- `botbot`, then Liveness, Reaching definitions, Interval, Points-to. A slice is: spec and client, unit tests, lit tests on corpus programs, a full intra run on the dev suite (its stage added to `make dev-suite`), benchmarks, its coverage gate, and its doc section. The next slice starts when the gate is green.


### DD7: Analyses
- cites: DC08, DC09, DC01
- Liveness: backward; a use of a field or an element uses the base variable; an escaped variable is live across a call.
- Reaching definitions: forward may; a definition is an instruction id (a call result and a parameter at entry count); strong update of a simple variable kills; any other store is a weak definition of every escaped variable of the function; it does not read points-to.
- Interval: integers only; per-edge refinement on comparisons; widen to the type bounds at loop heads; no narrowing; overflow beyond the type goes to unknown.
- Points-to: locations are variables, fields, heap sites, array summaries, and functions; a function pointer is a regular pointer holding the type-matched functions until narrowed; a store through a pointer is weak, a plain assignment strong.


### DD9: Tests and gates
- cites: DC10
- Unit tests sit next to the code. Small C programs for lit tests live once in `test/programs/` and are reached with `%corpus`; the analysis lit tests live in `span/test/analyze`. Expected facts are written by hand from the program, not copied from the output.
- Tiers: unit per spec, container, and toolkit function; integration at engine to SPIR, at the call protocol, and per analysis on programs and on the dev suite; e2e is the dev suite for all four analyses.
- `make go-cov` measures the engine packages (DC10 exclusions); `GO_COV_GATE=1` enforces new files 90% and other existing files 80%. `scripts/go-cov-new.txt` lists the new basenames.


## DC04: Build one analysis end to end, then the next, in rising complexity
- level: design-choice
- chosen: Order: `botbot` (the engine test), Liveness, Reaching definitions, Interval, Points-to. Each analysis is finished as a vertical slice (unit tests, lit tests, a full dev-suite run, its coverage gate, its doc section) before the next one starts. (User direction: finish one analysis fully, then the others one by one. Agent pick: Liveness first, because it is backward, has the simplest value, and proves the backward call protocol early.)
- why: The first real analysis exposes flaws in the interface while they are cheap to fix. Interval and Points-to exercise edges, widening, and rich values only after the interface has settled.
- alternatives:
  - Interval first: richest test of the interface, but a heavy first slice.
  - All analyses in parallel layers (all unit tests, then all dev-suite runs): flaws surface late.


## DC08: Interval widens at loop heads; no narrowing in v1
- level: major-implementation-detail
- chosen: Widen to the type bounds at a loop head (a block that is the target of a back edge); integers only; floats are unknown. No narrowing pass in v1. (Agent default.)
- why: Widening is the minimum for termination; narrowing adds a second pass and more tests for little gain in the comparison of approaches.
- alternatives:
  - Widening with thresholds, or with a narrowing pass: more precise, more code and tests.
  - Capping the iteration count: not a real widening.


## DC09: Reaching definitions does not use points-to
- level: major-implementation-detail
- chosen: A store through a pointer, a field, or an array element is a weak definition of every escaped variable of the function. It does not read points-to facts. (Agent default.)
- why: The analyses stay independent, so the compound approaches decide how to combine them.
- alternatives:
  - Read points-to facts: more precise now, but couples two analyses in the engine layer.


## DC01: Points-to depth: heap sites, array summary, function pointers as regular pointers
- level: design-choice
- chosen: Add one heap object per allocation site (`malloc`, `calloc`, `realloc`) and one summary location per array. A function pointer is a regular pointer; its pointee set is the set of functions that match its function type. The engine does not resolve call targets. (User choice.)
- why: SPEC programs allocate and use arrays and function pointers constantly; without them the points-to sets say little. Treating a function pointer like any pointer keeps one mechanism.
- alternatives:
  - Keep the current stack, global, and field model: least work, but heap and array accesses stay unmodeled.
  - Resolve indirect call targets inside the engine: belongs with the interprocedural layers, not the intra engine.


## DC10: Coverage gates follow the IR work, over the engine packages
- level: design-choice
- chosen: New files 90%, other existing files 80%, measured over `span/pkg/analysis`, `span/pkg/analysis/lattice`, and `span/pkg/clients`. Excluded: `run_ipa.go`, `callstrings.go`, `span.go`, `lerners.go`, `cascading.go` (they belong to the next siblings) and generated code. (Agent default.)
- why: The same two-level gate held up on the IR layer; excluding the files of later siblings keeps the gate about this work.
- alternatives:
  - One repo-wide number: the user has not named one.
  - Include the interprocedural files: this sibling would test code it does not own.


