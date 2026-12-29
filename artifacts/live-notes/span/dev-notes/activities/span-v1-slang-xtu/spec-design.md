# Design

## Current Design

Shipped: `slang -p <dir> -xtu [-xtu-out <name>] [-xtu-dump-map] [files]` writes one SPIR file (`xtu.spir.pb` by default) for a whole C project. `slang` builds the ASTs of all files in one process, builds a definition map of externally visible functions and variables, rejects two strong definitions of one name before any import, imports every definition, every bodiless declaration, and every static into the first AST with an `ASTImporter` subclass, and runs the unchanged SPIR generator once. Statics are keyed `static::<tu>::<name>`. Without `-xtu` the per-file mode is unchanged.

Touched paths: `slang/src/xtu.cpp`, `slang/src/xtu.h`, `slang/src/main.cpp`, `slang/src/main.h`, `slang/CMakeLists.txt`, `slang/test/xtu/`, `test/programs/xtu/`, `test/e2e/xtu_cross_call.test`, `scripts/slang-cov.sh`, `scripts/bench-xtu.sh`, `scripts/dev-suite.sh`, `Makefile`, `span/pkg/cmdline/slang_test.go`, `docs/xtu.md`, `docs/dev-usage.md`.

Must not break: per-file output without `-xtu`; `span/pkg/spir/spir.proto` unchanged; the importer runs each unit with its compile directory as working directory and the diagnostic clients replaced (the text printer crashed on a tag mismatch); error wording is tested; the dev suite's xtu stage and `make slang-cov` with `SLANG_COV_MIN=85` stay green; benchmarks stay in `not-for-git/` (CONV1).

## Decisions

### DD1: Whole-project scope and in-process merge
- cites: DC01, DC06
- `-xtu` emits every function and global defined in the named files (or all entries of the database). `slang` builds ASTs in-process, builds the definition map, and imports into the host AST; the generator is unchanged and runs once. Source locations of imported nodes keep their original files.

### DD2: Merge semantics
- cites: DC07
- Externally visible definitions merge by identity: one entity per name. A `static` entity is per TU and is named `static::<tu name>::<name>`. Two strong definitions or incompatible declarations of one name give an error that names both TUs, and the exit code is non-zero. An external without a definition stays an external declaration.

### DD3: Interface
- cites: DC02
- `slang -p db -xtu [-xtu-out <name>] -bit-spir -out-dir D [files...]`. No file means all database entries. Default output `D/xtu.spir.pb`. `-xtu` without database or source is an error. `span slang` passes the flags unchanged (CONV6).

### DD4: Oracle and non-goals
- cites: DC03
- `span link` is not changed. Parity tests compare name sets of xtu output with the per-file outputs, and with `span link` output: function names equal; global names only as a superset, because the linker drops global names. The e2e case that the linker fails must pass on xtu output.

### DD5: Benchmark and coverage gates
- cites: DC04, DC05
- Dev benchmarks: `span load --check` passes and the function-name set equals the union over the per-file outputs. The dev suite prints both wall times. Coverage: `make slang-cov` gives at least 85% line coverage of the new cross-TU code; the report lists the rest of `slang`.

### DD6: Test layout and environment
- cites: DC02
- Programs live once in `test/programs/xtu/` (existing `test/programs/multi/` is reused). Thin lit tests live in `slang/test/xtu/`. The e2e case is `test/e2e/xtu_cross_call.test`. Hygiene and docs follow the repo conventions (README index entry for any new human doc). All commands run through `scripts/run_in_docker.sh`.

## Test Plan

- TC1 (RD1, `-xtu` one TU): integration slang to span: `xtu-multi-tu-single-tu`; unit slang: `xtu-flag-errors`; extend `slang/test/multi/multi_two_tus.test`: `xtu-default-per-file-unchanged`
- TC2 (RD2, merge semantics): unit slang: `xtu-map-dump`, `xtu-map-static-excluded`; integration slang to span: `xtu-global-shared`, `xtu-function-pointer`, `xtu-static-clash`, `xtu-import-conflict`, `xtu-duplicate-definition`, `xtu-type-conflict`, `xtu-undefined-external`, `xtu-prototype-only`
- TC3 (RD3, benchmark parity and timing): integration bench: `xtu-bench-function-parity`, `xtu-bench-timing-report`
- TC4 (RD4, container): e2e: `xtu-container-make-test`
- TC5 (RD5, strong tests and coverage): integration: `slang-cov-report`, `coverage-target-met`
- TC6 (RD6, link as oracle): integration: `xtu-agrees-with-link`; e2e: `xtu-e2e-cross-call`
- TC7 (RD7, driver): unit driver: `slang-xtu-args` (extend `slang-invocation`)

## Traceability

| RD | TC | Test cases | Paths |
|---|---|---|---|
| RD1 | TC1 | integration: `xtu-multi-tu-single-tu` (done by M3); unit: `xtu-flag-errors` (done by M2); `xtu-default-per-file-unchanged` (done by M2) | `slang/src/xtu.cpp`, `slang/src/xtu.h`, `slang/src/main.cpp`, `slang/test/xtu/`, `slang/test/multi/multi_two_tus.test` `slang/src/main.cpp`, `slang/src/main.h`, `slang/test/xtu/`, `test/programs/xtu/`, `slang/test/lit.cfg.py` |
| RD2 | TC2 | unit: `xtu-map-dump`, `xtu-map-static-excluded` (done by M2); integration: `xtu-global-shared`, `xtu-function-pointer`, `xtu-static-clash`, `xtu-import-conflict` (done by M3); `xtu-duplicate-definition`, `xtu-type-conflict`, `xtu-undefined-external` (done by M4); `xtu-prototype-only` (done by M5) | `slang/src/xtu.cpp`, `slang/src/xtu.h`, `slang/src/main.cpp`, `slang/test/xtu/`, `test/programs/xtu/` (M3, M4), `test/programs/xtu/` |
| RD3 | TC3 | integration: `xtu-bench-function-parity`, `xtu-bench-timing-report` (done by M5) | `scripts/dev-suite.sh`, `slang/src/xtu.cpp` |
| RD4 | TC4 | e2e: `xtu-container-make-test` (done by M5) | `Makefile`, `scripts/` |
| RD5 | TC5 | integration: `slang-cov-report` (done by M1); `coverage-target-met` (done by M5) | `Makefile`, `scripts/slang-cov.sh`, `slang/CMakeLists.txt`, `docs/dev-usage.md`, `slang/dev-guide.md` ; M5: `scripts/dev-suite.sh`, `test/e2e/xtu_cross_call.test`, `span/pkg/cmdline/slang_test.go`, `slang/src/xtu.cpp` |
| RD6 | TC6 | integration: `xtu-agrees-with-link` (done by M4); e2e: `xtu-e2e-cross-call` (done by M5) | `slang/test/xtu/xtu-agrees-with-link.test` (M4) ; M5: `scripts/dev-suite.sh`, `test/e2e/xtu_cross_call.test`, `span/pkg/cmdline/slang_test.go`, `slang/src/xtu.cpp` |
| RD7 | TC7 | unit driver: `slang-xtu-args` (done by M5) | `span/pkg/cmdline/slang_test.go` |
