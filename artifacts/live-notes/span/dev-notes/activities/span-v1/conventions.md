# Conventions

## CONV1: Benchmarks stay out of git
- SPEC and other benchmark data live only in `not-for-git/`.
- No script, test, or tool copies benchmark sources or outputs into tracked paths.
- Delete a `not-for-git/` folder only after the user confirms it.

## CONV2: Layered, test-first-small build
- Build one layer at a time; each layer is tested before the next stacks on it.
- Test on small programs with extensive unit tests. Day-to-day runs use the dev suite (unit suite plus 2-3 medium SPEC programs, chosen in M1). The full benchmark suite runs only for the final comparison.
- A benchmark failure becomes a small unit or lit test before it is fixed.

## CONV3: Go style and interfaces
- Follow standard Go practice and SOLID; hide details behind small interfaces.
- Drop an interface only for a measured efficiency gain.
- Each component is a reusable library; `span/cmd/span` only wires them.

## CONV4: Tests use the existing layout
- Every sibling ends with a green suite at its own recorded coverage target (measure with `go test -cover` for Go code).
- Go unit tests sit next to the code (`*_test.go`). Lit tests live in `span/test` and `slang/test`.
- Extend an existing test before adding a new one. Never weaken an existing assertion.

## CONV5: One driver, configurable
- Every tool is a `span` subcommand; no separate binaries for new tools.
- Behavior is set by command-line flags; build-time settings are allowed only for fixed choices.

## CONV6: Sibling naming and records
- Sibling slugs are `span-v1-<suffix>`: `infra`, `slang-xtu`, `ir`, `engine`, `contexts`, `approaches`, `bench`.
- Each sibling is standalone and starts by auditing the existing code for its layer.

## CONV7: Commit stable work at checkpoints
- Commit stable changes at each logical checkpoint (a checked milestone, a green layer, an approved plan) so progress is not lost. Stable means the relevant tests pass.
- This rule is the user's standing approval to commit; it replaces the per-commit `approve-commit` gate of `dev-git`. Follow the rest of `dev-git`: title and body style, user as author, no agent co-author.
- Stage only files that belong to the checkpoint. Never stage unrelated user edits, secrets, or anything under `not-for-git/`.
- Never push, amend, force, or rebase unless the user asks.

## Setup, build, test and install notes
- setup: dev container `span-dev`; the Makefile has `docker-build` and `docker-run`, and `scripts/run_in_docker.sh` wraps `docker run -v $(pwd):/span span-dev`. Unverified: the Makefile refers to a `docker/` dir, but the repo has `.devcontainer/`. Sibling `span-v1-infra` fixes this.
- build: `make span`, `make slang`, `make gen-proto` (needs `protoc`; run in the container).
- test: `make test-span`, `make test-slang`, or `cd span && go test ./...`.
- install: none; binaries are `span/bin/span` and `slang/built/slang`.
