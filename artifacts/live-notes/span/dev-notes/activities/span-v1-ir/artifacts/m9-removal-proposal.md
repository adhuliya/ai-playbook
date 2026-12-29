# M9 removal proposal (CONV8: needs the user's confirmation before anything is deleted)

Source: `ir-review.md` "Old dump inventory", re-checked against the code at the M8 commit. The new commands that replace them are all committed: `span dis` (text and CFG comments), `span viz --cfg`, `span viz --callgraph`, `span verify`.

## Replacement map (what the old dump showed, and where it is now)

| Old dump | New |
|---|---|
| `--dump-funcs`, `--dump-externals`, `--dump-globals`, `--dump-records` (Markdown tables) | `span dis`: `func`, `declare`, `variable`, `record` lines with linkage, types, locations |
| `--dump-locals`, `--dump-uses` (with `--dump-func`) | `span dis`: variables inside each `func`; every operand is on the instruction line (a per-function filter is not offered: use `grep`/`awk` on the text, or `span viz --cfg --func F`) |
| `--dump-calls` (`*.calls.dump.dot/.md`) | `span viz --callgraph` (DOT; call-site labels; `<indirect>`; dashed externals). The Markdown caller/callee table and node/edge counts are NOT reproduced |
| `--dump-cfg`, `--cfg-all`, `--dump-func` | `span viz --cfg [--func F]` and `span dis` CFG comment lines |
| `--dump-global-init` | `span dis` (the global-init function is the first `func`) |
| `--verify-report`, `--verify-report-dir`, `--verify-report-inputs`, `INDEX.md` tree | `span verify` (rules, severities, `--list-rules`) plus `span dis` / `span viz` per file. The timestamped `INDEX.md` tree and the per-stage summary (function, variable, type, instruction counts) are NOT reproduced |
| `--render` | `span viz --render svg` |
| `--dump-txt` and `TU.Dump` | `span dis` (sorted, deterministic, complete). The raw `entityIdMap` / numeric id listing is NOT reproduced (ids are not part of the text form by design) |
| `--dump-dir` | `-o` of `dis` / `viz` |

Kept (not old dumps): `analyze --dump-facts`, `--report-dir`, `--check` (`ValidateLoadedTU` + `Verify`), `ConstructCFG`.

## Proposed removals

CLI flags (the flag then fails as unknown; `old-dump-flags-removed` tests that):
`--dump-funcs --dump-globals --dump-externals --dump-records --dump-locals --dump-uses --dump-calls --dump-cfg --dump-global-init --dump-func --dump-dir --render --verify-report --verify-report-dir --cfg-all --verify-report-inputs --dump-txt`

Go code:
- `span/pkg/cmdline/dump.go` (`DumpConfig`, `DefaultDumpConfig`, `Options`, `anyFlat`, `addFlags`), and the `Dump` fields and calls in `load.go`, `link.go` (`writeVerifyReport`, `linkedBaseName` if unused afterwards), `Common.DumpTUTxt` in `app.go`.
- `span/pkg/spir/verify_dump.go`, `verify_report.go`, `callgraph.go` (and the tests `verify_dump_test.go`, `TestCallGraph_*`).
- `span/pkg/spir/TU.go`: `TU.Dump`, `dumpDataTypes`, `dumpLiterals`, `dumpVariables`, `dumpFunctions`, `dumpLabels`.
- Old tests: `span/test/ir/dump/dump_txt.test`; the old-dump cases in `span/pkg/cmdline/loadlink_test.go` (`TestLoad_CheckAndDump`, `TestLoad_VerifyReport`, `TestLink_DumpsAndVerifyReport`, the "bad dump dir" case, `TestDumpConfig_OptionsAndFilter`) and `app_test.go` default of `dump-txt` are rewritten for `--check` only.

Kept because other code uses them (confirm during removal; delete only if dead): `GenerateDotGraphForCFG`, `wrapCFGDotLine`, `escapeDotLabel`, `cfgDotMaxLineLen` (util.go), `TU.InsnStringCFG`/`insnString`, `ConstructCFG`, helpers shared with the printer or verifier.

Docs and prompts moved to the new commands: `prompts/human-verif.md` (the whole old-dump flag table, trees and examples), `prompts/span-linker.md`, `prompts/span-ir.md`, `prompts/spir-serializer.md`, `prompts/spec-test.md`, `prompts/analyze-test.md`, `docs/test-inventory.md` (row for `span/test/ir/dump`), `README.md` index wording if needed.

## What is lost by the removal (decide whether each matters)
1. The Markdown caller/callee table and node and edge counts of the call-graph dump (the DOT has the edges and sites).
2. The verify-report directory tree and its per-stage summary counts (function, variable, type, instruction counts) and the nondeterministic `INDEX.md`.
3. The `entityIdMap` / numeric id listing of `--dump-txt` (by design, the text has names).
4. `--dump-uses` as a ready-made per-function operand list.
5. The `--dump-*` flags on `span link` (the linker stays unchanged, CONV9; only its CLI flags go).

## Decision needed
Answer: `approve-removal` (as listed), or `approve-removal` with changes (name items to keep, e.g. "keep the counts summary as `span dis --summary`" or "keep the call-graph Markdown table"), or `keep-old-dumps` (M9 then only adds the e2e, the coverage gate and doc updates; the old dump code stays and its coverage counts against the 80% old-files gate).

Note: removing the old dump code also removes a large uncovered area, which helps the old-files coverage gate (74.8% now, target 80%).
