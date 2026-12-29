# Slice M1

## Current Design

The engine is `span/pkg/analysis` (the spec interface, the runner), the fact containers and values (`span/pkg/analysis/lattice` and the analysis files), and the clients in `span/pkg/clients`; `registry.go` maps a name to a client and `span analyze` drives it. The engine reads a loaded TU (`span/pkg/spir`) and never edits it. An analysis is a stateless spec; the runner owns the graph, the worklist, and the fact maps (DD2). Facts are compact and sparse with a default (DD4). A call follows one protocol: split shared and private, bind through the analysis's own transfer, overlay, drop the callee's locals (DD5); without an interprocedural engine a call is a sound stub. Every analysis reaches a fixed point on every function, in both directions, deterministically (DD3). Analyses are built one at a time as full slices (DD6). The reasoning and the open points are in `artifacts/engine-interface-scheme.md`. Builds and tests run in the dev container. The evidence signals are the unit and lit tests, `make dev-suite` with its analyze stage, and `make go-cov` with the gates of DD9.


- [ ] M1: Audit the engine and record baselines
  Review `span/pkg/analysis`, `analysis/lattice`, and `span/pkg/clients`, write `artifacts/engine-review.md` with every finding and its decision, extend `make go-cov` to the engine packages with the DC10 exclusions, and record coverage and the existing analyses' facts, times, and allocations on the dev suite. Touches `span/pkg/analysis` and `span/pkg/clients` (read only), `scripts/`, `Makefile`, and `artifacts/`.
  - reads: RD1, RD11, RD12, DD1, DD9, DD10
  - tests:
    - integration: `engine-audit-baseline`: `make go-cov` reports the engine packages, and `engine-review.md` and the baseline numbers exist
  - evidence:
    - `scripts/run_in_docker.sh make go-cov`

## RD1: The existing engine and clients are audited
- kind: internal-behavior
- `span/pkg/analysis`, `span/pkg/analysis/lattice`, and `span/pkg/clients` are reviewed first. The findings and each decision are written to `artifacts/engine-review.md`.
- Baselines are recorded before changes: coverage of these packages, and the facts, run time, and allocations of the existing analyses on the dev suite.
- Existing work counts toward the scope (CONV6); only gaps are filled.


## RD11: Strong tests and coverage
- kind: internal-behavior
- The sibling ends with unit tests per part, integration tests per boundary, and its e2e, all green, and reports its coverage at completion.
- Coverage is measured by `make go-cov` for the engine packages, without generated code and without the files that belong to the next siblings (DC10). New files reach 90% and the other existing files reach 80%. Each analysis meets its gate in its own milestone.


## RD12: The analyses run on real programs
- kind: internal-behavior
- `make dev-suite` gets an analyze stage. Each analysis, when finished, runs intra on the xtu output of `401.bzip2`, `456.hmmer`, and `458.sjeng`: every function reaches a fixed point, nothing panics, and two runs give equal facts.
- Run time and allocations per analysis and benchmark are recorded in `artifacts/engine-baseline.md`.

## Cases
- RD1: integration: `engine-audit-baseline` (planned for M1)

### DD1: Scope and boundary
- cites: DC11, DC13
- Owns `span/pkg/analysis` (the interprocedural files only as DC11 says), `analysis/lattice`, `span/pkg/clients`, the `analyze` command's analysis names, and the dev-suite analyze stage.
- Does not own `span/pkg/spir` (a small accessor is allowed, with a test), `linker.go`, `spir.proto`, or `slang`. The next siblings own context methods and the three approaches, but this interface must carry them (DD2, DD5).
- Reuse what the audit rates sound; a new type needs a gap in `engine-review.md`.


### DD9: Tests and gates
- cites: DC10
- Unit tests sit next to the code. Small C programs for lit tests live once in `test/programs/` and are reached with `%corpus`; the analysis lit tests live in `span/test/analyze`. Expected facts are written by hand from the program, not copied from the output.
- Tiers: unit per spec, container, and toolkit function; integration at engine to SPIR, at the call protocol, and per analysis on programs and on the dev suite; e2e is the dev suite for all four analyses.
- `make go-cov` measures the engine packages (DC10 exclusions); `GO_COV_GATE=1` enforces new files 90% and other existing files 80%. `scripts/go-cov-new.txt` lists the new basenames.


### DD10: Inherited facts to honor
- cites: DC13
- The IR facts the engine depends on are in `docs/spir-quirks.md` and `span/pkg/spir/dev-guide.md`. In particular: the global-init function has a body and no source name; `EntityStack` and `MainFuncIdSafe` are used by the analyses and stay; slang output has warnings (OD29) the engine tolerates; `span link` output is not trusted (use the xtu output); a graph-only function body is skipped; a `return` carries an operand directly.


## DC11: The interprocedural files are ported, not redesigned
- level: implementation-detail
- chosen: Replacing the `Analysis` interface forces edits to `run_ipa.go`, `callstrings.go`, and their tests. They are ported the least that keeps them compiling and their tests green; the next sibling rebuilds them on the call-site protocol. If a port is not worth its cost, the user decides whether to retire them (CONV8). (Agent default.)
- why: Call strings and value contexts belong to the next sibling, but a broken package blocks everything.
- alternatives:
  - Keep a legacy adapter for the old interface: two interfaces to maintain.
  - Delete them now: loses working code the user may want.


## DC13: Reuse what the audit finds sound
- level: implementation-detail
- chosen: Reuse the existing parts the M1 audit rates sound (the range arithmetic, `FactId`, the block worklist, the clients' transfer logic as a starting point). Replace the boxed `Lattice`/`Pair`/KV path where DC05 and DC12 say so. A new type needs a gap in `engine-review.md`. (Agent default.)
- why: The existing parts are tested; replacing everything loses that, and keeping everything blocks the speed goal.
- alternatives:
  - Rewrite the layer from scratch: loses tests and history.
  - Keep every existing type: conflicts with the speed goal.

## DC10: Coverage gates follow the IR work, over the engine packages
- level: design-choice
- chosen: New files 90%, other existing files 80%, measured over `span/pkg/analysis`, `span/pkg/analysis/lattice`, and `span/pkg/clients`. Excluded: `run_ipa.go`, `callstrings.go`, `span.go`, `lerners.go`, `cascading.go` (they belong to the next siblings) and generated code. (Agent default.)
- why: The same two-level gate held up on the IR layer; excluding the files of later siblings keeps the gate about this work.
- alternatives:
  - One repo-wide number: the user has not named one.
  - Include the interprocedural files: this sibling would test code it does not own.


