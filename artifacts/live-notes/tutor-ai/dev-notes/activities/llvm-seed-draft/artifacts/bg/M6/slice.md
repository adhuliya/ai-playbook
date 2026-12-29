# Slice M6

## Current Design

Ship one personal high-level LLVM report under `learning/llvm/docs/`, formats `report` and `html` only. Pin is `7a3b1d5c172a53b8d4167407290f1634b520c060`. Keep the tool-first plus map spine; grow surgically ~+2 pages for RU1 topics (DC05). Research uses the pinned tree plus official LLVM docs (DC04); ELF tool option lists may use trusted man-page references. Citations stay sparse path+symbol anchors. Evidence: draft sections for RU1 topics present; PDF and HTML preview still succeed (re-run e2e on M5).


- [ ] M6: Apply RU2 (review milestone)
  Extend `learning/llvm/docs/report.md` for RU2.1–RU2.2: linker passthrough via `-Wl,`/`-Xlinker` beside the `-mllvm`/`-Xclang` note (do not mention `-Xlld`); per-stage major operations on each IR form, out of scope, and important transforming passes. Keep skeleton. Re-run report PDF + HTML e2e. Touches `learning/llvm/docs/report.md` and `learning/llvm/docs/` build outputs.
  - reads: RD8, DD5, REF2
  - [ ] Linker `-Wl,` / `-Xlinker` note (RU2.1)
  - [ ] Per-stage major ops / out of scope / key passes (RU2.2)
  - tests:
    - unit draft: linker-passthrough-wl: `-Wl,` or `-Xlinker` mentioned near driver knobs; no `-Xlld` string in report
    - unit draft: per-stage-major-ops: per-stage ops sketch present
    - unit draft: spine-sections-present: original spine headings still present
    - e2e docs: report-pdf-and-html: PDF + HTML preview succeed after edits
  - evidence:
    - `rg` checks on `learning/llvm/docs/report.md`
    - `cd learning/llvm/docs && ./scripts/build.sh report`
    - preview path per BUILD.md


## RD8: Linker passthrough and per-stage operations (RU2)
- kind: end-user-interface
- revised-by: RU2.1, RU2.2
- Near the driver knob note, document forwarding linker args with `-Wl,` / `-Xlinker` (and that `-fuse-ld=lld` sends them to lld). Do not invent or discuss a `-Xlld` spelling. For each pipeline stage, sketch major operations on that stage's IR form, what stays out of scope, and a few necessary or important transforming passes for correctness / good results (DC05, DC06).

## Cases
- RD8: unit: linker-passthrough-wl (planned for M6)
- RD8: unit: per-stage-major-ops (planned for M6)
- RD8: e2e: report-pdf-and-html (planned for M6)

### DD5: Linker passthrough and per-stage ops (RU2)
- cites: DC05, DC06
- Add a short linker-forwarding sentence beside `-mllvm`/`-Xclang` using only `-Wl,` / `-Xlinker`. Add a compact per-stage “major ops / out of scope / must-transform passes” sketch on each IR form. Keep skeleton; small page growth only. Re-run e2e.


## DC05: Keep skeleton; grow surgically ~+2 pages
- level: design-choice
- revised-by: RU1.1–RU1.8
- chosen: Keep the existing tool-first plus map spine. Add RU1 topics as short surgical sections (~two pages total growth). Do not rewrite the skeleton flow.
- why: User review RU1; first version helpful; minor additions only.
- alternatives:
  - Rewrite spine around MLIR/LTO/pass managers: rejected; user wants to keep the skeleton.
  - Defer all RU1 topics to a sibling activity: rejected; user asked to apply on this draft.


## DC06: Linker knobs via Wl and Xlinker only
- level: design-choice
- revised-by: RU2.1
- chosen: Document linker arg forwarding as `-Wl,` / `-Xlinker` (reaching lld when `-fuse-ld=lld`). Do not mention `-Xlld` in the report.
- why: User applied RU2 with that constraint; clang has no `-Xlld` twin of `-Xclang`.
- alternatives:
  - Mention `-Xlld` as a common mistake: rejected; user said do not mention it.

- REF2: llvm-project pin for this draft
  - source: `learning/llvm/llvm-project` @ `7a3b1d5c172a53b8d4167407290f1634b520c060`
  - kept: context-only
  - learned: Submodule tip at create time; Revision stub names this commit.


## RU2: Linker passthrough and per-stage operations

status: closed
scope: milestones M5

state: Status Active; M1–M5 checked (RU1 applied; ~9-page draft). Small follow-ons: linker flag forwarding next to `-mllvm`/`-Xclang`, and a short per-stage ops sketch on each IR form. User: do not mention a non-existent `-Xlld` spelling. Applied as review milestone M6.

- RU2.1 (user): Near the `-mllvm` / `-Xclang` note, add a few words on forwarding args to the linker with `-Wl,` / `-Xlinker`; with `-fuse-ld=lld` those reach lld. Do not mention `-Xlld` — planned → M6
- RU2.2 (user): Add major operations performed at each stage on the given IR form, and what is out of scope — call out necessary or important passes that must transform the data for correctness and best results — planned → M6

