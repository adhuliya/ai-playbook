# Engine baseline

Recorded by `m1-baseline-worker` for M1 (RD1 / RD12). Coverage from `scripts/run_in_docker.sh make go-cov` (gate off). Analyze runs used existing xtu outputs under `not-for-git/spec-2006-c-lang/<bench>/out/` (no `make dev-suite` rebuild). Command shape: `span analyze --analysis=<name> --mode=intra --dump-facts=bb --report-dir=<tmp> <xtu.spir.pb>`. Benchmark data stays in `not-for-git/` (CONV1); this file holds numbers only.

## Coverage (`make go-cov`)

- command: `scripts/run_in_docker.sh make go-cov`
- unit tests: all packages green (`go test` exit 0); `pkg/clients` has no test files
- exclusions (filtered profile): `spir.pb.go`, `linker.go`, `run_ipa.go`, `callstrings.go`, `span.go`, `lerners.go`, `cascading.go`
- gates: new 97.6% / old 75.0%; `GO_COV_GATE` not set → report only, exit 0
- `scripts/go-cov-new.txt`: unchanged (no engine basenames yet)

### Per package (engine)

| package | coverage | covered / stmts |
| --- | ---: | ---: |
| `pkg/analysis` | 55.2% | 200 / 362 |
| `pkg/analysis/lattice` | 32.8% | 204 / 622 |
| `pkg/clients` | 0.0% | 0 / 266 |

### Per file (engine packages only)

| coverage | file | covered / stmts |
| ---: | --- | ---: |
| 0.0% | `pkg/analysis/lattice/factchanged.go` | 0 / 15 |
| 0.0% | `pkg/analysis/lattice/factchanged_string.go` | 0 / 4 |
| 0.0% | `pkg/analysis/lattice/kvlattice.go` | 0 / 165 |
| 0.0% | `pkg/analysis/lattice/lattice.go` | 0 / 74 |
| 0.0% | `pkg/analysis/lattice/mayset_helpers.go` | 0 / 10 |
| 0.0% | `pkg/analysis/lattice/maysets.go` | 0 / 32 |
| 0.0% | `pkg/analysis/lattice/pair.go` | 0 / 60 |
| 0.0% | `pkg/analysis/util.go` | 0 / 49 |
| 0.0% | `pkg/clients/botbot.go` | 0 / 20 |
| 0.0% | `pkg/clients/livevars.go` | 0 / 122 |
| 0.0% | `pkg/clients/pointsto.go` | 0 / 118 |
| 0.0% | `pkg/clients/registry.go` | 0 / 6 |
| 2.3% | `pkg/analysis/lattice/topbot.go` | 1 / 43 |
| 53.3% | `pkg/analysis/analysis.go` | 16 / 30 |
| 59.4% | `pkg/analysis/fact_dump.go` | 41 / 69 |
| 64.5% | `pkg/analysis/analyze.go` | 120 / 186 |
| 82.1% | `pkg/analysis/run_intra.go` | 23 / 28 |
| 92.3% | `pkg/analysis/lattice/factid.go` | 36 / 39 |
| 92.8% | `pkg/analysis/lattice/range.go` | 167 / 180 |

## Dev-suite analyses (existing clients)

- benches: `401.bzip2`, `456.hmmer`, `458.sjeng`
- xtu inputs: already present under `not-for-git/spec-2006-c-lang/<bench>/out/`; did not run `make dev-suite`
- wall time: second run after cold start (host `date` around `span analyze` in docker)
- fact counts: `## function` headers and `BB N: IN=… OUT=…` lines from `--dump-facts=bb` (`facts.dump.md`)
- allocations: not available — no CLI flag / `runtime.MemStats` / `go test -bench` path for analyze today; M2 must add a report of allocs (or MemStats) per analysis run

| bench | analysis | result | wall_s | funcs | BB fact lines | failure |
| --- | --- | --- | ---: | ---: | ---: | --- |
| `401.bzip2` | `livevars` | ok | 0.66 | 121 | 322 | — |
| `401.bzip2` | `pointsto` | ok | 0.05 | 121 | 322 | — |
| `401.bzip2` | `botbot` | fail | 0.04 | — | — | panic nil deref at `analyze.go:448` (`IntraPAN.propagateFactsForward`; OD25) |
| `456.hmmer` | `livevars` | fail | 0.20 | — | — | panic `val is not a lattice pair` at `analyze.go:416` (`GetPredBBOutFact`) |
| `456.hmmer` | `pointsto` | ok | 0.19 | 538 | 1738 | — |
| `456.hmmer` | `botbot` | fail | 0.10 | — | — | panic nil deref at `analyze.go:448` (same as bzip2) |
| `458.sjeng` | `livevars` | ok | 1.07 | 145 | 504 | — |
| `458.sjeng` | `pointsto` | ok | 0.08 | 145 | 503 | — |
| `458.sjeng` | `botbot` | fail | 0.06 | — | — | panic nil deref at `analyze.go:448` (same as bzip2) |

### Notes

- `livevars` dumps are large (bzip2 ~38 MB, sjeng ~61 MB) because BB facts print full `Live{…}` entity sets; counts above are line counts, not entity cardinality.
- `botbot` fails on all three benches before any dump; recorded, not fixed.
- `livevars` on `456.hmmer` fails mid-run; recorded, not fixed.

## Value-path spike (M2 / DC12)

- command: `scripts/run_in_docker.sh bash -lc 'cd span && go test ./pkg/analysis/ -bench=BenchmarkValuePath -benchtime=200ms -count=1'`
- workload: `1<<16` Meet/Equal/transfer-like ops (TB Top/Bot; uint64 bit-set OR/kill-gen stand-in for liveness)
- no benchmark inputs copied into tracked paths (CONV1)

| path | benchmark | ns/op |
| --- | --- | ---: |
| concrete TB | `BenchmarkValuePathConcreteTB` | 14627 |
| generics over TB | `BenchmarkValuePathGenericsTB` | 14707 |
| boxed `Lattice` | `BenchmarkValuePathBoxedLattice` | 158386 |
| concrete bit-set | `BenchmarkValuePathConcreteBitset` | 79194 |
| boxed bit-set-like | `BenchmarkValuePathBoxedBitsetLike` | 183393 |

- result: concrete ≈ generics (~1.005×); boxed ~10× slower on TB, ~2.3× on bit-set-like
- chosen path: concrete fixed-shape fact values (`TB`, later bit-sets / ranges) with `Spec[F]` generics only as the Spec API; no `Lattice` boxing on the hot path (bias to concrete on a close result, DC12)

## Value containers (M3 / value-benchmarks)

- command: `scripts/run_in_docker.sh bash -lc 'cd span && go test ./pkg/analysis/lattice/ -bench=. -benchmem -count=1 -benchtime=200ms'`
- package: `pkg/analysis/lattice` (`EntityMap`, `SmallSet`, `BitSet`)
- no benchmark data files (CONV1)

| form | op | ns/op | B/op | allocs/op |
| --- | --- | ---: | ---: | ---: |
| EntityMap | meet | 569.1 | 1768 | 18 |
| EntityMap | equal | 5.430 | 0 | 0 |
| EntityMap | copy | 6.159 | 0 | 0 |
| EntityMap | update | 79.48 | 152 | 2 |
| SmallSet | meet | 78.24 | 48 | 2 |
| SmallSet | equal | 8.073 | 0 | 0 |
| SmallSet | copy | 4.607 | 0 | 0 |
| SmallSet | update | 63.45 | 48 | 2 |
| BitSet | meet | 17.33 | 32 | 1 |
| BitSet | equal | 2.353 | 0 | 0 |
| BitSet | copy | 4.390 | 0 | 0 |
| BitSet | update | 59.59 | 32 | 1 |


## Liveness Spec Runner (M4 / liveness-dev-suite)

- recorded by: `m4-devsuite-worker`
- command shape: `span analyze --log-level=error --analysis=livevars --mode=intra --dump-facts=bb <xtu.spir.pb>` (stdout streamed through `sha256sum`; dump body discarded)
- equality: two runs, matching sha256 digests of stdout dumps; exit 0 on each run (fixed point on every function)
- xtu inputs: existing `not-for-git/spec-2006-c-lang/<bench>/out/xtu/xtu.spir.pb` (no `make dev-suite` rebuild for this measurement)
- wall time: host `date` around both analyze+hash runs in docker (`scripts/run_in_docker.sh`); `run2` is the warm second run
- allocations: not available (no CLI MemStats / alloc report for `span analyze`)
- digests and times also under `<bench>/out/analyze/livevars/` (CONV1: numbers only here)

| bench | analysis | result | wall_both_s | wall_run2_s | stdout sha256 |
| --- | --- | --- | ---: | ---: | --- |
| `401.bzip2` | `livevars` | ok | 22.18 | 11.33 | `f6399f4b376e1ff34b57be6212e93b33d7e975fe4697f241ebf7230c66c2e663` |
| `456.hmmer` | `livevars` | ok | 245.54 | 121.98 | `81d24cf40b1c7c3ec2ad084c3b73747497e16fe01e7e58694cb33fa01452e73a` |
| `458.sjeng` | `livevars` | ok | 53.97 | 26.96 | `6c2a3552a93e5e465cba375de2cfc4c5eb9c24cb39585e28022b25f6d4f068b1` |

### Notes

- Spec `livevars` via `clients.NewLiveVarsRunner` / `span analyze` intra Runner path (sibling `m4-liveness-worker`).
- Wall times include formatting and hashing the BB dump; LiveFact `String()` is verbose, so dump streaming dominates on larger TUs (hmmer).
- Dev-suite stage in `scripts/dev-suite.sh` uses the same hash-compare check (no `--report-dir` keep).
