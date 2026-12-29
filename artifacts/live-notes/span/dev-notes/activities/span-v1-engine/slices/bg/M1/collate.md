# Collate M1
- result: pass
- evidence: `scripts/run_in_docker.sh make go-cov`: exit 0; lists `pkg/analysis` 55.2%, `pkg/analysis/lattice` 32.8%, `pkg/clients` 0.0%; DC10 exclusions applied; gate not enforced
- joins: none — audit F1 (`analyze.go:447` edge-pair) matches botbot panics at `:448` in baseline; F2 / pair path matches `livevars`/`456.hmmer` panic at `:416`; go-cov excludes `run_ipa.go`, `callstrings.go`, `span.go`, `lerners.go`, `cascading.go` (DC10); clients 0% matches F31; coverage table matches re-run; allocations gap recorded for M2 only
- next: none
