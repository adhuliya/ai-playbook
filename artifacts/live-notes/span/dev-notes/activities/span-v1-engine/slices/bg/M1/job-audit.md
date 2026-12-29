# Job m1-audit-worker
- result: done
- changed: `.dev-notes/activities/span-v1-engine/artifacts/engine-review.md`, `.dev-notes/activities/span-v1-engine/artifacts/bg/M1/job-audit.md`, `.dev-notes/activities/span-v1-engine/artifacts/sub-agents-log.txt`
- tests: `scripts/run_in_docker.sh bash -lc "cd span && go test ./pkg/analysis/... ./pkg/clients/..."`: analysis ok, lattice ok, clients [no test files]
- case: engine-audit-baseline (part: engine-review.md exists with all findings): pass
- notes: Read-only audit; no code/scripts/Makefile edits. Findings F1–F31 cover OD25 edge-pair assert, identity call-stub unsoundness (pointsto), whole-caller-fact IPA seeding, lattice reuse vs rewrite, lit/unit keep-green list, deletion proposals only. SPIR call APIs for M3 listed under Inputs for later milestones.
