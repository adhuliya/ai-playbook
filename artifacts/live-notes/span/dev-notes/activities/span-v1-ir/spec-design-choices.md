# Design Decisions

## DC01: Mutation API, a small pass pipeline, and `span opt`
- level: design-choice
- chosen: This sibling delivers a verified mutation API, a pass pipeline with verify-after-each, three reference passes, and `span opt`. (User choice.)
- why: The API alone has no proof it is usable; passes and a command exercise it end to end, and the engine and approaches will want to rewrite IR later.
- alternatives:
  - Mutation API only, or API plus passes without `span opt`: less to build, but nothing proves the API on real programs.
  - No transformation: leaves `span/pkg/transform` empty.

## DC02: Lossless, canonical text; entities named, not numbered
- level: design-choice
- chosen: The text form carries every TU field. Entities are referenced by name; ids are reassigned on assembly. Equality is a new renumbering-aware `spir.Equivalent`, and `dis(as(dis(x)))` equals `dis(x)`. (User choice.)
- why: A lossless form can stand in for the binary in tests and debugging, and readable names make hand-written test IR practical.
- alternatives:
  - Text carries exact 32-bit ids so `EqualTU` applies unchanged: less readable, brittle when ids change.
  - Analysis-relevant subset only: simpler, but no real round trip.

## DC03: The proto changes only additively
- level: design-choice
- chosen: Additive, clarifying, and versioned changes; existing wire numbers stay; old files still load. A breaking change needs a recorded decision and a same-milestone update of `slang`, goldens, and Python. (User choice.)
- why: `slang` (C++), the Go loader, and the Python tool share one proto; additive changes keep all three working while the review still improves the contract.
- alternatives:
  - Free to break: cleaner end state, but a large coordinated change and risk to every sibling.
  - Proto frozen: no contract fixes.

## DC04: Keep the packed layout and harden it
- level: design-choice
- chosen: The packed `EntityId`, `Expr`, and `Insn` stay. Document them, make limit overruns explicit errors, pin the bounds with tests, and baseline load time and heap on the dev benchmarks. (User choice.)
- why: The packed design is the stated route to memory and speed for million-line programs; the defect to remove is silent wrap, not the layout.
- alternatives:
  - Redesign the layout: large migration across all layers before the engine is finished.
  - Document only: leaves silent wrap in place.

## DC05: Driver surface: `as`, `dis`, `verify`, `opt`, `viz`
- level: design-choice
- chosen: Five `span` subcommands. The verifier also runs after `as` and between passes. (User choice, plus the CFG and call-graph visuals the user asked for.)
- why: Each operation the user named has one command, all in the single driver (CONV6).
- alternatives:
  - Library only for verify and opt: no way to try them from a shell or a lit test.

## DC06: `span link` is left alone
- level: design-choice
- chosen: No linker change in this sibling. (User choice.)
- why: The user will fix it; this sibling keeps its scope on the IR itself.
- alternatives:
  - Fix it here: scope creep and a long debugging detour.

## DC07: Retire the old dumps once the new forms cover them
- level: design-choice
- chosen: Remove the Markdown and DOT dump flags and the code behind them after `span dis`, `span viz`, and `span verify` cover their content. Show the list to the user first. (User choice.)
- why: One form per purpose; the old Markdown cannot be parsed and duplicates content.
- alternatives:
  - Keep them: two dump families to maintain.
  - Fold only `--dump-txt`: leaves most of the old code.

## DC08: `span viz` with DOT as the stable output
- level: design-choice
- chosen: A `span viz` subcommand with `--cfg` and `--callgraph`; DOT is golden-tested; SVG is an optional Graphviz render. (User choice.)
- why: DOT is text, so it can be diffed and tested; Graphviz (`/usr/bin/dot`) is in the container.
- alternatives:
  - Flags on `span dis`: mixes two outputs in one command.
  - DOT and Mermaid: a second renderer to keep in sync.

## DC09: Coverage gate split by new and existing code
- level: design-choice
- chosen: At least 90% for new files and packages; at least 80% for the remaining existing `span/pkg/spir` code; `spir.pb.go` and `linker.go` are filtered out of the number. A `make go-cov` script measures it. (User choice.)
- why: Baseline is 56.2% for the whole package including the 788-line linker and generated code; the split is reachable and meaningful.
- alternatives:
  - 85% for the whole package including the linker: forces linker tests for code the user will rework.
  - New code only: lets old code stay weak.

## DC10: Package layout
- level: major-implementation-detail
- chosen: Verifier, text printer and assembler, the editor, and viz stay in `span/pkg/spir` because they need unexported fields; passes live in `span/pkg/transform` and use the exported editor API only. Text file extension is `.spirt`. This is the agent's default (not asked).
- why: Keeping private fields private matters more than package count; the pass package proves the editor's public surface is sufficient.
- alternatives:
  - Subpackages for text and verify: needs a large exported surface.

## DC11: Shape of the text form
- level: major-implementation-detail
- chosen: Line-oriented, one record per line, keyword first, a `spir-text <version>` header, sections in a fixed order, comments start with `;`. CFG diagrams are comment lines, ignored by `as`. Exact grammar is written in M4 in `docs/spir-text.md`. Agent default.
- why: Per-line keywords make one regular expression per line kind possible without a full parser, which is what the user asked for.
- alternatives:
  - S-expressions or a JSON form: not regex-friendly or not readable.

## DC12: Round-trip corpora and fuzzing
- level: implementation-detail
- chosen: Round trips run over every program in `test/programs` (through `slang`) and over the three dev benchmarks; a Go native fuzz target covers the assembler. Agent default.
- why: The corpus is the repo's single source of C programs (CONV3); the benchmarks catch scale issues; fuzzing covers malformed text.
- alternatives:
  - Hand-built TUs only: misses what real `slang` output looks like.

## DC13: Findings about `slang` output are recorded, not fixed here
- level: implementation-detail
- chosen: When the verifier flags something real `slang` emits, the rule is made a warning or fixed if the rule was wrong; a `slang` defect is recorded in the journal and `artifacts/ir-review.md` for the user. Agent default.
- why: `slang` is a different layer; changing its output could ripple through lit tests mid-activity.
- alternatives:
  - Fix `slang` here: scope creep.

## DC14: The text form carries line and column only, in the TU's own file
- level: implementation-detail
- chosen: Instruction and entity locations are `line:col` within the TU's source file. The loader keeps `loc_line`/`loc_col` of instructions, entities, and types and the serializer writes them back. Operand-level locations and a per-location file are not carried (P15 stays deferred). Agent default.
- why: The wire has no file field, and `slang -xtu` and the linker cannot name one yet; line and column already help read IR next to C.
- alternatives:
  - Add `loc_file` and `src_files` to the proto now (additive): needs `slang` changes to fill them (CONV9).
  - No locations: the dump would lose a useful debugging aid.

## DC15: Types are printed structurally and inline; records are defined once by name
- level: implementation-detail
- chosen: The text writes a type as an expression (`ptr(...)`, `arr(...)`, `fn(...)`, `struct:name`) wherever it is used, and a `record` line defines each record once, members in declaration order; anonymous records get deterministic synthetic names. Type entity ids are not shown. Agent default.
- why: Types are structural in memory, so structural text is canonical and needs no ids; recursion goes through named records only.
- alternatives:
  - A numbered type table (`t1`, `t2`, ...): ids appear and renumbering becomes part of the format.

## DC16: Locations are a trailing `@LINE:COL` token, not comments
- level: implementation-detail
- chosen: Every line kind with a location ends with an optional `  @LINE:COL` suffix (two or more spaces before it). The assembler reads it back; `span dis --no-loc` drops it. User suggestion, confirmed 2026-12-11.
- why: Keeps the instruction readable and the text lossless; one optional suffix in every regex.
- alternatives:
  - Location as a `;` comment: readable, but lost on a round trip.
  - Separate location lines: noisy.
