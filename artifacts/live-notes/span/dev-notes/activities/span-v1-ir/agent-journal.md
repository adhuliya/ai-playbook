# Journal

## Created: Reviewed SPIR: verify, text, assemble, edit, and draw (→ Planning)
- goal: review and harden SPIR; add `span verify`, `span dis`, `span as`, `span opt`, `span viz`; retire the old dumps
- from: derived-from `span-v1` (M3)
- next: file review, then `approve-plan` and `conventions-ok`

## Approved: reviewed SPIR plan (Planning → Approved)
- 9 milestones (M1-M9); RD1-RD11, DD1-DD12; e2e `scripts/run_in_docker.sh make test dev-suite go-cov` (M9)
- next: `conventions-ok`, then `start-building`

## Building: start reviewed SPIR (Approved → Active)
- gates passed: `kind` full, `approve-plan`, `conventions` ok; M1-M9 unchecked; `continue` ask
- next: M1 (audit, review report, `make go-cov`, baselines)

## Milestone: M1 audit, review report, coverage and baseline tooling
- `artifacts/ir-review.md` (21 proto findings P1-P21, layout limits, API gaps, verifier rule candidates, old dump inventory, defect candidates D1-D8); `make go-cov` (baseline `span/pkg/spir` 57.7%, `cmdline` 86.1%, old files 60.4% with `spir.pb.go` and `linker.go` filtered); `make ir-baseline` (`artifacts/ir-baseline.md`: bzip2 xtu 3.7 MB heap, hmmer xtu 11.0 MB, sjeng xtu 4.9 MB)
- evidence: `make go-cov`, `make ir-baseline`, `make test-unit`, `scripts/check_repo_hygiene.sh` ok
- next: M2 (D1-D8 failing tests first, then proto version and limits)

## Milestone: M2 additive proto changes and hardened layout
- proto 0.1.0: `proto_version`, `id_space`, `global_init_fid`, `reserved 3`, comment fixes, deterministic write; old files load as 0.0.1; newer major rejected. Allocators now return errors (`ErrIDsExhausted`), packing builders panic with `*LimitError`, loader returns errors; defects D1-D9 fixed (D1 `SetInsnId` kept operands, D2 `ICOND` false label, D3 global-init mapping and `GlobalVars`, D4 exhaustion error, D5-D9); `span/pkg/spir` coverage 64.4% (66.2% old files)
- evidence: `make gen-proto slang test` green (slang lit 156/156, span lit 148/148, e2e 7 + 1 XFAIL), regeneration idempotent, `make go-cov`, hygiene ok after fixing the test-inventory count inline
- next: M3 (verifier and `span verify`)

## Milestone: M3 whole-IR verifier and `span verify`
- `spir.Verify` with 69 rules (50 errors, 19 warnings) in `span/pkg/spir/verify*.go` (97.9% covered); `span verify` (`--werror`, `--list-rules`, `--disable`); `load --check` fails on verifier errors, `link --check` prints them only (linker defect, CONV9); 172 corpus lit tests; verify stage in `scripts/dev-suite.sh`; `docs/spir-verify.md`
- findings: per-file and xtu outputs of the dev benchmarks have 0 errors; linked output 575/4210/1593 errors (linker); two link lit tests changed from `load --check` to `load` on linker output; `NewTU()` loses the global-init function type on a write and read; about 25 rules fire on no local file (recheck at M7)
- evidence: `make test` (span lit 320/320), `make dev-suite`, `make go-cov`, hygiene ok
- next: M4 (text form and `span dis`)

## Milestone: M4 text form and `span dis`
- round 1: the IR now carries what the text needs (`RecordMember` list, `member_access`, `anonymous`, instruction and entity `line:col`, `NewTU()` global-init type fix in the serializer); round 2: `docs/spir-text.md` (19-row regex table), printer `span/pkg/spir/text_{print,names,types}.go`, `span dis FILE [-o] [--no-cfg] [--no-loc]` (logs on stderr, default `warn`), 5 goldens, 172 `ir/dis` lit tests
- decisions: DC14 (line:col only), DC15 (structural types), DC16 (trailing `@LINE:COL` token, user suggestion)
- evidence: `make test` (span lit 492/492), `make dev-suite`, `make go-cov` (new files 97.0%, old 74.5%), hygiene ok; dis of dev benchmark xtu outputs 0.06-0.19 s
- exceptions: forced 5-line edit in `linker.go` `remapQualTypeRec` (type change of `RecordVT.members`; CONV9); `scripts/check_repo_hygiene.sh` counts untracked Go tests; `LogConfig.Out` in `logger.go`
- known: `span dis` fails on old-linker output (a global's parent function is dropped); the linker omits instruction locations for the second and later TUs
- next: M5 (assembler and round trip)

## Milestone: M5 `span as`, `Equivalent`, and the round trip
- `spir.Equivalent(a, b) error` and `EquivalentDiffs` (`equivalent.go`, 99.4%); assembler `ParseText`, `AssembleText(With)` with `*TextError` (`file:line:col: message`) and `*VerifyError` (`text_lex/parse/parse_types/build.go`); `span as FILE -o OUT [--no-verify]` (stdin `-`, nothing written on error); `FuzzAssemble` with 67 seeds (two 60 s runs, ~9.5 M execs, no crasher); 184 `ir/as` lit tests; dev-suite round-trip stage (10/10, 58/58, 20/20 files)
- findings: the printer `units` vote counted all type objects and broke `dis(as(dis(x)))` for bzip2 (fixed, goldens unchanged); the serializer merges unregistered array types that differ only in size (assembler registers its types in `tu.qualTypes`; `valueTypesEqual` unchanged); the text cannot hold unused call-site entries (C002) or the second `addrof` operand of `&a[i]` in global initializers (I017); cast qualifiers are not kept by a write
- evidence: `make test` (span lit 676/676), `make dev-suite`, `make go-cov GO_COV_GATE=1` (new files 97.6%; old 74.7% vs 80% gate), hygiene ok, fuzz 60 s clean
- next: M6 (editor)

## Milestone: M6 editor
- `NewEditor(tu, fn)` with `InsertInsn`, `ReplaceInsn`, `DeleteInsn`, `SplitBlock`, `MergeBlocks`, `NewTemp`, `NewLocal`, `NewLabel`, call-site helpers, atomic `Commit` (rebuilds labels, call sites and CFG; rejects growth of verifier errors per rule and function; a failed commit leaves the TU byte-identical); `edit*.go` at 95%+; `docs/spir-edit.md`; stress test over every fixture and example TU (identity, nop insert/delete, split-merge, calls, failing commit) and a 1500-TU random no-panic test
- findings (existing code, not fixed): `ArrayVT.size` reads 0 on a loaded array (use `GetSize()`); the loader and assembler do not fill `tu.namesToId` for variables (`GetEntityId(name)` panics); writing a TU allocates type ids from `tu.idGen` (`ensureTypeEid`)
- evidence: `go test ./pkg/spir/...`, `make test` (span lit 676/676), `make dev-suite`, `make go-cov` (new 97.6%, old 74.8%), hygiene ok
- gap: editor not run on dev benchmark outputs
- next: M7 (transform pipeline, passes, `span opt`)

## Milestone: M7 pass pipeline, reference passes, `span opt`
- `span/pkg/transform`: `Pass`, registry, `Pipeline{VerifyEach, PrintAfter}` (a broken pass is reported by name and later passes do not run), passes `nop-removal`, `unreachable-removal`, `label-cleanup` (idempotent, on the editor); `span opt -passes=a,b [--verify-each] [--print-after-all] [--list-passes] [--no-verify] FILE -o OUT` (`.spir.pb` or `.spirt` in and out; `-passes=` single-dash rewritten in `app.go`); 177 lit tests (171 corpus idempotence wrappers); dev-suite opt stage (9/9, 57/57, 19/19 files, `cmp` idempotent); `docs/spir-opt.md`
- severity recheck: no rule changed; after opt no errors on the 85 dev benchmark files; C007 and E009 remain warnings (G006 on the partial `misc/spir-spec2017` run)
- findings (existing code, not fixed): `Editor.Commit` verifies the whole TU per changed function, so `opt` is quadratic (xtu output: bzip2 3.9 s, hmmer 47.5 s, sjeng 5.25 s; gcc per-file with verify-each too slow); `NewEditor` has no sentinel error for graph-only bodies (check `HasBody`); `401.bzip2/linked.spir.pb` fails to load (linker)
- evidence: `make test` (span lit 853/853), `make dev-suite`, `make go-cov` (new 97.5%, old 74.8%), hygiene ok
- next: M8 (`span viz`)

## Milestone: M8 `span viz`
- `span viz --cfg|--callgraph [--func F] [--loc] [--max-insn N] [--render svg] [-o OUT] FILE` (`.spir.pb` or `.spirt`); DOT to stdout; CFG nodes `bb<k>` with `span dis` instruction text, entry and exit marked, edges `T`/`F`; call graph nodes `f:<name>`, one `<indirect>` node, dashed externals, edge labels `c<k>@l<line>` (changed from the DD9 wording `site<id>@line<line>`: ids are not renumbering-stable); 7 DOT goldens; 179 lit tests (171 per-program wrappers need Graphviz); dev-suite viz stage (bzip2 only, parses with `nop`); `docs/spir-viz.md`; `span/test/lit.cfg.py` gets a `graphviz` feature
- findings: Graphviz layout is the limit (bzip2 `BZ2_decompress` 907 nodes: `dot -Tcanon` over 60 s; hmmer `ReadSELEX` 433 nodes: 0.33 s), no node cap added; `ConstructCFG` drops the false edge for a self-targeting branch; `FunctionsSorted` sorts by name only; dev-suite PASS line lists viz for all benchmarks though it runs on bzip2 only
- evidence: `make test` (span lit 1032/1032), `make dev-suite`, `make go-cov` (new 97.6%, old 74.8%), hygiene ok
- next: M9 (needs user confirmation of the old dump removal list first)

## M9 partial: e2e added; removal waits for the user (CONV8)
- `test/e2e/ir_pipeline.test` and `ir_pipeline_xtu.test` (slang, dis, as, verify, opt, viz, analyze; analysis facts equal the direct run after masking block ids and entity ordinals); `make test`, `make dev-suite`, hygiene pass; committed
- findings: `span analyze --analysis=botbot --mode=intra` panics (nil dereference at `span/pkg/analysis/analyze.go:448`) on a program with a two-successor block, also on the direct slang file; `span as` and `span verify` print verifier warnings on stderr at `--log-level=error`; slang output for the test program has 6 warnings (duplicate temp names, unreachable blocks, call-result type mismatch)
- next: user answers `approve-removal` / `keep-old-dumps` on `artifacts/m9-removal-proposal.md`

## M9 removal approved
- user: `approve-removal` as listed (no items to keep); m9-remove started (`dis-covers-old-dumps` first, then removal, `old-dump-flags-removed`, docs and prompts)

## M9 old dumps removed
- removed (user-approved): `dump.go`, `verify_dump.go`, `verify_report.go`, `callgraph.go`, `verify_dump_test.go`, `dump_txt.test`, `TU.Dump` and helpers; flags `--dump-*`, `--render`, `--verify-report*`, `--cfg-all`, `--dump-txt`; `TuBasename`/`sanitizeFileStem` moved to `util.go` (`analyze --dump-facts` uses them); `checkLinked` in `link.go` now returns only an error; `dis-covers-old-dumps` (names, counts, edges frozen as literals in `dis_covers_old_dumps_facts_test.go`), `old_dump_flags_removed.test` (17 flags); prompts and docs moved to `span dis`, `span viz`, `span verify`
- findings: `TU.Dump` overflowed the stack on a self-referencing record (`RecordVT.String`/`QualVT.String` recursion through the pointer member, still in `types.go`); now-dead-but-tested helpers (candidates for a later approved removal): `Env.commandLine`, `Env.Args`, `GenerateDotGraphForCFG`, `InsnStringCFG`, `wrapCFGDotLine`, `escapeDotLabel`; old-files coverage 77.9% (gate 80%; was 74.8% before M9; weakest: `context.go`, `entitystack.go` 0%, `tu_query.go`, `validate_load.go`, `expressions.go`, `TU.go`, `graph.go`, `equal_tu.go`)
- next: m9-cov (coverage to 80% old, `make ir-baseline` after, amend `linker-unchanged`), then collator

## Milestone: M9 retire old dumps, e2e, coverage gate
- removed the old dumps (user `approve-removal`), `dis-covers-old-dumps` (frozen names, counts and edges), `old_dump_flags_removed.test` (17 flags), prompts and docs moved; `test/e2e/ir_pipeline.test` and `ir_pipeline_xtu.test`; ten new test files, old files 77.9% -> 90.5% (new 97.6%), `make go-cov GO_COV_GATE=1` passes; `String` recursion on self-referencing records fixed; `make ir-baseline` after: read time unchanged, convert time up 1.4x to 2.6x (partly reduced with `slices.Sort`), heap +7% to +22% (OD35); `linker-unchanged` amended: one hunk in `remapQualTypeRec` (M4, CONV9 exception)
- extra (user request): `docs/spir-quirks.md` (catalog) and `span/pkg/spir/dev-guide.md`
- evidence: `make test` (slang 156, span lit 1032, e2e 9 + 1 XFAIL), `make dev-suite`, `make go-cov GO_COV_GATE=1`, hygiene ok, collate pass
- next: `mark-completed` by the user

## Milestone: M10 cleanup (user request)
- dead code with no non-test user removed (list in `bg/M10/cleanup.md`; `EntityStack` and `MainFuncIdSafe` kept: used by `callstrings.go` and `livevars.go`; `DefaultEnv` takes no argument); fixes: `Expr.HasDeref` reads operand 1 (80 and 513 analysis runs, 0 diffs), `ReplaceWithPointee` doc corrected (panic kept), `FunctionsSorted` ties by function id, `ConstructCFG` keeps the false self-edge, `NewEditor` wraps `ErrNoInsnList`, dev-suite PASS line names the stages that ran, `span as` is quiet at `--log-level=error`, sorted wire ids computed once per load (`wireOrder`; convert time -22% to -29% against M9)
- deferred: function-scoped verify in `Editor.Commit` (OD22): one `Verify` of hmmer xtu is 73 ms, 78% TU-level, so scoping gains at most 1.3x; `span opt` on hmmer xtu 46.6 s (was 47.5 s)
- evidence: `make test` (span lit 1032, e2e 9 + 1 XFAIL), `make dev-suite`, `make go-cov GO_COV_GATE=1` (old 91.1%, new 97.6%), hygiene ok, collate pass
- next: `mark-completed` by the user

## Complete: Reviewed SPIR: verify, text, assemble, edit, and draw (Active → Complete)
- shipped: versioned proto and checked limits; `span verify` (whole-IR verifier); lossless `.spirt` text with `span dis` / `span as` and `Equivalent`; editor with atomic `Commit`; `span/pkg/transform` pipeline with three passes and `span opt`; `span viz` (CFG and call graph DOT); old dumps retired (user `approve-removal`); M10 dead-code removal and small fixes; catalog `docs/spir-quirks.md` and `span/pkg/spir/dev-guide.md`. Paths in `spec-design.md` Traceability. Gates: `scripts/run_in_docker.sh make test dev-suite go-cov GO_COV_GATE=1` green (old files 91.1%, new 97.6%, span lit 1032, e2e 9 + 1 expected XFAIL).
- decisions and gaps: linker untouched except one `remapQualTypeRec` hunk (CONV9), defects OD1 to OD7 left to the user, two link lit tests weakened; `botbot` assertion left to `span-v1-engine`; OD22 and OD35 deferred; global-init name kept (N16); `EntityStack` and `MainFuncIdSafe` kept (used by analyses).
- next: `create-guide` (no `artifacts/guide-for-users.md`); optionally `remove-review-comments`; `detailed-design` (Decisions section DD1 to DD12 has grown).
