# Design Decisions

## DC01: Dev container is the single environment
- level: design-choice
- chosen: Build and test inside the dev container (Linux, LLVM 19). Scripts wrap `docker run`. Go-only unit tests may also run natively.
- why: The Makefile and `slang` assume `/usr/lib/llvm-19`; the host is macOS arm64 with no `protoc`.
- alternatives:
  - Support native macOS and the container: two paths to keep green.
  - Native macOS only: breaks the existing Makefile.

## DC02: Fix the Makefile to match `.devcontainer/`
- level: implementation-detail
- chosen: Point `docker-build` and `docker-run` at `.devcontainer/` (Dockerfile build context) instead of the missing `docker/`, and make `scripts/run_in_docker.sh` build the image if absent and not force a TTY when none exists.
- why: The repo has `.devcontainer/` only; `docker-build` fails today.
- alternatives:
  - Recreate a `docker/` directory: duplicates the Dockerfile.

## DC03: Dev suite is bzip2, sjeng, and hmmer plus the unit suite
- level: design-choice
- chosen: `401.bzip2`, `458.sjeng`, and `456.hmmer` from `not-for-git/spec-2006-c-lang`.
- why: The user chose them from the SPEC 2006 C set: small-to-medium sizes and varied pointer and loop styles.
- alternatives:
  - `401.bzip2`, `458.sjeng`, `464.h264ref`: heavier on structs and function pointers.
  - `429.mcf`, `401.bzip2`: fastest, least coverage of call patterns.

## DC04: Coverage target is measured first, then 80%
- level: implementation-detail
- chosen: Record the `go test -cover` baseline for `span/cmd/span` and `span/pkg/cmdline`, then require 80% line coverage for those packages.
- why: The user chose "measure first, then 80%". Layers differ, so the target stays local to this sibling.
- alternatives:
  - A fixed 70% or 90% now: arbitrary before the baseline is known.

## DC05: One-line commands stay `make` commands; scripts only for multi-step logic
- level: design-choice
- chosen: Every goto action is a `make` target. A one-line command is documented in the usage doc, not wrapped in a script. A script exists only when the logic has several steps (the container wrapper, the hygiene check, the dev-suite run), and a `make` target still fronts it.
- why: The user said one-line `make` commands do not become scripts on their own; they are documented. One interface avoids drift between scripts and the Makefile.
- alternatives:
  - A script per goto action (setup, quick test, dev suite): duplicates one-line commands.
  - Standalone scripts with their own logic: two paths to maintain.

## DC06: Project-shape dev-guides are the final step
- level: design-choice
- chosen: M6 writes the repo-root `dev-guide.md` and one short `dev-guide.md` per main directory (`span/`, `slang/`, `scripts/`, `docs/`, `tools/`), and refreshes the existing `.dev-notes/` guides only where their facts changed. It does not edit `.agents/dev-guide.md`, which the playbook syncs.
- why: The user asked for the dev-guides to explain the project's shape for future agent sessions, after everything works.
- alternatives:
  - Root guide only: deep directories stay unexplained.
  - Put the shape in `README.md`: `README.md` has unrelated user edits.

## DC07: Dev-guides are agent docs, force-added, outside the README index
- level: design-choice
- chosen: The new `dev-guide.md` files are agent documentation. They are added with `git add -f`, because the user's global gitignore ignores that name. The README index does not list or link them.
- why: The user said dev-guides are mostly for agents and must not mix with the human docs. The user chose force-add so every clone and agent session has them.
- alternatives:
  - Keep them local: other clones and agent sessions would lack the project shape.
  - A `!dev-guide.md` exception in the repo `.gitignore`: changes ignore rules for the whole repo.

## DC08: README index section, maintained with every doc
- level: design-choice
- chosen: One `## Documentation index` section in the root `README.md` lists each human doc (for users and developers) with a one-line description, grouped by area. A check compares the index to the tracked human-doc list. Dev-guides are excluded (DC07).
- why: The user wants the reader to follow all documentation from the root README. A check keeps the index from drifting.
- alternatives:
  - A separate `docs/index.md` linked from the README: one more hop.

## DC09: Four test tiers with fixed homes; e2e is its own tier
- level: design-choice
- chosen: unit (`*_test.go`), slang lit (`slang/test`), span lit (`span/test` with suites `ir`, `analyze`, `transform`), and e2e (`test/e2e`). Each has a `make` target.
- why: The user asked for slang tests, span tests, and e2e tests covering many aspects. The user wants span lit to hold SPIR IR lits, analysis lits, and transformation lits (testing the transformations the Lerner and cascading approaches use, not those approaches).
- alternatives:
  - Keep the current mixed `span/test` layout: tests have no clear home.
  - Treat `span/test/analyze` as the e2e tier: it already runs from C, but it tests one analysis at a time and is not a whole-pipeline tier.

## DC10: e2e uses lit and FileCheck
- level: implementation-detail
- chosen: e2e cases are `.c` files with `RUN` and `CHECK` lines, run by the existing lit runner.
- why: `slang/test` and `span/test` already use lit and FileCheck; reuse avoids a second harness.
- alternatives:
  - A Go e2e harness: a second way to write cases.

## DC11: Tracked benchmark manifest
- level: implementation-detail
- chosen: A tracked `bench/manifest.tsv` lists benchmarks by name, path under `not-for-git/`, class, and build hint. The dev-suite run reads it.
- why: One place says which program belongs to which suite, with no benchmark data in git.
- alternatives:
  - Hard-code program names in scripts: drift and hidden suite membership.

## DC12: `span` invokes `slang`
- level: design-choice
- chosen: The `span` driver runs the `slang` binary (`span slang ...`), and `span analyze <file.c>` runs `slang` first. Scripts, e2e tests, and benchmark runs call only `span`.
- why: The user said `span` is the driver and can also invoke `slang`; one entry point replaces the per-benchmark scripts that called `clang` and the old Python `span`.
- alternatives:
  - Scripts call `slang` and `span` separately: two entry points to keep in sync.

## DC13: Benchmark layout decided from `401.bzip2`
- level: design-choice
- chosen: Each benchmark folder holds `src/` (sources and headers only), `compile_commands.json` (one entry per translation unit with its flags), and `out/` (generated, disposable: `spir/`, `results/`, `logs/`). Per-benchmark shell scripts, `files.txt`, and `includes.txt` go away; `span` plus the compile database replace them. Old outputs and scripts move to `not-for-git/misc/legacy-spec-2006/<benchmark>/`.
- why: The old `files.txt` and `includes.txt` hold what a compile database holds, and `slang` already takes `-p compile_commands.json`. The user asked the agent to decide the layout from `401.bzip2` and repeat it.
- alternatives:
  - Keep per-benchmark scripts and port them to the new `span`: ten copies of the same logic.
  - Delete the old outputs: the user prefers moving to `misc/`.

## DC14: Shared corpus with thin per-tier wrappers
- level: design-choice
- chosen: One corpus `test/programs/<category>/<name>.c` of pure C. Each tier has thin `.test` files with its own `RUN` and `CHECK` lines and a `%corpus` substitution. A shared `test/lit.common.py` holds tool discovery and substitutions; `test/tools/gen_spir.sh` holds the multi-step compile-database-plus-`slang` command that most wrappers use.
- why: The user wants the C programs shared between `slang` and `span` tests (except tests that use SPIR directly). Expectations differ per tier, so they stay in the tier's wrapper. The `span` `load` suite already shares the `slang` corpus through wrappers and a manifest; this makes that pattern the rule and removes the manifest.
- alternatives:
  - Keep the corpus in `slang/test` and let others reference it: couples `span` and e2e tests to the `slang` directory.
  - Separate copies per tier: drift and double maintenance.
  - A custom lit format that pairs each program with `.check` files: less boilerplate but a new harness to maintain.

## DC15: Legacy `slang/test/src` is dropped or ported per audit
- level: implementation-detail
- chosen: The audit (13 covered, 22 to port into 17 new files) is confirmed. The 24 `*.results.py` files move to `not-for-git/misc/legacy-slang-test-src/` before removal. Six programs covered only at IR level seed analysis cases later.
- why: The user accepted the audit and asked to keep the old expected results by moving them to `misc/`.
- alternatives:
  - Drop the result files with the directory: loses the only old expected analysis results.

