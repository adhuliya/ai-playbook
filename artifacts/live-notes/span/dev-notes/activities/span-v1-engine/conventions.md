# Conventions

## CONV1: Benchmarks stay out of git
- SPEC and other benchmark data live only in `not-for-git/`.
- No script, test, or tool copies benchmark sources or outputs into tracked paths. Golden files hold only small corpus programs.
- Delete a `not-for-git/` folder only after the user confirms it. `not-for-git/misc/` is the user's archive; do not touch it.

## CONV2: Layered, test-first-small build
- Build one part at a time (contract, toolkit, then one analysis per milestone); test each before the next stacks on it.
- Write the failing test first. A failure on a benchmark becomes a small unit or lit test before it is fixed.
- Expected facts in tests are derived by hand from the program, not copied from the output.

## CONV3: Go style, interfaces, and tests
- Follow standard Go practice and SOLID; hide details behind small interfaces. Drop an interface only for a measured efficiency gain. Components are libraries; `cmdline` only wires them.
- Go unit tests sit next to the code (`*_test.go`). Thin lit tests live in `span/test/analyze`. A C program used by a test lives once in `test/programs/` and is reached through `%corpus`.
- Extend an existing test before adding a new one. Never weaken an existing assertion.
- The sibling ends with a green suite at its coverage gates (DD9).

## CONV4: Everything runs in the container
- Build, test, benchmark, and coverage commands run as `scripts/run_in_docker.sh <command>`. Never install into the host or the image by hand.

## CONV5: Make is the command interface
- A one-line command is a documented `make` target; a script is for multi-step logic only, fronted by a `make` target.
- Every new human doc gets an entry in the `README.md` documentation index in the same change. Dev-guides are agent docs and stay out of the index. `docs/test-inventory.md` counts are kept by the hygiene check.

## CONV6: Audit first, reuse first
- Read the existing code of the layer before changing it; existing work counts toward the scope. Extend an existing lattice, base type, or client before adding a new one.

## CONV7: Commit stable work at checkpoints
- Commit stable changes at each logical checkpoint (a checked milestone, a green layer). Stable means the relevant tests pass.
- This rule is the user's standing approval to commit; it replaces the per-commit `approve-commit` gate of `dev-git`. Follow the rest of `dev-git`: title and body style, user as author, no agent co-author.
- Stage only files that belong to the checkpoint. Never stage unrelated user edits (`misc/notes.txt`, `docs/xtu.md`, `AGENTS.md`), secrets, or anything under `not-for-git/`.
- Never push, amend, force, or rebase unless the user asks.

## CONV8: Confirm before deleting
- Ask the user before deleting a tracked file group or tracked code, or anything under `not-for-git/`. Show the list first. When the user is away, prepare a proposal in `artifacts/` and continue only the non-removal work.

## CONV9: Files this sibling does not touch
- Do not edit `span/pkg/spir/linker.go`, `span/pkg/spir/spir.proto`, generated proto files, or what `slang` emits. Record findings instead.
- Do not redesign `run_ipa.go`, `callstrings.go`, `span.go`, `lerners.go`, or `cascading.go` (DD1). The new interface forces a port of them (DC11): keep it minimal, record it, and keep their tests green. Retiring any of them needs the user's approval (CONV8).
- A change in `span/pkg/spir` is only a small accessor, with a test, and is recorded in the journal.

## CONV10: Code and comments stand alone
- Code, comments, docs, and test names do not mention activity IDs, milestone numbers, or the activity slug.
- Comments are at review level: a header per file, short why-comments, and a contract on each exported function.
- Lit test headers use `// What:`, `// Why:`, `// Expect:`.

## Setup, build, test and install notes
- setup: dev container `span-dev` (`make docker-build`, about 5 minutes uncached). `scripts/run_in_docker.sh [cmd...]` runs a command with the repo mounted at `/span` and execs its arguments directly (wrap a compound command in `bash -lc "..."`). The image has Go 1.25, `protoc`, Graphviz `dot`, `grep` (no `rg`).
- build: `scripts/run_in_docker.sh make span slang`.
- test: `scripts/run_in_docker.sh make test-unit` (Go), `make test-span` (lit, `span/test`), `make test-slang`, `make test-e2e`; all: `make test`. Quick Go loop: `scripts/run_in_docker.sh bash -lc "cd span && go test ./pkg/analysis/... ./pkg/clients/..."`.
- benchmarks: `scripts/run_in_docker.sh make dev-suite` (`401.bzip2`, `456.hmmer`, `458.sjeng`; outputs under `not-for-git/spec-2006-c-lang/<bench>/out/`).
- coverage: `scripts/run_in_docker.sh make go-cov` (`GO_COV_GATE=1` enforces). New basenames go in `scripts/go-cov-new.txt`.
- check: `scripts/check_repo_hygiene.sh` on the host.
- Do not run `go fmt` or `go mod tidy` in a test target.
- install: none; binaries are `span/bin/span` and `slang/built/slang`.
