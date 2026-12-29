# Job m1-baseline-worker
- result: done
- changed: `scripts/go-cov.sh`, `Makefile` (go-cov help only), `.dev-notes/activities/span-v1-engine/artifacts/engine-baseline.md`, `.dev-notes/activities/span-v1-engine/artifacts/bg/M1/job-baseline.md`, `.dev-notes/activities/span-v1-engine/artifacts/sub-agents-log.txt`
- tests: `scripts/run_in_docker.sh make go-cov`: exit 0; lists `pkg/analysis`, `pkg/analysis/lattice`, `pkg/clients`; gate not enforced
- case: engine-audit-baseline (part: go-cov reports engine packages; baseline numbers exist): pass
- notes: Did not touch Go source, `engine-review.md`, or `go-cov-new.txt`. Xtu outputs already present (no `make dev-suite`). Allocations not available; M2 must add. Known failures recorded: botbot all three benches (`analyze.go:448`), livevars on `456.hmmer` (`analyze.go:416`).
