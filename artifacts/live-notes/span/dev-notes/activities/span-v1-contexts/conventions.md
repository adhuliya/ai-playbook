# Conventions

## CONV1: Benchmarks stay out of git
- SPEC and other benchmark data live only in `not-for-git/`.
- No tool copies those sources or outputs into tracked paths.
- Delete a `not-for-git/` folder only after the user confirms it. Do not touch `not-for-git/misc/`.

## CONV2: Layered, test-first-small build
- Build one part at a time, and test it before the next part stacks on it.
- Write the failing test first. A benchmark failure becomes a small unit or lit test before the fix.
- Expected facts are derived by hand from the program, not copied from the output.

## CONV3: Go style, interfaces, and tests
- Follow standard Go practice and SOLID. Hide details behind small interfaces unless a measurement needs otherwise.
- Unit tests sit next to the code. Lit tests live in `span/test/analyze`. Shared C programs live once in `test/programs/`.
- Extend an existing test before adding a new one. Never weaken an existing assertion.

## CONV4: Everything runs in the container
- Build, test, benchmark, and coverage commands run as `scripts/run_in_docker.sh <command>`.
- Do not install into the host or the image by hand.

## CONV5: Make is the command interface
- A one-line command is a documented `make` target. Multi-step logic stays in a script behind that target.
- A new human doc gets a `README.md` index entry in the same change. Dev-guides stay out of the index.

## CONV6: Audit first, reuse first
- Read the existing context code before changing it. Existing work counts toward the scope.
- Extend the Spec runner, the toolkit, `CallString`, and the clients before adding a parallel type.

## CONV7: Commit stable work at checkpoints
- Commit stable changes at each logical checkpoint. Stable means the relevant tests pass.
- Standing approval to commit. Follow `dev-git` style. Stage only checkpoint files.
- Never stage user edits, secrets, or `not-for-git/`. Never push, amend, force, or rebase unless asked.

## CONV8: Confirm before deleting
- Ask before deleting tracked code, a tracked file group, or anything under `not-for-git/`. Show the list first.
- If the user is away, write a proposal in `artifacts/` and continue only the non-removal work.

## CONV9: Files this sibling does not touch
- Do not edit `linker.go`, `spir.proto`, generated proto files, or `slang` output.
- Do not implement SPAN, Lerner, or cascading. Keep those stubs compiling.
- This sibling may change `callstrings.go`, `run_ipa.go`, and the inter path of `span analyze`. Retiring a legacy file needs the user's approval.

## CONV10: Code and comments stand alone
- Code, comments, docs, and test names do not mention activity IDs, milestone numbers, or the activity slug.
- Comments stay at review level. Lit headers use `// What:`, `// Why:`, and `// Expect:`.

## Setup, build, test and install notes
- setup: `scripts/run_in_docker.sh` in container `span-dev`.
- build: `scripts/run_in_docker.sh make span slang`.
- test: `scripts/run_in_docker.sh make test`. Quick loop: `scripts/run_in_docker.sh bash -lc "cd span && go test ./pkg/analysis/... ./pkg/clients/..."`.
- coverage: `scripts/run_in_docker.sh make go-cov GO_COV_GATE=1`.
- check: `scripts/check_repo_hygiene.sh`.
- Do not run `go fmt` or `go mod tidy` in a test target.
- install: none. Binary: `span/bin/span`.
