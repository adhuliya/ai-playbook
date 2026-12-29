# Agent notes

## API facts from M2 (for M3 onward)
- Constructors now return errors: `TU.NewVar`, `NewConst`, `NewFunction`, `GetUniqueLabelId`, `NewCallSiteId`, `GetUniqueBBId`, `GetUniqueCFGId`, `AddSrcFile`, `GenerateEntityId`, `NewBasicBlock`, `NewControlFlowGraph`; `EnsureCFG` and `EnsureFuncCFG` return `(Graph, error)`; `AddInsn`, `AllocateInsnId`, `AllocateInsnIdsForGraph` return `error`. Exhaustion wraps `spir.ErrIDsExhausted`.
- Packing builders (`ValX`, `BinX`, `CallX`, Insn builders, `SetInsnId`, `GenKindPrefix16/32`) panic with `*LimitError`; the loader validates first. Loader helpers: `InsnFromBitInsn`, `ExprFromBitExpr`, `TU.LookupInternalEntityId`, `NewBasicVTChecked`, `idgen.AllocateIDErr`. `CreateInsnFromBitInsn` and `CreateExprFromBitExpr` keep their signatures and panic on error (the linker uses them).
- Immediates: one policy for `NewConst`, the loader, `IsImmediateInt20` (integers only; signed -524288..524287, unsigned 0..1048575).
- Slang-origin load: wire id 1 maps to `tu.globalInit`; `GlobalVars()` includes slang globals. `usesPackedIds` (`proto_version.go`) decides the id space: `id_space` first, else `origin`.
- Proto 0.1.0 header fields: `proto_version`, `id_space`, `global_init_fid` (packed space only).
- The golden `span/pkg/spir/testdata/old_v001_smoke.spir.pb` needs `git add -f` (`*.pb` is ignored).

## For the user (not changed; CONV9)
- `linker.go` calls `idgen.AllocateID` at three places; exhaustion gives id 0 silently.
- Defects found and fixed here are in the journal; D1 (`SetInsnId` zeroing first-half operands in the CFG copy) affected every analysis input, but no existing analysis result changed.

## Deferred proto and layout points (from `ir-review.md`)
- P15 (source locations without file), P16 (carry `member_access`, `anonymous`, record member order) are settled in M4/M5 where the lossless text form needs them.
- P21 non-additive candidates: no change in v1.

## Facts from M3
- Verifier API: `spir.Verify(tu, VerifyOptions{Werror, Disable}) []Diagnostic`, `HasErrors`, `Rules()`; ids `E/T/I/L/G/C/F` + 3 digits, `X000` internal. Read-only; builds a private CFG with `ConstructCFG`. Docs: `docs/spir-verify.md`.
- `span verify` prints INFO log lines to stdout by default; use `--log-level=error` for clean output.
- A TU built with `NewTU()` loses its global-init function type on a write and read; Go tests that need a file load from `span/pkg/spir/testdata/old_v001_smoke.spir.pb`.
- Linked output is nondeterministic in error counts between runs (bzip2 542-691).
- `example_tus.go` got `exampleMainQT()` because `NewFunction` rejects a non-function type since M2.

## Facts from M4
- Text API: `spir.WriteText(w, tu, TextOptions{CFG, Loc})`, `FormatText`, `DefaultTextOptions`, `TextVersion`. Spec: `docs/spir-text.md`; the line regex table (`## Line kinds`) is read by `TestSpirDumpParse`. Goldens `span/pkg/spir/testdata/golden/*.spirt` (`go test ./pkg/spir -run TestDisGolden -update`); fixtures `testdata/{carry,text}/*.spir.pb` need `git add -f`.
- Syntax: `spir-text 1`, `units bits|bytes`, locations `  @LINE:COL`, repeated names `name~k`, labels `L1..`, field operand `RECORD.field` (`#k` for repeats), records `LABEL`/`LABEL~k`, types one space-free token, `<size,align>` when not the unit default, CFG as `; cfg:` comments, `; unsupported: KIND iN` for `INIL ISELECT IUSE_KILL`.
- Not in text (so not equal after assembly): ids of entities/instructions/blocks/call sites/types, map order, operand and literal locations, source file table, basic-block form, function-type parameter entity ids.
- Data quirks as stored: slang `float` is kind f64 size 32; `const char *` prints `ptr.void(u8)`; record sizes, bit-field widths and `const` are not written by slang; anonymous members repeat one generated name.
- `span dis` logs on stderr, default `--log-level warn` (annotation `span.logToStderr`, `LogConfig.Out`).
- DD for M5: the text must be re-readable; `fn{@0:0}` is printed for a hand-built function type whose function has a location.

## Facts from M5
- Assembler API: `ParseText(r, name)`, `AssembleText(src, name)`, `AssembleTextWith(src, name, AssembleOptions{NoVerify, Warn})`; errors `*TextError{File, Line, Col, Msg}`, `*VerifyError`. `Equivalent(a, b) error` message form `equivalent: <what>: <a> != <b>`; sizes compared in bytes; assignment kinds are one class.
- Types built outside the loader must be entered in `tu.qualTypes`, otherwise a write merges array types of different sizes (`valueTypesEqual` in `equal_tu.go` compares by kind and structure). The editor (M6) must do the same for new types.
- `span as` and `span dis` log on stderr (annotation `span.logToStderr`); `Env.Stdin` exists for `-`.
- Fuzz: `cd span && go test ./pkg/spir -run xxx -fuzz=FuzzAssemble -fuzztime=60s`; seeds under `span/pkg/spir/testdata/fuzz/FuzzAssemble/`.
- M5 lit wrappers compare `dis` text twice, not `Equivalent`; `Equivalent` is exercised in Go tests on fixtures and benchmark outputs.

## Facts from M6
- Editor: `NewEditor(tu, fn) (*Editor, error)`; work on a copy; `Commit()` verifies (per-rule, per-function error count must not grow; warnings never block) and swaps atomically. Details in `docs/spir-edit.md`. Temps and locals made with `NewTemp`/`NewLocal` are entered at Commit even if unused; unused labels and call sites are freed. Graph-only function bodies cannot be edited (error).
- Static locals can be operands in any function (the global initializer names statics of other functions).
- Existing-code defects (not fixed): `ArrayVT.size` vs `GetSize()`; `tu.namesToId` not filled for variables by loader/assembler; `ensureTypeEid` allocates ids on write.

## Facts from M7
- `transform.Pass{Name, Run(tu) (changed, err)}`, `Register/Lookup/Names`, `Pipeline{Passes, VerifyEach, PrintAfter, Out}.Run`. Passes use `edit_each.go` helper over every function with a body. `span opt` input by extension or `spir-text` content; binary input needs `-o`.
- Perf: `Editor.Commit` verifies the whole TU per changed function (quadratic); consider function-scoped verify before running opt on large TUs.

## Where the quirks live (user request, 2026-12-11)
- `docs/spir-quirks.md` (113 entries: open defects, quirks, limits, fixed history, testing gotchas, decisions) and `span/pkg/spir/dev-guide.md` (16 must-know rules). Pointers: README index, `span/dev-guide.md`, `span/pkg/transform/README.md`. Keep the catalog current: add an entry whenever a defect is found or fixed. Refresh OD28/H6 (coverage number) and the baseline "after" row when m9-cov finishes. The botbot panic is an assertion at `analyze.go:447`, not a nil dereference; only `span as` prints verifier warnings on stderr (`span verify` prints them on stdout).
