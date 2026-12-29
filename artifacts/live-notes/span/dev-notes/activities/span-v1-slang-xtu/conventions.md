# Conventions

## CONV1: Benchmarks stay out of git
- SPEC and other benchmark data live only in `not-for-git/`.
- No script, test, or tool copies benchmark sources or outputs into tracked paths.
- Delete a `not-for-git/` folder only after the user confirms it. `not-for-git/misc/` is the user's archive; do not touch it.

## CONV2: Layered, test-first-small build
- Build one layer at a time; test each before the next stacks on it.
- A benchmark failure becomes a small lit test (a program in `test/programs/xtu/`) before it is fixed.

## CONV3: Tests use the existing layout
- Lit tests live in `slang/test` and `test/e2e`; Go unit tests sit next to the code. A C program used by a test lives once in `test/programs/` and is reached through `%corpus`.
- Extend an existing test before adding a new one. Never weaken an existing assertion.
- The sibling ends with a green suite at its coverage target (DD5).

## CONV4: Everything runs in the container
- Build, test, benchmark, and coverage commands run as `scripts/run_in_docker.sh <command>`. Never install into the host or the image by hand.

## CONV5: Make is the command interface
- A one-line command is a documented `make` target. A script is for multi-step logic only, and a `make` target fronts it.
- Every new human doc gets an entry in the `README.md` documentation index in the same change. Dev-guides are agent docs and stay out of the index.

## CONV6: One driver
- `slang` is the only new tool surface; `span slang` passes its flags through. No new binary and no new `span` subcommand for this layer.

## CONV7: Commit stable work at checkpoints
- Commit stable changes at each logical checkpoint (a checked milestone, a green layer). Stable means the relevant tests pass.
- This rule is the user's standing approval to commit; it replaces the per-commit `approve-commit` gate of `dev-git`. Follow the rest of `dev-git`: title and body style, user as author, no agent co-author.
- Stage only files that belong to the checkpoint. Never stage unrelated user edits (`misc/notes.txt`, `AGENTS.md`, the user's `README.md` edits), secrets, or anything under `not-for-git/`.
- Never push, amend, force, or rebase unless the user asks.

## CONV8: Confirm before deleting
- Ask the user before deleting a tracked file group or anything under `not-for-git/`. Show the list first.

## Setup, build, test and install notes
- setup: dev container `span-dev` (`make docker-build`, about 5 minutes uncached). `scripts/run_in_docker.sh [cmd...]` runs a command with the repo mounted at `/span`; it builds the image when missing.
- build: `scripts/run_in_docker.sh make slang span` (`make gen-proto` needs `protoc`, in the container). `make slang-dbg` for a debug build.
- test: `scripts/run_in_docker.sh make test-slang` (lit, `slang/test`); `make test-e2e`; `make test-unit`; all tiers: `make test`.
- benchmarks: `scripts/run_in_docker.sh make dev-suite` (`401.bzip2`, `456.hmmer`, `458.sjeng` of `bench/manifest.tsv`; sources in `not-for-git/spec-2006-c-lang`).
- coverage: `scripts/run_in_docker.sh make slang-cov` (builds `slang/built-cov`, runs the lit suite on it, writes `slang/built-cov/report.txt`; set `SLANG_COV_MIN=85` to gate the new `slang/src/xtu*.cpp` code; baseline 44.60% of `slang/src`).
- check: `scripts/check_repo_hygiene.sh`.
- install: none; binaries are `span/bin/span` and `slang/built/slang`.
