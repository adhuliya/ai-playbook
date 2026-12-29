# Journal

## Created: Finish SPAN v1 (→ Planning)
- goal: coordinate seven sibling activities that finish SPAN v1 (`docs/TODO.md`)
- next: file review, then `approve-plan`

## Approved: SPAN v1 plan (Planning → Approved)
- 7 milestones (M1-M7); RD1-RD10, DD1-DD7; e2e `make bench-v1` (M7)
- next: `start-building`

## Building: start sibling sequence (Approved → Active)
- gates passed: `kind` full, `conventions` ok; M1-M7 unchecked
- next: `create-sibling` for `span-v1-infra` (M1)

## Milestone: M1 sibling span-v1-infra Complete
- `span-v1-infra` is Complete; evidence: `scripts/run_in_docker.sh make test` (Go ok, slang 143/143, span 148/148, e2e 6 + 1 XFAIL), `make dev-suite` PASS x3, `scripts/check_repo_hygiene.sh` ok
- next: create `span-v1-slang-xtu` and `span-v1-ir`

## Milestone: M2 sibling span-v1-slang-xtu Complete
- `span-v1-slang-xtu` is Complete; evidence: `make test` and `make dev-suite` green, `make slang-cov` gate met, `make bench-xtu` works on the dev suite; commits `0edd7c8`..`4e25003`
- next: `span-v1-ir` (M3), then `span-v1-engine` (M4)

## Milestone: M3 sibling span-v1-ir Complete
- `span-v1-ir` is Complete; evidence: `scripts/run_in_docker.sh make test dev-suite go-cov GO_COV_GATE=1` green (new files 97.6%, old 91.1%, span lit 1032, e2e 9 + 1 XFAIL); read `docs/spir-quirks.md` before engine work
- next: create `span-v1-engine` (M4)

## Milestone: M4 sibling span-v1-engine Complete
- `span-v1-engine` is Complete; evidence: `scripts/run_in_docker.sh make engine-dev-suite` exit 0; `go test ./pkg/analysis/... ./pkg/clients/...` ok; `make go-cov GO_COV_GATE=1` passed (new 90.1%, old 89.3%); hygiene ok
- next: create `span-v1-contexts` (M5)
