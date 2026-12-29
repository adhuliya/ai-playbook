# Agent notes

## Audit: slang entry path and single-context assumptions (M1)

Note: `genir.cpp` is not in `slang/CMakeLists.txt`; the generator lives in `main.cpp`.
- Entry: `slang/src/main.cpp` `main()` parses flags with `CommonOptionsParser` (`-p`, source list, `-out-dir`, `-bit-spir`, `-py-spir`), builds one `ClangTool` over the source list, and calls `Tool.run(newFrontendActionFactory<slang::ASTAction>())`.
- `ASTAction::CreateASTConsumer` returns a new `SlangASTConsumer` per source file; the tool builds and frees one `ASTContext` per file, in sequence. Only one AST is alive at a time.
- `SlangASTConsumer::HandleTranslationUnit(Context)` (main.cpp ~6318) creates `new SpirGen(&Context)` (leaked), then: `slangInit(TU)`, `handleGlobalInits(TU)`, `FuncVisitor::TraverseDecl(TU)` (calls `handleFunctionDecl` per `FunctionDecl`), `checkEndOfTranslationUnit` (writes the file).
- No state crosses files: `SpirGen` and its `SlangTU stu` (main.h ~452) are new for each AST. A cross-TU mode must own one `SpirGen` and feed it decls of several ASTs.
- Output name: `SlangTU::getOutFilename(suffix)` = `<OptOutputDir or ".">/<tuName><suffix>`. `tuName` = basename of the main file's real path, set in `slangInit`. `.spir.pb` written by `writeProtoToFile(bittu, ...)` (util.cpp) when `-bit-spir` (default true); `.spir.py` only with `-py-spir`.
- Output dir is not created; `writeProtoToFile` prints an error when the open fails. Two inputs with the same basename in one run overwrite each other.
- `slangInit` also sets `bittu.tuname`, `abspath`, `origin` from the main file. A merged cross-TU result needs its own name and path rules (host file, or a chosen name).
- `Ctx` (`ASTContext*`) is a `SpirGen` member used for: `Ctx->getSourceManager()` (line, col, filename, `isInSystemHeader`, `getMainFileID`), `Ctx->getTypeInfo`, builtin types (`Ctx->IntTy`, `VoidPtrTy`, ...), `Ctx->getParents` (parent map of the host AST only).
- Source locations: `getSrcLocBit` and `getLocationString` call `Ctx->getSourceManager()` on `decl->getBeginLoc()`. A decl imported into the host AST has a valid `SourceLocation` in the host `SourceManager` only if the importer maps it; the host `Ctx` must own the decl, else line, col, and file name are wrong.
- `getMainFileID` is used once, in `slangInit`. System-header skipping (`isInSystemHeader`) is used in `handleFunctionDecl` and `handleGlobalInits`; it also depends on the owning `SourceManager`.
- `funcMap` is `unordered_map<uint64_t, SlangFunc>` keyed by decl address; `varMap` and `recordMap` also use decl addresses. Entity ids (`bitFunc.fid`, `entityinfo`, `datatypes`) are the same addresses. ASTs alive in one process give distinct addresses; an imported copy is a new decl, so a function declared in two TUs has two ids unless a declaration is resolved to its definition before generation.
- `handleFuncNameAndTypeBit` takes `getDefinition()` when `isDefined()`, so a declaration whose definition was imported maps to the definition's address.
- Names: `convertFuncName` = `FUNC_NAME_PREFIX` + name; `namestoids` is filled with `insert`, so a second function of the same name is silently dropped there. Static functions (`isStatic()`) get `qtype = QGLBL_STATIC` and keep the plain name; two statics with one name in one pass would collide in `namestoids`.
- `handleGlobalInits` walks only `TU->decls()` `VarDecl`s and creates the special function `K_00_GLBL_INIT_FUNC_ID` (1); one init function per `SpirGen`, so global inits of imported decls must be in the host TU decl list.
- `slang/src/genir.cpp` is not in `slang/CMakeLists.txt` (only `main.cpp`, `spir.pb.cc`, `util.cpp`); it is not built.
- Hook for a cross-TU mode: in `main()` after option parsing, branch on a new `-xtu` flag: build all ASTs with `ClangTool::buildASTs`, import into the first, then run the existing consumer steps once on the host `ASTContext`. New code goes in new files `slang/src/xtu.cpp` and `slang/src/xtu.h` (not created yet); `slang/CMakeLists.txt` needs the new `.cpp` in `add_executable`.
- Lit finds `slang`: `slang/test/lit.cfg.py` loads `test/lit.common.py`, which fixes `slang_bin = <repo>/slang/built/slang` (fatal when missing). No env override (`SLANG_BIN` is not read there). It defines `%slang`, `%dslang`, `%gen_spir`, and sets env `SPAN_SLANG` and `CORPUS_DIR`. `test/tools/gen_spir.sh` runs `$SPAN_SLANG` (or `$SPAN_SLANG_CMD`). `slang/test/run-tests.py` finds `lit.py` under `/usr/lib/llvm-*/build/utils/lit/` and runs it on `slang/test`; its `--build-dir` only sets `SLANG_OBJ_ROOT`, which nothing reads.
- `SLANG_BIN` is read by `span slang` (driver) and `scripts/dev-suite.sh`, not by lit.
- Coverage run: `scripts/slang-cov.sh` writes `slang/built-cov/lit/lit.cfg.py`; it loads the suite config, then prepends `%slang` and `%dslang` substitutions and sets `SPAN_SLANG` to `slang/built-cov/slang`. It needs `slang/built/slang` to exist (the suite config checks it); the script runs `make slang` when it is missing.
- Clang selection: Makefile `CMAKE_CLANG` (`/usr/lib/llvm-19/bin/clang` and `clang++`); `make slang-cov` passes it to the script.
- Baseline (143/143 lit tests, container, clang 19): line coverage of `slang/src` without `spir.pb.*` = 44.60% (5168 lines, 2863 missed). Per file: `main.cpp` 44.11%, `util.cpp` 35.29%, `main.h` 53.41%.
- Xtu code: none yet (`slang/src/xtu*.cpp` absent); the script prints `xtu code: none yet`.

## M2 merge-step contract (from the M2 job)
- `XtuDefMap` (xtu.h): `std::map<USR, vector<XtuDef>>`; a name with two strong definitions keeps both entries (`Tu`, `File`) so the merge reports the clash. `lookup(usr)`, `sortedDefs()`.
- `XtuDef::Decl` is the defining `NamedDecl*` inside its `ASTUnit`; valid only while the `Units` vector in `runXtu` lives. Keep the ASTUnits alive; import from them into host = TU 0.
- TU index = position in the source list: command-line order when files are named; sorted absolute path when the database is used.
- Statics are absent from the map by design; the merge names them `static::<tu>::<name>`. Tentative `int x;` counts as a definition (one per TU); `extern int x;` does not. System-header functions are skipped.
- `runXtu` ends with `slang: -xtu merge is not implemented yet` (exit 1); M3 replaces that tail. `XtuOptions::OutName` is validated already.
- `-p` must name the database directory. A file path makes the parser fall back to an empty fixed database (existing tests via `%gen_spir` pass a file and silently use fallback flags; not changed).
- `-extra-arg` adjusters are not applied on the no-source database path.

## M3 results and limits for M4 (from the M3 job)
- Interface: `runXtu(Parser, Opts, Generate)` loads, builds the map, merges, then calls `Generate(XtuProject&)` (`main.cpp` `generateProjectSpir`). `XtuProject::hostContext()`, `owningTuName(const Decl*)`.
- Importer: one `ASTImporter` subclass per unit 1.. over a shared state; `HandleNameConflict` allows clashes except between externally visible functions/variables (then the default error). Each unit is imported with the cwd set to its compile-command directory, then `loadFileContents` preloads buffers; diag clients are replaced by `IgnoringDiagConsumer` (the text printer crashed on a tag mismatch).
- Output: `<out-dir>/<-xtu-out>`; `tuName` = output file name; statics keyed `static::<tu>::<name>` in `namesToIds` (`strVal`/`fname` unqualified, as `span link`). Locals of statics qualified too.
- M4 must handle: (1) two strong definitions of one name with the same type merge silently (first wins); the duplicate check must run on the map before `merge` (`XtuDefMap::lookup` size 2); (2) different types fail in the importer with a generic line naming only the second file; the importer's error text is dropped; (3) tag conflicts are allowed unless an externally visible entity clashes; (4) per-file mode can give two `BitFunc` records for prototype plus definition (left as is).
- Case added beyond the plan: `xtu-import-conflict`.
- Scratch from the collator in `not-for-git/m3col/` (previous-commit build and outputs); delete only after the user confirms (at `mark-completed`, `delete-tmp-files`).

## M4 results (from the M4 job)
- Error wording (stable): `slang: -xtu duplicate definition of '<name>' in <file>, <file> and <file>` (before any import, exit 1, no output file); `slang: -xtu incompatible declarations of '<name>' in <file> and <file>: type mismatch`; other importer failures: `slang: -xtu cannot import '<name>' from <file>: <importer error>`.
- A tentative `int x;`, an `extern` declaration, and a non-externally-visible `inline` do not count as duplicate definitions.
- `span link` on `foo.c`+`bar.c` drops all `g:` names (collator saw it 8 of 8; the worker saw `g:x` kept in half the runs). Other pairs lose function names too (`global_def`+`global_use`, `fnptr_def`+`fnptr_use`, `type_def`+`type_use`); `static_vs_extern_a/b` fails to link. Carry-over for the later linker fix: the test can then require equality of `g:` names.
- Limit: a conflict between two bare `extern` declarations with no definition anywhere is not reported.
- Undefined externals: `slang` prints `ERROR: ... No body for function` on stderr per bodiless prototype (same in per-file mode); exit 0.

## M5 results (from the M5 job)
- Dev-suite xtu stage: `span slang -p <benchmark dir> -xtu -bit-spir -out-dir <benchmark>/out/xtu`, `span load --check`, then name parity of `f:` keys (set comparison; the `static::<tu>::` prefix is stripped on the xtu side). Logs under `<bench>/out/`: `xtu.log`, `files.funcs`, `xtu.funcs`, `funcs.diff`.
- Timing (container, final run): `401.bzip2` per-file 0.9 s, xtu 0.2 s; `456.hmmer` 23.7 s vs 1.3 s; `458.sjeng` 2.3 s vs 0.3 s.
- Benchmark failure fixed: declared-but-uncalled functions were missing in xtu output (`collectImportRoots` now also imports bodiless non-system declarations of units 1..); lit case `xtu-prototype-only`.
- Limits: parity is a set comparison (same-named statics in two files collapse; a body-versus-bodiless difference is not seen); variable declarations are not roots; two files declaring one function with different types and no definition now raise `incompatible declarations`.
- Collator scratch on the host: `/tmp/m5-neg.sh`, `/tmp/m5-test-devsuite.log`, `/tmp/m5-cov.log`; `not-for-git/m3col/` (previous build, M3 collator).
