# Reviewed SPIR: verify, text, assemble, edit, and draw

| Key | Value |
|---|---|
| status | Complete |
| kind | full |
| stage | design |
| conventions | ok |
| review-comments | on |
| continue | auto |
| slug | span-v1-ir |
| branch | none |
| base-branch | main |
| ticket | none |
| notes | |

# Goal

Make SPIR, the spine of SPAN, safe to build on: a reviewed and versioned proto, a documented and hardened memory layout, a whole-IR verifier (`span verify`), a lossless regex-parseable text form with `span dis` and `span as`, a safe editing API with a pass pipeline (`span opt`), and CFG and call-graph drawings (`span viz`). The old Markdown dumps are retired. The work ends with a green suite, the coverage gates met (90% for new code, 80% for the remaining existing code of `span/pkg/spir`), and one e2e from `slang` to `analyze`, all in the `span-dev` container.

# Scope

In: `span/pkg/spir` (except `linker.go`), `span/pkg/transform`, `span/pkg/cmdline` and the five new subcommands, `span/pkg/spir/spir.proto` and its generated Go, C++, and Python files, `scripts/go-cov.sh`, `span/test/ir`, `span/test/transform`, `test/e2e/ir_pipeline.test`, `docs/spir-text.md`, and the docs, prompts, and dev-guides that name the old dumps. Out: `span/pkg/spir/linker.go` and `span link` behavior (the user fixes it later), `slang` output changes, the engine and analyses, languages other than C, and unrelated edits (`misc/notes.txt`, `AGENTS.md`, the user's `README.md` and `docs/xtu.md` edits).

# Background and Special Notes

- Parent: `span-v1` (M3 maps to this activity). Source: `docs/TODO.md` item 3 and the user's request to be thorough because SPIR is the spine.
- Audit at creation: `span/pkg/spir` has 56.2% coverage; `span/pkg/cmdline` 86.1%; `span/pkg/transform` is empty; `--dump-txt` prints `TU.Dump()`; the Markdown and DOT dumps are in `verify_dump.go`, `verify_report.go`, `callgraph.go` (direct calls only, no call-site labels); Graphviz `dot` is in the container.
- The user chose: mutation API plus a pass pipeline and `span opt` (DC01); lossless canonical text (DC02); additive proto (DC03); keep and harden the packed layout (DC04); `as`, `dis`, `verify`, `opt`, `viz` (DC05); linker untouched (DC06); retire old dumps (DC07); DOT via `span viz` (DC08); split coverage gate (DC09).
- The agent defaulted (not asked): package layout, text file extension `.spirt`, text shape, round-trip corpora, fuzzing, and how `slang` findings are handled (DC10-DC13). Review these.
- `test/e2e/multi_file_cross_call.test` stays XFAIL (linker defect).
- Linker notes for the user (CONV9, not changed): linked output has many verifier errors (operands pointing at type entities, missing `ICOND` false labels; bzip2 542-691 errors varying between runs, so the link output is probably nondeterministic); `linker.go` still calls `idgen.AllocateID`, which returns 0 silently on exhaustion; `rewriteTUEntityRefs` and `cloneTUViaSerialize` are private. Details: `artifacts/agent-notes.md`.

# Current Design

See `spec-design.md`.

# Current Plan

Ten milestones, all done (M10 added at the user's request). M1 audits and builds the coverage and baseline tooling and writes the proto and memory review. M2 applies the additive proto changes and hardens the layout. M3 adds the verifier first, because the assembler, editor, and passes all use it. M4 prints the text form, M5 assembles it and proves the round trip, M6 adds the editor, M7 the pass pipeline and `span opt`, M8 `span viz`. M9 retires the old dumps, adds the e2e, and meets the gates. A proto change that would break old files stops the activity for a user decision.

# Milestones

- [x] M1: Audit, review report, coverage and baseline tooling
  Read all of `span/pkg/spir` and write `artifacts/ir-review.md`: proto findings with decisions, layout limits, API gaps, and the list of old dump flags and their users. Add `scripts/go-cov.sh` and `make go-cov` (filtering `spir.pb.go` and `linker.go`, new-file and old-file gates), and a baseline of load time and heap on the dev benchmark outputs. Record today's coverage. Touches `scripts/`, `Makefile`, `docs/dev-usage.md`, `span/pkg/spir` (a baseline test or command only).
  - reads: RD1, RD2, RD10, DD2, DD3, DD11
  - tests:
    - integration: `go-cov-report`: `make go-cov` prints per-package coverage, excludes the two filtered files, and states the gates
    - integration: `ir-baseline-report`: the baseline prints load time and heap for each dev benchmark output
  - evidence:
    - `scripts/run_in_docker.sh make go-cov`
- [x] M2: Additive proto changes and hardened layout
  Apply the additive proto changes from the review: `proto_version`, comments, deprecations; regenerate Go, C++, and Python with `make gen-proto`. Add `limits.go` with the documented packed fields and make overflow an error. Add layout tests. Touches `span/pkg/spir`, `slang/src` (generated files only), `tools/spir_proto_to_text`.
  - reads: RD1, RD2, DD2, DD3
  - tests:
    - unit: `proto-old-file-loads`: a file without `proto_version` loads as 0.0.1
    - integration: `proto-version-check`: a file with a newer major is rejected with a clear message
    - unit: `layout-pack-bounds`: each packed field round-trips at 0, 1, max-1, and max
    - unit: `limits-overflow-error`: exceeding entity, operand, or call-site limits returns an error
    - integration: `slang-lit-after-proto`: `slang` builds and the slang lit suite stays green
  - evidence:
    - `scripts/run_in_docker.sh make gen-proto slang test`
- [x] M3: Whole-IR verifier and `span verify`
  Implement `Verify`, its rule families, and `span verify`; make `--check` call it. Run it on the corpus and dev benchmark outputs; record findings and decide rule or warning. Touches `span/pkg/spir`, `span/pkg/cmdline`, `span/test/ir`.
  - reads: RD3, DD4, DD1
  - tests:
    - unit: `verify-rule-families`: one broken hand-built TU per rule gives that exact rule id and location
    - unit: `verify-clean-examples`: the example TUs verify clean
    - integration: `verify-cmd`: exit codes, `--werror`, and output format on a good and a bad file
    - integration: `verify-corpus-clean`: every corpus program's `slang` output verifies clean (warnings listed)
    - integration: `verify-dev-benchmarks`: the three dev outputs verify clean (warnings listed)
  - evidence:
    - `scripts/run_in_docker.sh make test`
- [x] M4: Text form and `span dis`
  Write `docs/spir-text.md` (grammar and the regex table, with a README index entry) and the printer, with compact CFG comment lines; add `span dis`. Touches `span/pkg/spir`, `span/pkg/cmdline`, `docs/`, `README.md`, `span/test/ir`.
  - reads: RD4, DD5, DD1
  - tests:
    - unit: `spir-dump-parse`: every output line matches a regex from the spec table
    - unit: `dis-golden`: byte-exact text for the example TUs
    - unit: `dis-deterministic`: two runs and a map-reordered TU give identical bytes
    - integration: `dis-cmd`: file and stdout output, error for a bad input
    - integration: `dis-corpus`: `span dis` succeeds on every corpus program
  - evidence:
    - `scripts/run_in_docker.sh make test`
- [x] M5: `span as`, `Equivalent`, and the round trip
  Write the assembler, `Equivalent`, `span as`, and the fuzz target. Prove the round trip on the corpus and the dev benchmarks. Touches `span/pkg/spir`, `span/pkg/cmdline`, `span/test/ir`.
  - reads: RD5, DD6, DD4, DD5
  - tests:
    - unit: `as-errors`: a table of malformed texts gives the exact `file:line:col: message`
    - unit: `equivalent-detects-diffs`: each mutated field is reported
    - unit: `as-fixed-point`: `dis(as(dis(x)))` equals `dis(x)` on the example TUs
    - unit: `fuzz-assemble`: the seed corpus runs in `go test`; no panic
    - integration: `as-dis-roundtrip`: load, `dis`, `as`, `Equivalent` on every corpus program
    - integration: `as-dis-roundtrip-dev-bench`: the same on the three dev outputs
    - integration: `as-output-verifies`: `span as` output passes `span load --check` and `span verify`
  - evidence:
    - `scripts/run_in_docker.sh make test`; `cd span && go test ./pkg/spir -fuzz=FuzzAssemble -fuzztime=60s` in the container
- [x] M6: Editor
  Implement the editor and its commit rules against the verifier. Touches `span/pkg/spir`.
  - reads: RD6, DD7, DD4
  - tests:
    - unit: `edit-insert-delete`: insert, replace, delete an instruction; the TU verifies clean
    - unit: `edit-split-merge`: split and merge blocks; the CFG edges and labels stay right
    - unit: `edit-new-entities`: new temporaries, locals, and labels are well formed and named
    - unit: `edit-callsite-consistency`: inserting or deleting a call updates the call-site table
    - unit: `edit-invalid-rejected`: an invalid edit returns an error and the TU is unchanged
  - evidence:
    - `cd span && go test ./pkg/spir/...`
- [x] M7: Pass pipeline, reference passes, `span opt`
  Add the `Pass` interface, registry, `Pipeline`, the three passes, and `span opt`. Touches `span/pkg/transform`, `span/pkg/cmdline`, `span/test/transform`.
  - reads: RD7, DD8, DD7
  - tests:
    - unit: `pass-nop-removal`, `pass-unreachable-removal`, `pass-label-cleanup`: each pass changes what it should and nothing else
    - unit: `pipeline-verify-each`: a deliberately broken test pass is reported by name
    - integration: `opt-cmd`: `.spir.pb` and `.spirt` input, output, flags
    - integration: `opt-corpus-idempotent`: on the corpus, `opt` verifies clean and a second run changes nothing
  - evidence:
    - `scripts/run_in_docker.sh make test`
- [x] M8: `span viz`
  Stabilize the CFG DOT output and add the call graph with call-site labels; add `span viz`. Touches `span/pkg/spir`, `span/pkg/cmdline`, `span/test/ir`.
  - reads: RD8, DD9
  - tests:
    - unit: `cfg-dot-golden`: byte-exact DOT for if, loop, and switch examples
    - unit: `callgraph-dot-golden`: byte-exact DOT with a direct, an indirect, and an external call
    - unit: `viz-deterministic`: two runs give identical bytes
    - integration: `viz-cmd`: `--cfg`, `--callgraph`, `--func`, unknown function error
    - integration: `viz-after-opt`: viz works on an optimized TU
    - integration: `viz-render-optional`: `--render svg` works with Graphviz and only warns without it
  - evidence:
    - `scripts/run_in_docker.sh make test`
- [x] M9: Retire old dumps, e2e, and the coverage gate
  Show the user the list of old dump flags and code, then remove it; move tests, docs, and prompts to the new commands; add the e2e and the final gates. Touches `span/pkg/spir`, `span/pkg/cmdline`, `span/test/ir`, `test/e2e`, `docs/`, `prompts/human-verif.md`, `README.md`, dev-guides.
  - reads: RD9, RD10, RD11, DD10, DD11, DD12
  - tests:
    - integration: `dis-covers-old-dumps`: each section of the old Markdown dump has a counterpart in `span dis` (checked before removal)
    - integration: `old-dump-flags-removed`: the removed flags are rejected as unknown
    - integration: `coverage-target-met`: `make go-cov` meets 90% new and 80% old
    - e2e: `ir-pipeline-e2e`: `test/e2e/ir_pipeline.test` runs `slang`, `dis`, `as`, `verify`, `opt`, and `analyze`, and the analysis result equals the direct run
    - e2e: `ir-container-make-test`: `make test` and `make dev-suite` pass in the container
    - integration: `linker-unchanged`: `git diff` of `span/pkg/spir/linker.go` is empty
  - evidence:
    - `scripts/run_in_docker.sh make test dev-suite go-cov`
- [x] M10: Cleanup: dead code removal and minor IR fixes (user request 2026-12-11)
  Remove code with no non-test user and fix the small open defects from `docs/spir-quirks.md`; leave `botbot` and new analyses to `span-v1-engine`, and the linker to the user (CONV9). Touches `span/pkg/spir`, `span/pkg/cmdline`, `span/pkg/transform`, `scripts/dev-suite.sh`, `docs/`.
  - reads: RD9, RD10
  - tests:
    - integration: `dead-code-removed`: the removed symbols are gone (grep) and `go vet`, `make test`, `make dev-suite` pass
    - unit: `defect-fixes`: a failing test first for each fix (HasDeref operand, ReplaceWithPointee, FunctionsSorted tie-break, ConstructCFG self-targeting branch, NewEditor graph-only sentinel error)
    - integration: `coverage-target-met`: `make go-cov GO_COV_GATE=1` still passes
  - evidence:
    - `scripts/run_in_docker.sh make test dev-suite go-cov`

# Next Steps

1. `resume-work` (Complete path) for any later fix, then `mark-completed` again. Missing `artifacts/guide-for-users.md`: run `create-guide`.
2. Minor-fix runway. Read first: `docs/spir-quirks.md` (open defects and quirks) and `span/pkg/spir/dev-guide.md` (16 rules). Fastest checks, in the container (`scripts/run_in_docker.sh bash -lc "cd span && ..."`): `go test ./pkg/spir/... ./pkg/transform/... ./pkg/cmdline/...`; full gate `scripts/run_in_docker.sh make test dev-suite go-cov GO_COV_GATE=1`; `scripts/check_repo_hygiene.sh`. Safest first edit targets: docs and quirk entries, then a new pass in `span/pkg/transform` (uses only the exported editor API), then `span/pkg/cmdline` flags.
3. Left open on purpose: linker defects OD1 to OD7 (user, CONV9); `botbot` assertion at `span/pkg/analysis/analyze.go:447` and new analyses (`span-v1-engine`); `Editor.Commit` verifies the whole TU (OD22, scoping gains at most 1.3x; `span opt` on hmmer xtu 46.6 s); convert time still 6% to 61% above pre-IR on 5 of 9 rows (OD35); global-init function name left as is (N16).
