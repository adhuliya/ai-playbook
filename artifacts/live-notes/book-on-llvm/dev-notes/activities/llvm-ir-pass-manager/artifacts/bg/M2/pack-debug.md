## Debug the IR pass manager

When a pipeline misbehaves, I want three answers fast: which passes exist, which
ones actually run, and how the IR looks around a suspect pass. Prefer `opt` for
IR-only loops; use clang when the default O-pipeline or FE attrs matter; use
`llc` for pre-ISel / codegen NewPM once IR is already fixed. Seed Pass structure
already lists the short dump tips; this section is the working map.

Authority: pinned `llvm-project` + in-tree docs (`llvm/docs/NewPassManager.md`,
`llvm/docs/OptBisect.md`, `llvm/docs/Passes.md`). Path+symbol only.

### List and dump the pipeline

| Goal | Lever | Where it lives |
|------|-------|----------------|
| Name every IR pass alias | `opt -print-passes` | `llvm/tools/opt/optdriver.cpp` (`PrintPasses`) → `printPasses` → `PassBuilder::printPassNames` (`NewPMDriver.cpp`) |
| Print the pipeline string (or tree) then exit | `-print-pipeline-passes` / `=text` / `=tree` | `llvm/lib/Passes/PassesOptions.td` (`print-pipeline-passes`); `PassBuilder::getPrintPipelinePasses` / format helpers in `PassBuilder.cpp`. Consumed by opt and llc NewPM drivers; clang via `-mllvm`. |
| Trace NewPM run (adaptors / analyses) | `-debug-pass-manager`[`=quiet`\|`=verbose`] | opt: `NewPMDriver.cpp` (`DebugPM`); llc NewPM: `llc/lib/NewPMDriver.cpp`. clang: first-class `-fdebug-pass-manager` → `CodeGenOpts.DebugPassManager` (`clang/include/clang/Options/Options.td`), wired in `BackendUtil.cpp` into `StandardInstrumentations`. Or `-mllvm -debug-pass-manager`. |

Typical try loop:

```text
opt -passes='default<O2>' -print-pipeline-passes t.ll
opt -passes='default<O2>' -debug-pass-manager -S t.ll -o /dev/null
clang -O2 -fdebug-pass-manager -c t.c -o /dev/null
clang -O2 -mllvm -print-pipeline-passes -c t.c -o /dev/null
```

`-print-pipeline-passes` is best-effort textual (`=text` is `-passes`-compatible;
`=tree` is structural). opt can verify the printed string re-parses unless
`-disable-pipeline-verification` is set (`NewPMDriver.cpp`).

### Print IR around passes

NewPM IR dump levers live in `llvm/lib/IR/PrintPasses.cpp` and are hooked through
`StandardInstrumentations` (`llvm/lib/Passes/StandardInstrumentations.cpp` /
`PassesOptions.td`):

| Lever | Use |
|-------|-----|
| `-print-before=` / `-print-after=` *pass* | IR before/after named passes (comma-separated) |
| `-print-before-all` / `-print-after-all` | Every pass (noisy) |
| `-print-changed`[`=quiet`\|`diff`\|`cdiff`\|`dot-cfg`…] | Only when IR actually changes |
| `-print-before-changed` | Pair with `-print-changed`: also show pre-change IR |
| `-filter-passes=` / `-filter-print-funcs=` | Narrow which passes / functions print |
| `-print-module-scope` | Always dump whole module for before/after |
| `-ir-dump-directory=` | Write dumps to files instead of stderr |
| `-print-on-crash` / `-print-on-crash-path=` | Last IR form before a crash |
| `-print-pass-numbers` / `-print-before-pass-number` / `-print-after-pass-number` | Ordinal-based dumps (`StandardInstrumentations.cpp`) |

Examples:

```text
opt -passes='default<O2>' -print-after=instcombine -filter-print-funcs=foo -S t.ll
opt -passes='default<O2>' -print-changed=diff -filter-passes=sroa,instcombine t.ll -o /dev/null
opt -passes='default<O2>' -print-after-all -ir-dump-directory=/tmp/ir t.ll -o /dev/null
```

Pass names must match NewPM pipeline names (same vocabulary as `-print-passes` /
`-passes=`), not legacy `-instcombine`-style flag names.

### Crash / wrong-code bisect

When the bug is “some optimization broke this,” use opt-bisect instead of
hand-editing the pipeline (`llvm/docs/OptBisect.md`; impl `llvm/lib/IR/OptBisect.cpp`):

```text
opt -O2 -opt-bisect-limit=-1 t.ll -o /dev/null          # print indices
opt -O2 -opt-bisect-limit=N t.ll                         # keep 0..N
clang -O2 -mllvm -opt-bisect-limit=N t.c
opt -O2 -opt-bisect-limit=N -opt-bisect-print-ir-path=bad.ll t.ll
```

Only instrumented transforms skip; analyses and must-run passes stay. Related:
`-opt-bisect` interval form, `-opt-bisect-funcs=`, `-opt-bisect-verbose`
(`OptBisect.cpp`). For “which pass last changed IR before a crash,” pair
`-print-on-crash` with a short pipeline or bisect.

### clang vs opt vs llc

- **opt** — IR NewPM playground. `-print-passes`, `-passes=` / `-p`,
  `-debug-pass-manager`, `-print-pipeline-passes`, and the print-before/after
  family take cl opts directly. Seed tip: do not mix legacy `-debug-pass` with
  NewPM (`optdriver.cpp` warns; use `-debug-pass-manager`).
- **clang** — Default O-pipelines via `EmitAssemblyHelper::RunOptimizationPipeline`
  (`BackendUtil.cpp`). Prefer `-fdebug-pass-manager` for NewPM tracing. Forward
  other LLVM cl opts with `-mllvm <opt>` (e.g. `-mllvm -print-pipeline-passes`,
  `-mllvm -print-after=instcombine`, `-mllvm -opt-bisect-limit=N`). `-###` shows
  the cc1 / mllvm argv.
- **llc** — IR-facing / pre-ISel only in this chapter (machine PM → seed). NewPM
  path (`compileModuleWithNewPM` in `llc/lib/NewPMDriver.cpp`) honors
  `-debug-pass-manager` and `-print-pipeline-passes` via `PassBuilder`. Default
  llc often stays legacy codegen: then `-debug-pass=Structure` (legacy) applies,
  not `-debug-pass-manager`. llc still initializes passes so `-print-before` /
  `-print-after` / `-stop-after` work (`llcdriver.cpp` comment). Beyond pre-ISel,
  see seed Pass structure and codegen docs.

### Quick filter cheat sheet

Noise control I reach for first: `-filter-print-funcs=myfn`,
`-filter-passes=pass1,pass2`, `-print-changed=quiet`, and
`-debug-pass-manager=quiet` (skip analysis chatter). For a single-function
repro, extract with `llvm-extract` then re-run `opt` with the dump flags above.
