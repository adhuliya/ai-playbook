# Conventions

## CONV1: Benchmarks stay out of git
- SPEC and other benchmark data live only in `not-for-git/`.
- No script, test, or tool copies benchmark sources or outputs into tracked paths.
- Delete a `not-for-git/` folder only after the user confirms it. `not-for-git/misc/` is the user's archive: write there only when moving old files out of a benchmark, and never refer to it.

## CONV2: Layered, test-first-small build
- Build one layer at a time; each layer is tested before the next stacks on it.
- Test on small programs with extensive unit tests. Day-to-day runs use the dev suite. A benchmark failure becomes a small unit or lit test before it is fixed.

## CONV3: Go style and interfaces
- Follow standard Go practice and SOLID; hide details behind small interfaces.
- Each component is a reusable library; `span/cmd/span` only wires them.

## CONV4: Tests use the existing layout
- Go unit tests sit next to the code (`*_test.go`). Lit tests live in `span/test` and `slang/test`.
- Extend an existing test before adding a new one. Never weaken an existing assertion.

## CONV10: Shared test programs
- A C program used by a test lives once in `test/programs/`. A tier's test file refers to it with `%corpus`; never copy a program body into a second test.

## CONV5: One driver, configurable
- Every tool is a `span` subcommand; no separate binaries for new tools.
- Behavior is set by command-line flags; build-time settings only for fixed choices.

## CONV6: Commit stable work at checkpoints
- Commit stable changes at each logical checkpoint (a checked milestone, a green layer). Stable means the relevant tests pass.
- This rule is the user's standing approval to commit; it replaces the per-commit `approve-commit` gate of `dev-git`. Follow the rest of `dev-git`: title and body style, user as author, no agent co-author.
- Stage only files that belong to the checkpoint. Never stage unrelated user edits (`misc/notes.txt`, `AGENTS.md`, and the user's existing `README.md` edits), secrets, or anything under `not-for-git/`. Stage the README index hunk alone with `git add -p`. Add new `dev-guide.md` files with `git add -f`.
- Never push, amend, force, or rebase unless the user asks.

## CONV7: Confirm before deleting
- Ask the user before deleting a tracked file group or anything under `not-for-git/`. Show the list first.

## CONV8: Make is the command interface
- One-line commands are `make` targets and are documented, not wrapped in scripts. A script is for multi-step logic only, and a `make` target fronts it.

## CONV9: README index stays complete
- Every new or moved human doc (for users or developers) gets an entry in the root `README.md` documentation index in the same change.
- Dev-guides are agent docs; keep them out of the index and out of the README and its index.

## Setup, build, test and install notes
- setup: dev container `span-dev`, built from `.devcontainer/Dockerfile`. `make docker-build` builds `span-dev` from `.devcontainer/Dockerfile` (about 5 minutes uncached). `make docker-run` and `scripts/run_in_docker.sh [cmd...]` run a command (or a shell) with the repo mounted at `/span`; the script builds the image when missing, keeps stdin open for pipes, and allocates a TTY only when it has one. `scripts/check_repo_hygiene.sh` also checks these targets.
- build: `make span`, `make slang`, `make gen-proto` (needs `protoc`; run in the container).
- test: `make test-span`, `make test-slang`, or `cd span && go test ./...`.
- install: none; binaries are `span/bin/span` and `slang/built/slang`.
