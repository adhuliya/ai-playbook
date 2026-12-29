# Finish SPAN v1

| Key | Value |
|---|---|
| status | Active |
| kind | full |
| stage | design |
| conventions | ok |
| review-comments | on |
| continue | ask |
| slug | span-v1 |
| branch | none |
| base-branch | main |
| ticket | none |
| notes | |

# Goal

Finish SPAN v1: a clean repo and one test environment, cross-TU `slang`, a reviewed SPIR with a textual dump and `span as`/`dis`, a core engine with four analyses, two context methods, three interprocedural approaches, one `span` driver, and a benchmark comparison of the approaches. Each sibling passes a strong test suite with good coverage. Seven sibling activities do the work; this activity sequences them.

# Scope

In: coordinating siblings A-G (`spec-design.md` DD1), cross-cutting rules (`conventions.md`), and the final v1 check. Out: product code (siblings own it), languages other than C, bug-detection checkers, IDE integration.

M1 selects 2-3 medium-sized SPEC benchmarks and the unit suite as the dev suite that drives M2-M6. The full benchmark suite, its setup, and the result criteria are decided with the user at M7; the user adds SIR and coreutils programs then.

# Background and Special Notes

- Source task list: `docs/TODO.md`. Project definition: `.dev-notes/definition.md`.
- Existing code is partial: `span/pkg/analysis` has lattices, intra and IPA runners, call strings, and three clients. `span.go`, `lerners.go`, and `cascading.go` are stubs.
- Benchmarks stay in `not-for-git/` and out of git (CONV1).
- The working tree has unrelated edits (`README.md`, `misc/notes.txt`, `AGENTS.md`); this activity does not touch them.

# Current Design

See `spec-design.md`.

# Current Plan

Create sibling A now and run it first. After A, create B and C. Create D when C is Complete, E after D, F after E, G after F. Each sibling audits existing code, fills gaps, and ends with a green suite at its own recorded coverage target and its own e2e. The parent checks a milestone when its sibling is Complete and that holds. M2-M6 are developed and tested against the dev suite from M1. The full benchmark suite runs only at M7, whose planning grill fixes the suite with the user.

# Milestones

- [x] M1: Sibling `span-v1-infra` is Complete
  Clean and inventory the repo, fix the container and Makefile mismatch, consolidate test tiers and goto scripts, and settle the `span` driver structure. Select 2-3 medium-sized SPEC benchmarks (the user confirms) and build the unit test suite as the dev suite for M2-M6. Touches the repo root, `scripts/`, `span/test`, `slang/test`, `not-for-git/`, and `span/cmd/span`.
  - reads: RD1, RD2, RD8, RD10, DD1, DD3, DD5, DD6, DD7
  - tests:
    - integration repo: `repo-hygiene-check`: no tracked path under `not-for-git/`; the test inventory matches the test tree
    - integration: `dev-suite-runs`: the 2-3 medium SPEC programs and the unit suite run with one command
    - unit driver: `config-flags`: flags parse and override defaults
    - e2e: `container-make-test`: `make test` passes in the container
    - integration: `coverage-target-met`: suite green at the sibling's recorded coverage target
  - evidence:
    - `scripts/run_in_docker.sh make test`
- [x] M2: Sibling `span-v1-slang-xtu` is Complete
  Make `slang` emit one SPIR TU for a multi-file project through Clang cross-TU. Touches `slang/src` and `slang/test`, plus the `span` loader for the result.
  - reads: RD3, DD1, RD10, DD7
  - tests:
    - integration slang to span: `xtu-multi-tu-single-tu`: a multi-file sample yields one TU that loads and verifies
    - integration: `coverage-target-met`: suite green at the sibling's recorded coverage target
  - evidence:
    - `make test-slang`
- [x] M3: Sibling `span-v1-ir` is Complete
  Review and optimize the SPIR proto, memory representation, and APIs. Add a regex-parseable textual dump, `span as`, and `span dis`. Touches `span/pkg/spir`, `span/cmd/span`, and `tools/`.
  - reads: RD4, DD1, DD5, RD10, DD7
  - tests:
    - unit dump: `spir-dump-parse`: the dump parses with regular expressions
    - integration: `as-dis-roundtrip`: disassemble then assemble gives an equal TU
    - integration: `coverage-target-met`: suite green at the sibling's recorded coverage target
  - evidence:
    - `cd span && go test ./pkg/spir/...`
- [x] M4: Sibling `span-v1-engine` is Complete
  Complete the intra engine and the four analyses on the reviewed IR. Touches `span/pkg/analysis`, `span/pkg/clients`, and `span/test/analyze`.
  - reads: RD5, DD1, DD5, RD10, DD7
  - tests:
    - unit: `intra-pointsto`, `intra-liveness`, `intra-interval`, `intra-reachdefs`: each analysis gives the expected facts on small programs
    - integration engine to SPIR: `engine-spir-boundary`: the engine reads a loaded TU and reaches a fixed point
    - integration: `coverage-target-met`: suite green at the sibling's recorded coverage target
  - evidence:
    - `cd span && go test ./pkg/analysis/... ./pkg/clients/...`
- [ ] M5: Sibling `span-v1-contexts` is Complete
  Finish k-limiting call strings and add the value-context method, tested on all four analyses. Touches `span/pkg/analysis` and `span/test/analyze`.
  - reads: RD6, DD1, RD10, DD7
  - tests:
    - unit: `kcs-four-analyses`: call strings agree with expected facts on each analysis
    - unit: `valuectx-four-analyses`: value-context agrees with expected facts on each analysis
    - integration: `coverage-target-met`: suite green at the sibling's recorded coverage target
  - evidence:
    - `cd span && go test ./pkg/analysis/...`
- [ ] M6: Sibling `span-v1-approaches` is Complete
  Implement the SPAN, Lerner, and cascading approaches as compound analyses over the engine and contexts. Touches `span/pkg/analysis` (`span.go`, `lerners.go`, `cascading.go`) and `span/cmd/span`.
  - reads: RD7, DD1, DD5, RD10, DD7
  - tests:
    - integration: `span-approach-smoke`, `lerner-approach-smoke`, `cascading-approach-smoke`: each approach runs a two-analysis pair on a small program
    - integration: `coverage-target-met`: suite green at the sibling's recorded coverage target
  - evidence:
    - `cd span && go test ./pkg/analysis/...`
- [ ] M7: Sibling `span-v1-bench` is Complete; the v1 comparison runs (e2e)
  First decide with the user the full benchmark suite (SPEC, plus SIR and coreutils programs), its setup, and the result-collection criteria. Then run Points-to with Liveness and Points-to with Interval on all three approaches over that suite and produce the comparison table. Touches `scripts/`, `span/cmd/span`, and `not-for-git/` (read only).
  - reads: RD8, RD9, DD4, DD5
  - tests:
    - integration: `span-subcommand-help`: every v1 subcommand prints help
    - e2e: `bench-v1-compare`: the command runs the agreed full suite, exits 0, and writes the result table
  - evidence:
    - `make bench-v1` (target created by `span-v1-bench`)

# Next Steps

1. M1 to M4 are Complete. `span-v1-contexts` (M5) is created and in `Planning`. Its file review comes before `approve-plan`. Check M5 only after that sibling is Complete and its e2e passes.
2. Dev suite (confirmed by the user): `401.bzip2`, `458.sjeng`, `456.hmmer`; run it with `scripts/run_in_docker.sh make dev-suite`.
3. Carry-over gaps: `span link` drops function bodies in some multi-TU links (`test/e2e/multi_file_cross_call.test` XFAIL; the user will have it fixed later); linker defects OD1 to OD7 in `docs/spir-quirks.md` are the user's; `span-v1-engine` still owes `create-guide`; the intended call exit is the handoff for the next sibling, and shipped lowering may still use `ret(F)`.
