# Collate M3
- result: pass
- evidence: `scripts/run_in_docker.sh bash -lc 'cd span && go test ./pkg/analysis/...'`: ok (analysis + lattice)
- evidence: `scripts/run_in_docker.sh bash -lc 'cd span && go test -bench . ./pkg/analysis/lattice/...'`: ok (12 benches, exit 0)
- evidence: `scripts/run_in_docker.sh bash -lc 'cd span && go test ./pkg/spir/ -count=1'`: ok
- joins: call protocol uses `lattice.EntityMap` (`TBMap` alias); `spir.CopyAssign` present; §7 choices in job-call notes (ReturnCell, in-memory CopyAssign, FieldEntities, global-init ordinary)
- next: none
