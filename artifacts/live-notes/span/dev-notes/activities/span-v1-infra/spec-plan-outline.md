# Plan Outline

This activity makes the repo a stable base for the rest of SPAN v1. It audits the repo, cleans what you confirm, and writes one inventory of tests and benchmark programs. It then makes the dev container the one working environment and gives each test tier a single `make` command. The tests get four homes: unit tests, `slang` lit tests, `span` lit tests (suites for the IR, the analyses, and the transformations), and a new end-to-end suite that runs C programs through the whole pipeline. The tiers share one corpus of C programs; each tier keeps its own expectations in thin test files, and span lit tests that start from SPIR keep their own inputs. A usage doc lists the commands; a one-line command does not become a script. The benchmark folders are refactored for the current `span`, which also runs `slang`; `401.bzip2` goes first and sets the layout for the rest. A benchmark manifest names which programs belong to the dev suite and the full suite. After that it reviews the structure of the `span` driver and raises its test coverage to 80%. It then adds one command that runs the dev suite (the unit tests plus `401.bzip2`, `458.sjeng`, and `456.hmmer`) and runs `make test` in the container. The last step, after you confirm all of that works, writes the project's `dev-guide.md` files so future agent sessions know the shape of the project, and adds a documentation index of the docs for users and developers to the root `README.md` so a reader can follow them from it. The dev-guides are for agents and stay out of that index.

- Repo and environment (details: `agent-activity.md` M1-M2)
  - M1: audit, clean, and inventory the repo; you confirm each deletion group — parts: repo root, `misc/`, `scripts/`; tests: integration
  - M2: fix container targets and the Docker wrapper — parts: `Makefile`, `scripts/`, `.devcontainer/`; tests: integration
- Tests and driver (details: M3-M5)
  - M3: one shared corpus of C programs (`test/programs`) used by thin per-tier test files, a common lit config, and the legacy `slang/test/src` audited and removed — parts: `test/`, `slang/test`, `span/test`; tests: integration
  - M4: test layout in four tiers, one `make` command each, documented in a usage doc — parts: `Makefile`, `span/test`, `slang/test`, `docs/`; tests: integration
  - M5: driver structure (`span` also invokes `slang`), tested flags, coverage target — parts: `span/cmd/span`, `span/pkg/cmdline`; tests: unit, integration
- Benchmarks and e2e (details: M6-M7)
  - M6: refactor the benchmark folders to `src/`, `compile_commands.json`, `out/` — `401.bzip2` first, then the other ten; old Python-`span` scripts and outputs move to `not-for-git/misc/` — parts: `not-for-git/spec-2006-c-lang`; tests: integration
  - M7: e2e suite (C program in, analysis results out, run through `span`) and the benchmark manifest — parts: `test/e2e`, `bench/`, `Makefile`; tests: integration
- Dev suite and final steps (details: M8-M9)
  - M8: `make dev-suite` and `make test` in the container — parts: `Makefile`, `scripts/`, `docs/`; tests: integration, e2e `container-make-test`
  - M9: project-shape dev-guides and the README documentation index, written after you confirm M1-M8 — parts: `dev-guide.md` files, `README.md` index section; tests: integration `dev-guide-paths-exist`, `readme-index-complete`
- Decisions: the container is the only environment; `span` is the one driver and invokes `slang`; one-line commands stay `make` targets and are documented, with scripts only for multi-step logic; benchmarks are read in place from `not-for-git/` and listed in a tracked manifest; coverage is measured first, then held at 80% for the driver packages.
- More: `agent-activity.md` `# Current Plan`
