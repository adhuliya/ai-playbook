# Clean SPAN repo, single environment, test infrastructure, and dev suite

| Key | Value |
|---|---|
| status | Complete |
| kind | full |
| stage | design |
| conventions | ok |
| review-comments | on |
| continue | auto |
| slug | span-v1-infra |
| branch | none |
| base-branch | main |
| ticket | none |
| notes | |

# Goal

Give SPAN v1 a stable base: a clean, inventoried repo; one container environment where `make test` passes; four test tiers with fixed homes (unit, slang lit, span lit, e2e) and one documented command each, plus a benchmark manifest; a reviewed `span` driver structure with tested flags; a dev suite (unit suite plus `401.bzip2`, `458.sjeng`, `456.hmmer`) that one command runs; project-shape dev-guides for future agent sessions; and a documentation index in the root `README.md`.

# Scope

In: repo cleanup and inventory, `Makefile` and `scripts/` container and tier targets, `.devcontainer/` alignment, test inventory, the benchmark folder layout, a shared test-program corpus (`test/programs`) with a common lit config, the test layout and a new `test/e2e` tier, a benchmark manifest (`bench/manifest.tsv`), a refactored benchmark layout in `not-for-git/spec-2006-c-lang`, a usage doc for the `make` commands, `span/cmd/span` and `span/pkg/cmdline` structure and tests, the dev suite, the project's `dev-guide.md` files, and the documentation index section of `README.md`. Out: `not-for-git/misc/` (the user's archive; `spec-2017` and `spir-spec2017` live there), the user's existing uncommitted `README.md` edits (kept as they are), new scripts that only wrap a one-line `make` command, `.agents/dev-guide.md`, `slang` features, SPIR, analyses, benchmark comparison, and unrelated edits in `misc/notes.txt` and `AGENTS.md`.

# Background and Special Notes

- Facts found: the Makefile `docker-build` and `docker-run` use a missing `docker/`; `.devcontainer/` has the Dockerfile; `not-for-git/` holds `spec-2006-c-lang` (1.5 GB, still using the old Python `span` scripts and outputs) and `misc/` (the user's archive of `spec-2017`, `spir-spec2017`, and a copy of `spec-2006-c-lang`); `span/` has 176 Go test files in 655 Go files; the driver is about 500 lines; stray files exist at the root (`build/`, `dev_build.tmplog`, `.cache`) and in `misc/`.
- The host is macOS arm64; Docker 29 is installed. The image `span-dev` may need building first.
- Parent: `span-v1` (M1 maps to this activity).

# Current Design

See `spec-design.md`.

# Current Plan

Done. Nine steps ran in order: repo audit and cleanup; container targets; shared test corpus with thin wrappers; four test tiers with documented commands; driver structure and coverage; benchmark layout (`401.bzip2` first, user-confirmed, then the other ten); e2e tier and benchmark manifest; dev suite; dev-guides and README index. Each step has evidence in `agent-journal.md`.

# Milestones

- [x] M1: Repo audited, cleaned, and inventoried
  Cleaned tracked and stray files (user-confirmed groups), wrote `docs/test-inventory.md`, audited the 35 legacy `slang/test/src` programs. Touched the repo root, `misc/`, `scripts/`, `.gitignore`, `docs/`.
  - reads: RD1, DD2
  - tests: integration repo: `repo-hygiene-check`
  - evidence: `scripts/check_repo_hygiene.sh`
- [x] M2: Container targets work
  `docker-build` and `docker-run` use `.devcontainer/`; `scripts/run_in_docker.sh` builds the image when missing and works without a TTY.
  - reads: RD2, DD1
  - tests: integration: `docker-targets-resolve`
  - evidence: `make docker-build`
- [x] M3: Shared test programs and common lit config
  143 programs in `test/programs`, thin wrappers in `slang/test` and `span/test/ir/load`, `test/lit.common.py`, `test/tools/gen_spir.sh`; legacy `slang/test/src` removed (13 dropped, 22 ported to 17 programs).
  - reads: RD1, RD12, DD8, DD11
  - tests: integration: `corpus-wrappers-resolve`, `slang-suite-preserved`, `span-load-suite-preserved`
  - evidence: `scripts/run_in_docker.sh make test-slang test-span`
- [x] M4: Test layout, tier commands, and documented commands
  `span/test/{ir,analyze,transform}`, targets `test-unit`, `test-slang`, `test-span`, `docs/dev-usage.md`. Fixed 4 stale lattice tests; `test-span` no longer rewrites files.
  - reads: RD3, DD2, DD8, DD11
  - tests: integration: `tier-commands-run`, `span-lit-suites-present`, `usage-doc-targets-exist`
  - evidence: `scripts/run_in_docker.sh make test-unit test-slang test-span`; `scripts/check_repo_hygiene.sh`
- [x] M5: Driver structure and coverage
  Driver moved to `span/pkg/cmdline` (subcommand table, config structs, injectable `Env`); added `span slang` and `span analyze file.c`. Baseline coverage 0%; now `cmd/span` 100%, `pkg/cmdline` 86%.
  - reads: RD4, RD6, DD3, DD5
  - tests: unit driver: `config-flags`, `subcommand-table`, `slang-invocation`; integration: `coverage-target-met`
  - evidence: `scripts/run_in_docker.sh bash -c 'cd span && go test -cover ./cmd/span/... ./pkg/cmdline/...'`
- [x] M6: Benchmark layout refactored (all 11)
  Each benchmark in `not-for-git/spec-2006-c-lang` has `src/`, `compile_commands.json`, `out/`; old files archived in `not-for-git/misc/legacy-spec-2006/`. Per-benchmark flags and exclusions are in `artifacts/convert_bench.py`.
  - reads: RD1, RD11, DD10
  - tests: integration: `bench-layout-valid`
  - evidence: `scripts/run_in_docker.sh scripts/check_repo_hygiene.sh --bench`
- [x] M7: e2e tier and benchmark manifest
  `test/e2e` (7 cases: three analyses, unimplemented-analysis message, interprocedural, two multi-file; one XFAIL) and `bench/manifest.tsv` (three `dev` rows, no `full` rows).
  - reads: RD3, RD4, RD9, RD10, DD3, DD8, DD9
  - tests: integration: `e2e-suite-runs`, `bench-manifest-valid`
  - evidence: `scripts/run_in_docker.sh make test-e2e`
- [x] M8: Dev suite and e2e
  `make dev-suite` (`scripts/dev-suite.sh`): build, unit tests, then `slang`, `span load --check`, `span link --check` on `401.bzip2`, `456.hmmer`, `458.sjeng`.
  - reads: RD2, RD5, RD6, DD1, DD4, DD9, DD10
  - tests: integration: `dev-suite-runs`; e2e: `container-make-test`
  - evidence: `scripts/run_in_docker.sh make test`; `scripts/run_in_docker.sh make dev-suite`
- [x] M9: Dev-guides and README documentation index
  Six agent dev-guides (`dev-guide.md`, `span/`, `slang/`, `scripts/`, `docs/`, `tools/`, force-added) and the README `## Documentation index`; hygiene checks 8 and 9 enforce them.
  - reads: RD7, RD8, DD6, DD7
  - tests: integration: `dev-guide-paths-exist`, `readme-index-complete`
  - evidence: `scripts/check_repo_hygiene.sh`; `scripts/run_in_docker.sh make test`

# Next Steps

1. `resume-work` to reopen this activity for a fix.
2. Minor-fix runway:
   - Fastest checks: `scripts/check_repo_hygiene.sh` (seconds, host), then `scripts/run_in_docker.sh make test` (about 1 minute), then `scripts/run_in_docker.sh make dev-suite` (about 40 s).
   - Safest first edits: `docs/dev-usage.md` and `docs/test-inventory.md` (the hygiene check catches drift); add a case under `test/e2e` or `span/test/ir` using a program from `test/programs`.
   - Linker fix (planned for a later sibling): `span/pkg/spir/linker.go` `linkTwo`; the proof is `test/e2e/multi_file_cross_call.test`, whose `XFAIL` line is removed once it passes.
   - Adding a benchmark: extend `artifacts/convert_bench.py`'s table, convert, run `scripts/check_repo_hygiene.sh --bench <name>`, add a manifest row.
   - When a doc is added or moved, add its README index entry in the same change.
