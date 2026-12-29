# Requirement Definition

## Problem: Cross-TU `slang` for whole projects

`slang` turns one C file into one SPIR file, and `span link` merges those files pairwise. The linker is slow on large programs and drops function bodies in some multi-file links, so a whole-program analysis cannot start from a project. SPAN needs `slang` to read a whole project once, through Clang's cross-translation-unit (CTU) support, and emit one SPIR TU. This is layer B of SPAN v1 (`.dev-notes/definition.md`): the engine, contexts, and approaches run interprocedural analyses on that TU.

## RD1: `slang -xtu` emits one SPIR TU for a project
- kind: software-interface
- `slang -p compile_commands.json -xtu -bit-spir -out-dir D [files...]` reads the named files (or every entry of the database when none are named) and writes one SPIR file for the whole project. A flag sets the output name; the default is `xtu.spir.pb`.
- The TU holds every function and global variable defined in those files (whole project, not only what `main` reaches).
- Without `-xtu`, `slang` behaves as today: one SPIR file per source file.
- `-xtu` with no compile database, or with no source, exits non-zero with a clear message.

## RD2: Cross-TU definitions are merged by Clang
- kind: internal-behavior
- A definition map keys each externally visible function and variable definition across the project. Clang's AST importer brings those definitions into one host AST. The existing SPIR generator runs once on that AST.
- A `static` function or variable keeps one distinct entity per TU. Its name is `static::<tu name>::<name>`, the same form `span link` produces.
- An extern variable defined in one TU and used in another is one entity. An address-taken function from another TU is one entity.
- Two strong definitions of one name, and incompatible declarations of one name, give an error that names both TUs. An external with no definition in the project (for example a libc function) stays an external declaration.

## RD3: Benchmark parity and timing
- kind: internal-behavior
- On `401.bzip2`, `456.hmmer`, and `458.sjeng`, `slang -xtu` writes one SPIR file that `span load --check` accepts. Its function names equal the union of the function names of the per-file outputs.
- `make dev-suite` gets an xtu stage. It reports PASS or FAIL per benchmark and the wall time of the per-file path (slang plus link) and of the xtu path.

## RD4: Everything runs in the dev container
- kind: software-interface
- Build, lit tests, benchmark runs, and the coverage build run in the `span-dev` container (Linux, LLVM 19) through `scripts/run_in_docker.sh`. Each has one `make` command.

## RD5: Strong tests and coverage
- kind: internal-behavior
- Unit-style lit cases per part (flag, map, import, conflict diagnostics), integration cases per boundary (slang to span load, xtu versus `span link`, driver), and one e2e.
- A coverage build (`make slang-cov`, in the container) runs the slang lit suite. `llvm-cov` reports at least 85% line coverage of the new cross-TU code. The rest of `slang` is reported, not gated.

## RD6: `span link` stays as it is; the xtu path must beat it
- kind: internal-behavior
- This sibling does not change `span link` (its multi-TU defect is fixed later).
- On the multi-file cases where `span link` is correct, the xtu output and the linked output hold the same function names. `span link` also drops global names (every run on `foo.c`+`bar.c`), so for globals the xtu output must equal the union of the per-file outputs and contain every global name that `span link` keeps. On the case where `span link` fails (`test/e2e/multi_file_cross_call.test`), an inter analysis from `main` over the xtu output passes.

## RD7: `span slang --xtu` passes the flag through
- kind: end-user-interface
- `span slang` already passes its arguments to `slang`. It passes `-xtu` and the output-name flag the same way, with a driver test. No new subcommand and no separate binary.
