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

## Reaching definitions Spec Runner (M5 / reachdefs-dev-suite)

- recorded by: `m5-devsuite-worker`
- command shape (intended): `span analyze --log-level=error --analysis=reachingdefs --mode=intra --dump-facts=bb <xtu.spir.pb>` (stdout streamed through `sha256sum`; dump body discarded)
- equality: two runs, matching sha256 digests of stdout dumps; exit 0 on each run (fixed point on every function)
- measurement: existing `not-for-git/spec-2006-c-lang/<bench>/out/xtu/xtu.spir.pb` (no `make dev-suite` rebuild); Docker via `scripts/run_in_docker.sh`
- tiny smoke: `/tmp/rd_tiny.c` (`int f(int x){ int y=x+1; return y; }`) with `--dump-facts=bb` exit 0 (wiring OK)
- bench attempts: without `--dump-facts` (analysis only), `timeout 180`; all three hit the timeout (ec=124). Earlier untimed bzip2 with dump and without dump was OOM-killed (ec=137) after ~8–9 min
- two-run sha256 equality: not reached on any bench
- allocations: not available
- digests: none (runs did not finish)

| bench | analysis | result | wall_s | failure |
| --- | --- | --- | ---: | --- |
| `401.bzip2` | `reachingdefs` | fail | 180.01 | timeout 180s (no dump); prior OOM 137 with/without dump |
| `456.hmmer` | `reachingdefs` | fail | 180.01 | timeout 180s (no dump) |
| `458.sjeng` | `reachingdefs` | fail | 180.16 | timeout 180s (no dump) |

### Notes

- Spec `reachingdefs` via `clients.NewReachDefsRunner` / `span analyze` intra Runner path (sibling client worker).
- Dev-suite sibling stage in `scripts/dev-suite.sh` mirrors livevars under `<bench>/out/analyze/reachingdefs/`.
- Client hangs or grows until OOM on the three xtu SPIR files; cannot fix from this job (clients out of write paths).

## Reaching definitions (M5 repair)

- heapBot compact weak-store (DC09); two-run sha256 of `--dump-facts=bb` stdout
- 401.bzip2: ~8s both runs equal
- 456.hmmer: ~5s both runs equal
- 458.sjeng: ~5s both runs equal

## Interval Spec Runner (M6 / interval-dev-suite)

- recorded by: `m6-devsuite-worker`
- command shape: `span analyze --log-level=error --analysis=interval --mode=intra --dump-facts=bb <xtu.spir.pb>` (stdout streamed through `sha256sum`; dump body discarded)
- equality: two runs, matching sha256 digests of stdout dumps; exit 0 on each run (fixed point on every function)
- xtu inputs: existing `not-for-git/spec-2006-c-lang/<bench>/out/xtu/xtu.spir.pb` (no `make dev-suite` rebuild for this measurement)
- wall time: host `date` around both analyze+hash runs in docker (`scripts/run_in_docker.sh`); `run2` is the warm second run; `timeout 300` per run
- allocations: not available (no CLI MemStats / alloc report for `span analyze`)
- digests and times also under `<bench>/out/analyze/interval/` (CONV1: numbers only here)
- tiny smoke: `not-for-git/tmp-iv/iv_tiny.c` with `--dump-facts=bb` exit 0 (wiring OK)

| bench | analysis | result | wall_both_s | wall_run2_s | stdout sha256 |
| --- | --- | --- | ---: | ---: | --- |
| `401.bzip2` | `interval` | ok | 0.63 | 0.31 | `6dde78e4cc605eb3b0b086871154021a7589869f5d4da1b13b21756430f0c61a` |
| `456.hmmer` | `interval` | ok | 1.08 | 0.54 | `f2e3c98e12146c9bc45b4bfb1894c9d048b3af9edaad4b47658c2b7331fcd3ca` |
| `458.sjeng` | `interval` | ok | 1.15 | 0.57 | `4bed481f388b90c6035b736b03729241d2877cdac0dd69ffde8bdde6b39c016b` |

### Notes

- Spec `interval` via `clients.NewIntervalRunner` / `span analyze` intra Runner path (sibling `m6-interval-worker`).
- Dev-suite stage in `scripts/dev-suite.sh` mirrors livevars/reachingdefs under `<bench>/out/analyze/interval/`.
- No hang or OOM on the three xtu SPIR files (each run under 1 s).

## Points-to Spec Runner (M7 / pointsto-dev-suite)

- recorded by: `m7-devsuite-worker`
- command shape: `span analyze --log-level=error --analysis=pointsto --mode=intra --dump-facts=bb <xtu.spir.pb>` (stdout streamed through `sha256sum`; dump body discarded)
- equality: two runs, matching sha256 digests of stdout dumps; exit 0 on each run (fixed point on every function)
- xtu inputs: existing `not-for-git/spec-2006-c-lang/<bench>/out/xtu/xtu.spir.pb` (no `make dev-suite` rebuild for this measurement)
- wall time: host `date` around both analyze+hash runs in docker (`scripts/run_in_docker.sh`); `run2` is the warm second run; `timeout 180` per run
- allocations: not available (no CLI MemStats / alloc report for `span analyze`)
- digests and times also under `<bench>/out/analyze/pointsto/` (CONV1: numbers only here)
- tiny smoke: `not-for-git/tmp-pt/pt_tiny.c` with `--dump-facts=bb` exit 0 (wiring OK)

| bench | analysis | result | wall_both_s | wall_run2_s | stdout sha256 |
| --- | --- | --- | ---: | ---: | --- |
| `401.bzip2` | `pointsto` | ok | 4.20 | 2.09 | `e9ef9f653b051d509e35fb0dbf2b7bcd64d99d8a3e1e7b519640b69bc64fcc18` |
| `456.hmmer` | `pointsto` | ok | 2.53 | 1.26 | `ae81bbccd7a9c84cec39e0d7583bf7acbf794983ac09ed05ff38e5f3ae2b60ae` |
| `458.sjeng` | `pointsto` | ok | 1.65 | 0.82 | `5ef8646886e4a553ea1c12249d3d2d413a25e8ebae5319b1cdf56c326030eb63` |

### Notes

- Spec `pointsto` via `clients.NewPointsToRunner` / `span analyze` intra Runner path (sibling `m7-pointsto-worker`).
- Dev-suite stage in `scripts/dev-suite.sh` mirrors livevars/reachingdefs/interval under `<bench>/out/analyze/pointsto/`.
- No hang or OOM on the three xtu SPIR files (each run under soft 180s cap).

## Combined gates (M8 / engine-dev-suite)

- recorded by: `m8-gates-worker`
- coverage command: `scripts/run_in_docker.sh make go-cov GO_COV_GATE=1`
- coverage: new 90.1% (6157/6834) / old 89.3% (3464/3878); `gate: passed`
- exclusions: prior DC10 set plus `pointsto_legacy.go` (legacy Analysis/IPA face; Spec intra in `pointsto.go`)
- engine-dev-suite command: `scripts/run_in_docker.sh make engine-dev-suite` (`scripts/engine-dev-suite.sh`; soft timeout 180s per run via `ENGINE_DEV_SUITE_TIMEOUT`)
- equality: two runs per analysis, matching sha256 of `--dump-facts=bb` stdout; exit 0 (fixed point on every function)
- xtu inputs: existing `not-for-git/spec-2006-c-lang/<bench>/out/xtu/xtu.spir.pb` (no full `make dev-suite` rebuild)
- overall PASS: all four of livevars, reachingdefs, interval, pointsto on each of `401.bzip2`, `456.hmmer`, `458.sjeng`
- same four stages already gate `make dev-suite` overall PASS (`scripts/dev-suite.sh`)
- allocations: not available (no CLI MemStats for `span analyze`)
- digests under `<bench>/out/analyze/<analysis>/` (CONV1: numbers only here)
- hygiene: `scripts/check_repo_hygiene.sh` failed — `docs/test-inventory.md` stale counts (expects 1039 lit / 491 funcs in 84 files); not fixed here

| bench | analysis | result | wall_both_s | wall_run2_s | stdout sha256 |
| --- | --- | --- | ---: | ---: | --- |
| `401.bzip2` | `livevars` | ok | 22.7 | 10.7 | `f6399f4b376e1ff34b57be6212e93b33d7e975fe4697f241ebf7230c66c2e663` |
| `401.bzip2` | `reachingdefs` | ok | 8.3 | 4.2 | `4138efa2cc2178af5349c8adb73e616f98eaafd056527105f49925cc0f40bf62` |
| `401.bzip2` | `interval` | ok | 0.2 | 0.1 | `627ab1107071720b929599eca89c1a029f2300f2a95d4b56412291be93b39d7a` |
| `401.bzip2` | `pointsto` | ok | 4.0 | 2.0 | `3500c3f4303a85b633833ff0370c58907455bf93d690916b272ee1ef95c4d47a` |
| `456.hmmer` | `livevars` | ok | 248.5 | 122.4 | `81d24cf40b1c7c3ec2ad084c3b73747497e16fe01e7e58694cb33fa01452e73a` |
| `456.hmmer` | `reachingdefs` | ok | 5.4 | 2.7 | `e8e421f67df0db8f4dda3e44fb2ff3410b4b3eb2f51966d6c0be837ff1cd04a6` |
| `456.hmmer` | `interval` | ok | 0.7 | 0.4 | `f2e3c98e12146c9bc45b4bfb1894c9d048b3af9edaad4b47658c2b7331fcd3ca` |
| `456.hmmer` | `pointsto` | ok | 2.3 | 1.2 | `adfa103cf3d0347bdbbf6658fbf0d9a9e9dbbe897446b120a6257faec62b5b96` |
| `458.sjeng` | `livevars` | ok | 53.9 | 27.0 | `6c2a3552a93e5e465cba375de2cfc4c5eb9c24cb39585e28022b25f6d4f068b1` |
| `458.sjeng` | `reachingdefs` | ok | 5.0 | 2.5 | `29092e1bcf612f352c8a49a45d1d5ec3c86393282bacc3cbe308d68a6dcfcf50` |
| `458.sjeng` | `interval` | ok | 0.8 | 0.4 | `4bed481f388b90c6035b736b03729241d2877cdac0dd69ffde8bdde6b39c016b` |
| `458.sjeng` | `pointsto` | ok | 1.3 | 0.7 | `dce29ab00085eee0470c89cf370915609320ff3028d720d847f66e8291eda542` |

### Notes

- `make engine-dev-suite` is the focused four-analysis check; `make dev-suite` still runs the full pipeline and also requires all four analyze stages for PASS.
- `456.hmmer` livevars both-runs wall (~248s) exceeds 180s for the pair; each run stayed under the 180s soft timeout.
- Parent/sibling: add a `docs/dev-usage.md` row for `make engine-dev-suite` (CONV5); `docs/test-inventory.md` count refresh for hygiene.
