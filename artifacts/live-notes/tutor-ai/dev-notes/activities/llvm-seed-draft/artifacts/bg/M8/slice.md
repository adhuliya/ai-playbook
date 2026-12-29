# Slice M8

## Current Design

Ship one personal high-level LLVM report under `learning/llvm/docs/`, formats `report` and `html` only. Pin is `7a3b1d5c172a53b8d4167407290f1634b520c060`. Keep the tool-first plus map spine. RU3 adds a few spine diagrams, a short IR-ladder excerpt walk, BOLT's MC home, and the two profiling insertion sites. Body font stays 8pt. Inline code in a table cell stays inside its line. Research uses the pinned tree plus official LLVM docs (DC04). Citations stay sparse path+symbol anchors. Do not edit the pass-manager chapter prose. RU5 adds Clang driver target selection and a basic `--precompile` example. Evidence: PDF and HTML preview still succeed.


- [ ] M8: Apply RU5
  Add Clang driver target selection and a basic `--precompile` precompiled-header example to the seed report. Keep `-mattr` as the `llc` spelling. Do not change prose in the included pass-manager chapter. Touches the seed report. Re-run the report PDF and HTML build.
  - reads: RD3, DD1, DD7, REF2
  - [ ] Clang target selection (RU5.1)
  - [ ] Basic `--precompile` example (RU5.2)
  - tests:
    - unit draft: clang-target-selection: `--target`, `-march`, `-mcpu`, and `-mabi` appear as Clang driver options
    - unit draft: clang-precompile-basic: `--precompile` is shown producing and using a precompiled header
    - unit draft: pass-manager-prose-untouched: `learning/llvm/docs/ir-pass-manager.md` prose unchanged
    - unit draft: spine-sections-present: original spine headings still present
    - e2e docs: report-pdf-and-html: PDF and HTML preview succeed after edits
  - evidence:
    - `rg` checks on `learning/llvm/docs/report.md`
    - `git diff -- learning/llvm/docs/ir-pass-manager.md` empty
    - `cd learning/llvm/docs && ./scripts/build.sh report`


## RD3: Tools tour, core mental model, and phase map
- kind: end-user-interface
- revised-by: RU1.3, RU1.4, RU1.6
- revised-by: RU5.1, RU5.2
- Open with a day-to-day tools tour (`clang`, `opt`, `llc`, `lld`, and close companions including `llvm-mc` where relevant). Then state one IR-centric core mental model and an end-to-end phase map. Clarify that phase entry/exit stay the same when the clang driver runs end-to-end (driver orchestrates the same stages). For each stage shown via separate tools, also show clang driver options that invoke the same work. Separate necessary core from optional parts. Name entry and exit of each phase in source where the draft covers that phase (DC01). On the Clang driver, spell target selection: `--target` for the triple, `-march` for the ISA and RISC-V subtarget, `-mcpu` for a named CPU, `-mabi` on a RISC-V line, and `--print-supported-cpus` to list CPUs. Keep `-mattr` as the `llc` spelling. Show a basic `--precompile` use that writes a precompiled header.


## Cases
- RD3: unit: clang-target-selection (planned for M8)
- RD3: unit: clang-precompile-basic (planned for M8)
- RD3: e2e: report-pdf-and-html (re-check planned for M8)

### DD1: Document spine and voice
- cites: DC01, DC05
- Keep day-to-day tools, IR-centric mental model and phase map, IR overview, lowering + RISCV, CLI try-it, Revision. Personal working notes. Grow surgically for RU1; do not rewrite the spine. Defer deep TableGen, ADT, and Clang-internals encyclopedias.


### DD7: Clang target selection and precompile (RU5)
- cites: DC08, DC01
- Spell Clang driver target selection and a basic `--precompile` precompiled-header example in the seed report. RISC-V subtarget selection is `-march`. `-mattr` stays on `llc`. Leave the pass-manager chapter prose unchanged. Re-run report PDF and HTML e2e.


## DC01: Tool-first plus map spine
- level: design-choice
- chosen: First draft opens with a day-to-day tools tour (`clang`, `opt`, `llc`, `lld`, and close companions), then folds in the IR-centric core mental model and end-to-end phase map. Continue with IR overview, lowering + RISCV at high level, try-from-CLI pointers, and a Revision stub. Defer deep TableGen, ADT, and Clang-internals chapters.
- why: User asked for option b with option a. Tools give an immediate working entry; the map keeps the charter's high-level↔source navigation.
- alternatives:
  - Map-only spine (option a alone): rejected; user wants tools first as well.
  - Tool-only without phase/IR map: rejected; charter needs a core mental model and phase crossings.
  - RISCV-weighted spine (option c): rejected; not chosen.


## DC05: Keep skeleton; grow surgically ~+2 pages
- level: design-choice
- revised-by: RU1.1–RU1.8
- chosen: Keep the existing tool-first plus map spine. Add RU1 topics as short surgical sections (~two pages total growth). Do not rewrite the skeleton flow.
- why: User review RU1; first version helpful; minor additions only.
- alternatives:
  - Rewrite spine around MLIR/LTO/pass managers: rejected; user wants to keep the skeleton.
  - Defer all RU1 topics to a sibling activity: rejected; user asked to apply on this draft.


## DC08: Clang driver target selection and precompile
- level: design-choice
- revised-by: RU5.1, RU5.2
- chosen: Document Clang driver target selection as `--target`, `-march`, `-mcpu`, `-mabi`, and `--print-supported-cpus`. On RISC-V, `-march` selects the subtarget. Keep `-mattr` as the `llc` spelling. Add a short `--precompile` example that produces a precompiled header and one line that uses it. Do not write a modules guide.
- why: User review RU5. The report had the `llc` knobs and only one Clang fragment.
- alternatives:
  - Leave target selection on `llc` only: rejected; the user asked for the Clang driver.
  - Full precompiled-header and modules chapter: rejected; basic usage only.

- REF2: llvm-project pin for this draft
  - source: `learning/llvm/llvm-project` @ `7a3b1d5c172a53b8d4167407290f1634b520c060`
  - kept: context-only
  - learned: Submodule tip at create time; Revision stub names this commit.


## RU5: Clang target selection and precompile

status: closed
scope: milestones M1–M7

state: Status stays Active. M1–M7 stay checked. Applied as review milestone M8. The seed report gains Clang driver target selection and a basic `--precompile` example. The pass-manager chapter prose stays unchanged.

- RU5.1 (user): Specify target selection through the Clang driver, plus related useful options. `--target` sets the triple. `-march` selects the ISA and, on RISC-V, the subtarget (`rv64gc` and extension suffixes). `-mcpu` selects a named CPU from `--print-supported-cpus`. `-mabi` is part of a usable RISC-V line (`lp64d` with `rv64gc`). `-mattr` stays the `llc` spelling. — planned → M8
- RU5.2 (user): Show a basic use of `--precompile` for precompiled headers. The pin spells it `--precompile` (`Options.td`, "Only precompile the input"). — planned → M8

