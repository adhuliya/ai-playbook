# Collate M4
- result: pass
- evidence: `scripts/run_in_docker.sh bash -lc "cd span && go test ./pkg/analysis/... ./pkg/clients/..."`: exit 0; analysis, lattice, and clients ok. Cases `valuectx-key`, `valuectx-reuse`, `valuectx-scc`, and `valuectx-four-analyses` sit in that run and passed with the packages.
- evidence: `scripts/run_in_docker.sh make span`: exit 0; `span/bin/span` built.
- evidence: `scripts/run_in_docker.sh bash -lc "cd span/test && python3 run-tests.py --filter valuectx_programs"`: exit 0; `valuectx_programs` PASS. Case `valuectx-programs` ran through the inter driver with `--context=value`.
- evidence: `scripts/run_in_docker.sh bash -lc "cd span/test && python3 run-tests.py --filter kcs_programs"`: exit 0; `kcs_programs` PASS. The RUN lines omit `--context` and still check `CS(`.
- evidence: `scripts/run_in_docker.sh bash -lc "cd span/test && python3 run-tests.py --filter waveA_inter"`: exit 0; `waveA_inter` PASS. The RUN lines omit `--context`.
- joins: none. Value job owns `span/pkg/analysis/spec_value.go` and `valuectx-key`, `valuectx-reuse`, `valuectx-scc`. Clients job owns the four-analysis checks in `span/pkg/clients`. Dump job owns `span/pkg/analysis/spec_value_dump.go` and exports `EraseSpecValueContexts` and `WriteSpecValueFactDump`. Driver job owns `span/pkg/cmdline/analyze.go`, `span/test/analyze/valuectx_programs.analyze.c`, and the inventory count. `--context=value` calls `RunSpecValueContexts`, `EraseSpecValueContexts`, and `WriteSpecValueFactDump`. A missing `--context` stays call strings. Default inter method stays call strings. Analyze inventory count is 13, and span lit total is 1041. M5 flag unit cases were not M4 gates.
- next: none
