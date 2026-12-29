# Job m1-baseline-worker
- result: done
- changed: `.dev-notes/activities/span-v1-contexts/artifacts/context-baseline.md`, `.dev-notes/activities/span-v1-contexts/artifacts/bg/M1/job-baseline.md`, `.dev-notes/activities/span-v1-contexts/artifacts/sub-agents-log.txt`
- tests: `scripts/run_in_docker.sh make span slang`: exit 0; span and slang built
- tests: `scripts/run_in_docker.sh bash -lc "cd span && go test ./pkg/analysis/..."`: exit 0; analysis and lattice packages ok
- tests: `scripts/run_in_docker.sh bash -lc "cd span/test && python3 run-tests.py --filter waveA_inter"`: exit 0; waveA_inter PASS
- case: context-audit-baseline: pass
- notes: inter smoke `waveA_inter` ran and passed; result recorded in `artifacts/context-baseline.md`. Review-file half of `context-audit-baseline` belongs to the audit job. This job did not read or write `artifacts/context-review.md`. Case pass records the smoke result only. No product code, tests, docs, or activity records edited. No git add or commit.
