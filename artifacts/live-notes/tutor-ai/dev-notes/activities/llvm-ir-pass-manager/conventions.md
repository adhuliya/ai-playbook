# Conventions

## CONV1: Slice-sized explores and workers
- Prefer many small, single-question sub-agents over one wide pass-manager dump.
- Each explore/worker gets one subtree or one concern (e.g. registration EPs, one analysis family, intrinsics TableGen, one example-pass cluster).
- Cap assigned reports (~40–80 lines); disjoint write paths; parent synthesizes.
- Do not load a sub-agent with the full chapter outline plus all of clang/opt/llc/LTO at once.

## CONV2: Match seed citation and voice
- Personal working notes to the reader alone; same tone as `learning/llvm/docs/report.md`.
- Cite pin with path + symbol; no line numbers; short quotes only to lock a claim.
- Prefer pointers into the seed over duplicating IR/overview prose.
- Authority: pinned `llvm-project` + official LLVM docs under the tree; not random blogs.

## CONV3: Table width and long names
- A cell that is one long identifier (a hook or symbol name) is a list item, not a table cell.
- A column whose cells are one short word stays narrow. Do not give it a wide share.
- Do not widen one column by squeezing the column that holds the real content.
- A table that still overflows after wrap becomes a list.
- revised-by: RU3.1

## CONV4: PDF heading hierarchy
- Each markdown H1 is its own top-level PDF bookmark. A later H1 must not nest under the previous H1.
- A prose line, a bold lead-in, or a paragraph must not become a parent bookmark.
- An H2 nests only under its H1. An H3 nests only under its H2.
- revised-by: RU3.5

## CONV5: Refresh anchors when the pin moves
- When `llvm-project` moves to a newer upstream commit, re-check every path and symbol anchor in section 9 against that tree before calling the section current.
- Update a builder, flag, or registry name that moved. Do not keep a stale symbol.
- No line numbers. Citation shape stays CONV2.
- A content rewrite of a later subsection waits for its own review. A named spot-check still runs.
- revised-by: RU3.7

## CONV6: Report body size
- The shared report body is 8pt.
- That size is `fontsize` in `learning/llvm/docs/report.md` and `report-text-size` in `learning/llvm/docs/theme/tokens.typ`.

## Setup, build, test and install notes
- setup: pinned `llvm-project` submodule (same pin as seed-draft); `learning/llvm/docs/` via existing `dev-doc` scaffold
- build: from `learning/llvm/docs/`: `./scripts/build.sh report` (after DC03: pandoc `report.md` + `ir-pass-manager.md`)
- test: report PDF build; optional HTML preview; path/symbol citations against pin
- install: none
