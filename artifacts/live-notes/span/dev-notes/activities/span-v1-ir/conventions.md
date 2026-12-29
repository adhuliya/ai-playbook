# Conventions

## CONV1: Benchmarks stay out of git
- SPEC and other benchmark data live only in `not-for-git/`.
- No script, test, or tool copies benchmark sources or outputs into tracked paths. Golden files hold only small corpus programs.
- Delete a `not-for-git/` folder only after the user confirms it. `not-for-git/misc/` is the user's archive; do not touch it.

## CONV2: Layered, test-first-small build
- Build one part at a time (verifier, text, assembler, editor, passes, viz); each is tested before the next stacks on it. Order in `agent-activity.md` is the dependency order.
- A failure on a benchmark or a corpus program becomes a small unit or lit test before it is fixed.

## CONV3: Go style, interfaces, and tests
- Follow standard Go practice and SOLID; hide details behind small interfaces. Drop an interface only for a measured efficiency gain. Components are libraries; `span/cmd/span` and `cmdline` only wire them.
- Go unit tests sit next to the code (`*_test.go`). Thin lit tests live in `span/test`. A C program used by a test lives once in `test/programs/` and is reached through `%corpus`.
- Extend an existing test before adding a new one. Never weaken an existing assertion. Golden files are regenerated only on purpose and reviewed in the diff.
- The sibling ends with a green suite at its coverage gates (DD11).

## CONV4: Everything runs in the container
- Build, test, benchmark, protoc, and coverage commands run as `scripts/run_in_docker.sh <command>`. Never install into the host or the image by hand.

## CONV5: Make is the command interface
- A one-line command is a documented `make` target. A script is for multi-step logic only, and a `make` target fronts it.
- Every new human doc gets an entry in the `README.md` documentation index in the same change. Dev-guides are agent docs and stay out of the index. `docs/test-inventory.md` counts are kept by the hygiene check.

## CONV6: One driver
- Every new tool is a `span` subcommand: a row in `cmdline.Subcommands` with its own config struct and file. No new binary.

## CONV7: Commit stable work at checkpoints
- Commit stable changes at each logical checkpoint (a checked milestone, a green layer). Stable means the relevant tests pass.
- This rule is the user's standing approval to commit; it replaces the per-commit `approve-commit` gate of `dev-git`. Follow the rest of `dev-git`: title and body style, user as author, no agent co-author.
- Stage only files that belong to the checkpoint. Never stage unrelated user edits (`misc/notes.txt`, `AGENTS.md`, the user's `README.md` and `docs/xtu.md` edits), secrets, or anything under `not-for-git/`.
- Never push, amend, force, or rebase unless the user asks.

## CONV8: Confirm before deleting
- Ask the user before deleting a tracked file group, tracked code (such as the old dump code in M9), or anything under `not-for-git/`. Show the list first.

## CONV9: The linker and `slang` output are not touched
- Do not edit `span/pkg/spir/linker.go` or change what `slang` emits. Record findings instead (DC13). Generated proto files change only through `make gen-proto`.

## Setup, build, test and install notes
- setup: dev container `span-dev` (`make docker-build`, about 5 minutes uncached). `scripts/run_in_docker.sh [cmd...]` runs a command with the repo mounted at `/span`; it builds the image when missing. Go 1.25, `protoc`, and Graphviz `dot` are in the image.
- build: `scripts/run_in_docker.sh make span slang`; `make gen-proto` regenerates Go, C++, and Python from `span/pkg/spir/spir.proto`.
- test: `scripts/run_in_docker.sh make test-unit` (Go), `make test-span` (lit, `span/test`), `make test-slang`, `make test-e2e`, all: `make test`. Quick Go loop: `cd span && go test ./pkg/spir/... ./pkg/transform/... ./pkg/cmdline/...`.
- benchmarks: `scripts/run_in_docker.sh make dev-suite` (`401.bzip2`, `456.hmmer`, `458.sjeng`; outputs in `<bench>/out/` under `not-for-git/spec-2006-c-lang`).
- coverage: `scripts/run_in_docker.sh make go-cov` (added in M1). Baseline before this activity: `span/pkg/spir` 56.2%, `span/pkg/cmdline` 86.1%, whole packages including generated and linker code.
- check: `scripts/check_repo_hygiene.sh`.
- install: none; binaries are `span/bin/span` and `slang/built/slang`.
