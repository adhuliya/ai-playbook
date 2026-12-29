# Collate M1
- result: pass
- evidence: `scripts/run_in_docker.sh bash -lc "cd span && go test ./pkg/analysis/..."`: exit 0; `pkg/analysis` and `pkg/analysis/lattice` ok
- evidence: `scripts/run_in_docker.sh bash -lc "cd span/test && python3 run-tests.py --filter waveA_inter"`: exit 0; `waveA_inter` PASS; `context-audit-baseline` holds because `artifacts/context-review.md` exists and names decisions for CallString, RunInterTU, the inter path of `span analyze`, and the Spec call protocol, and the smoke ran
- joins: none. Audit owns `artifacts/context-review.md`. Baseline owns the smoke and `artifacts/context-baseline.md`. Both jobs report `done` and no product-code edits. Half-pass claims were rechecked by re-running the evidence command and the smoke command.
- next: none
