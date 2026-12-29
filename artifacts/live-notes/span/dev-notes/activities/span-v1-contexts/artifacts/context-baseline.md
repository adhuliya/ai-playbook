# Context baseline

M1 record of the named commands. Each command ran from the workspace root through the container wrapper.

## Commands

- `scripts/run_in_docker.sh make span slang`
  - exit: 0
  - outcome: pass. Built `span/bin/span` and `slang/built/slang`.
  - note: CMake warned `lit not found, skipping test setup`. The build still completed.

- `scripts/run_in_docker.sh bash -lc "cd span && go test ./pkg/analysis/..."`
  - exit: 0
  - outcome: pass.
  - `github.com/adhuliya/span/pkg/analysis` ok
  - `github.com/adhuliya/span/pkg/analysis/lattice` ok

- `scripts/run_in_docker.sh bash -lc "cd span/test && python3 run-tests.py --filter waveA_inter"`
  - exit: 0
  - outcome: pass.
  - lit: `PASS: span :: analyze/waveA_inter.analyze.c (1 of 1)`
  - discovered 1039 tests; 1038 excluded by the filter; 1 passed.

## Inter smoke

- test: `waveA_inter` (`span/test/analyze/waveA_inter.analyze.c`)
- result: ran
- lit status: PASS
- command exit: 0
- failure: none
