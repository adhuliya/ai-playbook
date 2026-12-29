# Requirement Definition

## Problem: Clean, single-environment test and build infrastructure for SPAN

Some work on SPAN is done, but the repo is unorganized. The Makefile refers to a `docker/` directory that does not exist (the container setup is in `.devcontainer/`). Test tiers are mixed: Go tests under `span/`, lit tests in `span/test` and `slang/test`, and no benchmark run script. Stray files sit at the repo root and in `misc/`. Benchmarks (7.7 GB) live in `not-for-git/` with unneeded folders. The `span` driver (`span/cmd/span`, about 500 lines) has no reviewed subcommand structure or config tests. Later siblings (cross-TU `slang`, IR, engine, contexts, approaches, benchmarks) need a clean repo, one reliable environment, clear test tiers with documented commands, a dev suite, project-shape dev-guides, and a stable driver to build on.

## RD1: Clean, inventoried repo
- kind: internal-behavior
- Take stock of finished work. Remove stray build output, logs, and scratch files from tracked paths after the user confirms each group.
- No tracked path is under `not-for-git/`. Only `not-for-git/spec-2006-c-lang` is used. The user has moved `spec-2017` and `spir-spec2017` into `not-for-git/misc/`; the repo does not touch or refer to `misc/`.
- Every test and benchmark program is inventoried with its test format in one tracked inventory document.
- `slang/test/src` holds legacy cases for the old Python `span` (35 C programs with `.results.py`, `.spanir`, `.plist`, and log files; 152 tracked files). Each program is checked against the current `slang/test` folders. A program whose feature the folders already cover is dropped; a program that covers something new is ported into the matching category in the current test format. The legacy directory is then removed after the user confirms the list.

## RD2: Single, maintainable build and test environment
- kind: software-interface
- One documented environment, the dev container (Linux, LLVM 19), builds `slang` and `span` and runs all tests.
- The Makefile container targets and `scripts/run_in_docker.sh` match the repo (`.devcontainer/`).
- `make test` passes in the container.

## RD3: Clear test tiers and documented commands
- kind: software-interface
- Each tier has its own home and one `make` command (`test-unit`, `test-slang`, `test-span`, `test-e2e`, and the dev-suite run for benchmarks); `make test` runs the four test tiers.
  - unit: Go tests next to the code.
  - slang lit: `slang/test`.
  - span lit: `span/test`, in three suites: `ir` (SPIR load, link, and dump), `analyze` (the analyses), and `transform` (the program transformations that the Lerner and cascading approaches use, tested only as transformations, not as approaches).
  - e2e: `test/e2e` (RD9).
- Each goto action (setup, quick test, dev suite) is a `make` target. A one-line `make` command is not wrapped in a script; the usage doc lists it with a one-line description. A script exists only for multi-step logic that does not fit a one-line command.
- Every existing test moves into its tier's home. An existing test is extended or moved, never weakened.

## RD4: Driver structure and configuration
- kind: end-user-interface
- `span/cmd/span` has a reviewed subcommand structure: each subcommand is a thin wiring over a library package.
- `span` is the one driver and can also invoke `slang`: `span slang ...` runs the `slang` binary, and `span analyze` on a C source file runs `slang` first. Scripts and tests call `span`, not `slang`, for the full pipeline.
- Flags parse and override defaults. Build-time settings are used only for fixed choices.

## RD5: Dev suite
- kind: internal-behavior
- The dev suite is the unit suite plus three medium-sized SPEC programs: `401.bzip2`, `458.sjeng`, and `456.hmmer` (user-confirmed).
- One command runs the dev suite. A failing benchmark becomes a small unit or lit test before the fix.

## RD6: Strong tests
- kind: internal-behavior
- This sibling's suite is green with unit tests per part, integration tests per boundary, and an e2e.
- Coverage is measured with `go test -cover` for the driver and command-line packages. The baseline is recorded first, then the target is 80% line coverage for those packages.

## RD7: Project-shape dev-guides
- kind: internal-behavior
- As the last step, once everything above works and you have confirmed it, the project's `dev-guide.md` files describe the shape of the project for future agent sessions: layers, directories, build and test commands, the environment, the dev suite, and the benchmark rule.
- The playbook-synced `.agents/dev-guide.md` is not edited.
- Dev-guides are for agents. They are force-added to git (the user's global gitignore ignores `dev-guide.md`) so future agent sessions in any clone have them.

## RD8: README index of all docs
- kind: end-user-interface
- The root `README.md` and its index serve both users and developers. The index lets a reader follow the documentation from the README: the usage doc, the test inventory, per-directory READMEs, and `docs/` files (not `.dev-notes/`, which git ignores). Dev-guides are agent documentation and are not linked or listed there.
- Every link in the index resolves, and every tracked human doc (for users and developers) appears in it (dev-guides excluded). A new doc gets an index entry in the same change.
- The user's existing uncommitted edits in `README.md` stay as they are; only the index section is added.

## RD9: End-to-end tier
- kind: software-interface
- `test/e2e` holds thin test files, each running a program from the shared corpus (RD12) and stating the expected results. The runner takes a C program, runs `span` (which invokes `slang`) with the analyses, and checks the results.
- Cases cover many aspects of the pipeline: each of the four analyses, intra and inter modes, and a multi-file program. The suite starts with one case per analysis, one interprocedural case, and one multi-file case; later siblings add cases as they land features.
- The span lit suites test one component at a time; e2e tests the whole path from C source to analysis results.

## RD10: Benchmark manifest
- kind: internal-behavior
- A tracked manifest lists each benchmark: name, path under `not-for-git/`, class (`dev` or `full`), and how to build it. No benchmark source or output enters git (CONV1).
- The dev suite is the manifest entries of class `dev`. The `span-v1-bench` sibling later fills the `full` class.

## RD11: Benchmark layout in `not-for-git/spec-2006-c-lang`
- kind: internal-behavior
- The benchmark folders still refer to the old Python `span` (`pypy3 span diagnose`, the `debug.SlangGenAst` checker, `.spanir` files, per-benchmark shell scripts). Each folder is refactored to one layout that the current `span` driver uses.
- The agent refactors `401.bzip2` first and decides the layout from it, then applies the same layout to the other ten benchmarks.
- Stale outputs of the old tool (old IR files, reports, logs, preprocessed `*.c.c` copies, object files) are moved to `not-for-git/misc/` (not deleted) and never referenced again.

## RD12: Shared test programs
- kind: software-interface
- The C programs used by tests live once, in `test/programs/<category>/`, as pure C (a short what/why comment, no `RUN` or `CHECK` lines). Categories follow the current `slang/test` folders (`agg`, `call`, `ctrl`, `expr`, `ptr`, `switch_case`, `globals`, `multi`).
- The `slang` lit tests, the `span` lit `ir` and `analyze` suites, and the e2e tier use these programs through thin per-tier test files (`*.test`) that hold that tier's `RUN` and `CHECK` lines and refer to `%corpus/<category>/<name>.c`. A tier tests only the programs it needs.
- `span` lit tests that start from SPIR directly keep their own SPIR inputs under `span/test/ir/spir/`; they do not use the corpus.
- The `slang` and `span` lit configs share one common config (tool discovery and substitutions).
- A check fails on a wrapper that points at a missing program and on a program that no wrapper uses.

