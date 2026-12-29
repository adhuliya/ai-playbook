# Collate M2
- result: pass
- evidence: `scripts/run_in_docker.sh bash -lc 'cd span && go test ./pkg/analysis/...'`: ok analysis + lattice
- evidence: `scripts/run_in_docker.sh make test-span`: 1032/1032 pass (incl. `botbot_smoke`)
- evidence: `scripts/run_in_docker.sh bash -lc 'cd span && go test ./pkg/clients/... ./pkg/cmdline/...'`: ok (join check)
- joins: Spec[TB] + `NewBotBotRunner` used by botbot; OD25 still on IntraPAN, Spec runner owns two-successor; value-path in `artifacts/engine-baseline.md`; CLI still IntraPAN adapter (`edgePair`/`AnalyzeBB`) — gap, not fail (cases pass via Spec Runner + lit)
- next: none
