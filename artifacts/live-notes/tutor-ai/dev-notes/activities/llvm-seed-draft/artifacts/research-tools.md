# Tools research pack

Pin: `learning/llvm/llvm-project` @ `7a3b1d5c172a53b8d4167407290f1634b520c060`.
Authority: pinned tree + official LLVM/Clang/LLD docs only.
Stitch target: ~1–2 pages day-to-day tools tour (spine opens tool-first).

## Day-to-day pipeline (mental map)

Usual hand-driven path when I am poking at IR, not just `clang -O2 foo.c`:

1. `clang` → source into LLVM IR (`.ll` / `.bc`) or all the way to object/exe.
2. Optional IR grooming: `llvm-as` / `llvm-dis` for text↔bitcode; `llvm-link` to merge modules; `opt` for pass pipelines.
3. `llc` → IR to target asm (`.s`) or object (`.o`).
4. `lld` (via `clang -fuse-ld=lld`, or `ld.lld` / flavor) → objects into exe/shared lib.

`clang` alone can run every stage. The other tools are the levers I use when I want to stop between stages or re-run one stage without redoing frontend work.

Official overview of the small tools lives under `llvm/docs/GettingStarted.md` (`llvm/tools` section). Per-tool man pages: `llvm/docs/CommandGuide/*.md`, `clang/docs/CommandGuide/clang.md`, plus https://lld.llvm.org/.

## clang

Role: C/C++/ObjC front door. Driver wraps preprocess → parse/sema (AST) → codegen/opt (LLVM IR → machine) → assemble → link. Stage flags stop early: `-E`, `-fsyntax-only`, `-S`, `-c`; no stage flag runs the linker too (`clang/docs/CommandGuide/clang.md`, DESCRIPTION + Stage Selection Options).

Typical CLI:

- Full build: `clang hello.c -o hello`
- Peek IR: `clang -emit-llvm -S hello.c -o hello.ll` or `clang -emit-llvm -c hello.c -o hello.bc` (GettingStarted example; `-emit-llvm` / `-flto` also in clang CommandGuide)
- Prefer LLD: `clang … -fuse-ld=lld` (`clang/docs/Toolchain.md`: override default linker with `-fuse-ld=<name>`)

Next stage: IR file → `opt` / `llc` / `llvm-dis`; object → `lld` (or leave linking to the driver). Driver entry in tree: `clang/tools/driver/driver.cpp` (`clang_main`); `-cc1` / `-cc1as` are the integrated tools the driver shells into.

## opt

Role: modular LLVM-IR → LLVM-IR optimizer/analyzer. Reads `.ll` or `.bc`, runs a pass pipeline, writes IR again. Does not lower to machine code.

Typical CLI:

- `opt -passes="sroa,instcombine" -S in.ll -o out.ll`
- Bitcode in/out: `opt -passes=… in.bc -o out.bc`
- `-S` keeps textual IR; omit for bitcode (`llvm/docs/CommandGuide/opt.md`)

Next stage: feed optimized IR to `llc` (codegen) or another `opt` run. Entry: `llvm/tools/opt/opt.cpp` (`main` → `optMain` in `optdriver.cpp`).

## llc

Role: static codegen. Compiles LLVM IR/bitcode to target assembly (default) or native object. Architecture from the module unless `-march` / `-mtriple` override.

Typical CLI:

- Asm: `llc hello.bc -o hello.s` (or `llc hello.ll -o hello.s`)
- Object without external assembler: `llc -filetype=obj hello.bc -o hello.o`
- Target knobs: `-march=`, `-mcpu=`, `-mattr=`, `-O=` (`llvm/docs/CommandGuide/llc.md`)

Next stage: `.s`/`.o` → assemble/link; day-to-day I usually hand objects to `clang`/`lld`. Entry: `llvm/tools/llc/llc.cpp` (`main` → `llcMain`); real work in `llvm/tools/llc/lib/llcdriver.cpp` (`compileModule`).

## lld

Role: LLVM linker. Drop-in for system linkers; one binary, several flavors by argv0: `ld.lld` (ELF), `lld-link` (COFF), Mach-O / Wasm names (`lld/tools/lld/lld.cpp` header comments). Supports LTO when clang emits bitcode objects (`-flto`); LLD compiles those bitcode objects at link time (https://lld.llvm.org/).

Typical CLI:

- Through clang: `clang -fuse-ld=lld … -o prog`
- Direct ELF: `ld.lld a.o b.o -o prog`

Next stage: end of the native pipeline (executable / shared library). Entry: `lld/tools/lld/lld.cpp` (`lld_main` → `lld::unsafeLldMain` / `lldMain`); drivers declared via `LLD_HAS_DRIVER(*)`. Public API surface: `lld/include/lld/Common/Driver.h` (`lldMain`, `DriverDef`).

## Close companions

### llvm-as / llvm-dis

- `llvm-as`: `.ll` → `.bc` (`llvm/docs/CommandGuide/llvm-as.md`). Handy before tools that prefer bitcode, or after hand-editing IR text.
- `llvm-dis`: `.bc` → `.ll` (`llvm/docs/CommandGuide/llvm-dis.md`). First stop when I dump IR from clang `-c -emit-llvm` and want to read it.
- Entries: `llvm/tools/llvm-as/llvm-as.cpp` (`main`), `llvm/tools/llvm-dis/llvm-dis.cpp` (`main`).

### llvm-link

- Merges several bitcode modules into one (`llvm/docs/CommandGuide/llvm-link.md`). Use before a whole-program-ish `opt`/`llc` when I am not going through Thin/full LTO.
- CLI: `llvm-link a.bc b.bc -o ab.bc` (optional `-S` for textual out).
- Entry: `llvm/tools/llvm-link/llvm-link.cpp` (`main`).

### Optional neighbor (mention only)

`lli` runs/JITs bitcode for quick execute-without-link experiments (GettingStarted `llvm/tools` list). Not required for the static clang→opt→llc→lld tour.

## Try-from-CLI sketch (stitcher may trim)

```text
clang -O0 -emit-llvm -c hello.c -o hello.bc
llvm-dis hello.bc -o hello.ll          # read
opt -passes=mem2reg -S hello.ll -o hello.opt.ll
llc -filetype=obj hello.opt.ll -o hello.o
clang -fuse-ld=lld hello.o -o hello
```

Same loop without companions: `clang -emit-llvm -S` → edit → `opt` → `llc` → `clang -fuse-ld=lld`.

## Candidate citation anchors

Sparse path + symbol (no line numbers). Prefer these when locking the tools section.

- `clang/tools/driver/driver.cpp` — `clang_main`
- `clang/docs/CommandGuide/clang.md` — DESCRIPTION (stages: Driver … Linker); Stage Selection Options (`-E`/`-S`/`-c`)
- `clang/docs/Toolchain.md` — Linker (`-fuse-ld=<linker name>`)
- `llvm/tools/opt/opt.cpp` — `main` / `optMain`
- `llvm/tools/opt/optdriver.cpp` — `optMain`
- `llvm/docs/CommandGuide/opt.md` — DESCRIPTION; `-passes=`
- `llvm/tools/llc/llc.cpp` — `main` / `llcMain`
- `llvm/tools/llc/lib/llcdriver.cpp` — `compileModule`
- `llvm/docs/CommandGuide/llc.md` — DESCRIPTION; `-filetype=`
- `lld/tools/lld/lld.cpp` — `lld_main` (flavor dispatch comments)
- `lld/include/lld/Common/Driver.h` — `lldMain`, `DriverDef`
- https://lld.llvm.org/ — Using LLD (`-fuse-ld=lld`, LTO with `-flto`)
- `llvm/tools/llvm-as/llvm-as.cpp` — `main`
- `llvm/tools/llvm-dis/llvm-dis.cpp` — `main`
- `llvm/tools/llvm-link/llvm-link.cpp` — `main`
- `llvm/docs/GettingStarted.md` — `llvm/tools` tool list (`llvm-as`, `llvm-dis`, `llvm-link`, `llc`, `opt`); Example with clang (`-emit-llvm`)
