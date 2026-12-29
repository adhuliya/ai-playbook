# LLVM IR pass manager working chapter

| Key | Value |
|---|---|
| status | Active |
| kind | full |
| stage | design |
| conventions | ok |
| review-comments | on |
| continue | auto |
| slug | llvm-ir-pass-manager |
| branch | none |
| base-branch | main |
| ticket | none |
| notes | |

# Goal

Ship a separate working-notes chapter on the LLVM IR pass manager and pass authoring (`learning/llvm/docs/ir-pass-manager.md`), included into the seed report PDF without rewriting the core skeleton. See `spec-req-def.md` (RD1–RD11).

# Scope

Build on `seed-draft`. Leave that activity's core skeleton as the high-level map. Working-notes chapter covers: how the IR PM runs and is altered (source + CLI); debug; analysis-use conventions; navigate and modify IR (utilities); function vs module preference; pass entry/exit and registration across clang/opt/llc (llc through pre-ISel); LTO thin/full placement; IR intrinsics; curated in-tree example passes to study and experiment. Deliver as `learning/llvm/docs/ir-pass-manager.md`, included via pandoc multi-file build, with a thin stub under seed Pass structure (DC03).

# Background and Special Notes

- Sibling / predecessor: `seed-draft` (Paused; draft in `learning/llvm/docs/report.md`).
- Charter: `.dev-notes/definition.md` — personal working notes; `learning/llvm/docs/` report + html; pin-based citations.
- Slice explores: `artifacts/bg/explore-*.md` (CONV1). Do not rewrite the seed skeleton.

# Current Design

See `spec-design.md`.

# Current Plan

1. M1–M4: include plumbing + chapter body + e2e (done).
2. M5: Apply RU1 layout (pagebreak + table wrap) — done.
3. M6: Apply RU2 outline harden + Navigate skeletal pointer — done.
4. M7: Apply RU3 — §9.1 and §9.2 readability, hook list, font, file list, pin spot-check — done.
Authority: pin + official LLVM docs; slice workers (CONV1). Table and outline rules: CONV3, CONV4. Pin refresh: CONV5.

# Milestones

- [x] M1: Include plumbing and seed stub
  Create body-only `learning/llvm/docs/ir-pass-manager.md` (H1 + short placeholder). Update `learning/llvm/docs/scripts/build.sh` so pandoc takes `report.md` then `ir-pass-manager.md`. Add a thin stub under `## Pass structure` in `learning/llvm/docs/report.md`. Smoke-build the PDF so the sibling is in the pipeline. Touches `learning/llvm/docs/ir-pass-manager.md`, `learning/llvm/docs/scripts/build.sh`, `learning/llvm/docs/report.md`.
  - reads: RD1, DD2
  - tests:
    - unit include: sibling-file-present: `learning/llvm/docs/ir-pass-manager.md` exists, body-only
    - unit include: build-multifile: `build.sh` lists both markdown inputs
    - unit include: seed-stub-present: Pass structure has thin pointer to chapter
    - integration include: pdf-embeds-sibling: `./scripts/build.sh report` succeeds after multi-file change
  - evidence:
    - `cd learning/llvm/docs && ./scripts/build.sh report`

- [x] M2: IR PM run, alter, and debug (through llc pre-ISel)
  Write chapter sections for how the IR PM is wired in clang/opt and llc through pre-ISel, how to alter pipelines in source and on the CLI, and how to debug. Point beyond pre-ISel to the seed. Use `artifacts/bg/explore-pm-entry.md`. Touches `learning/llvm/docs/ir-pass-manager.md` (and `learning/llvm/docs/refs.bib` only if a new citation needs it).
  - reads: RD2, RD3, RD4, DD1, DD3, DD4, REF2
  - tests:
    - unit chapter: clang-opt-llc-preisel: wiring section present with path+symbol anchors
    - unit chapter: source-and-cli-alter: source + CLI alter section present
    - unit chapter: debug-levers: debug levers section present
  - evidence:
    - section presence check in `learning/llvm/docs/ir-pass-manager.md`
  - Superseded by: M7 — §9.1 wiring prose and §9.2 alter prose

- [x] M3: IR authoring — navigate, analyses, kinds, registration
  Write sections for IR navigate/modify + utility homes, analysis-use conventions (AA, DT, LVI/ranges), function vs module preference, and pass entry/exit plus registration/tool placement. Prefer pointers into the seed IR overview. Use `explore-ir-utils.md` and `explore-aa-dt.md`. Touches `learning/llvm/docs/ir-pass-manager.md`.
  - reads: RD5, RD6, RD7, RD8, DD1, DD4, REF3
  - tests:
    - unit chapter: analysis-conventions: AA/DT/range conventions present
    - unit chapter: navigate-modify-utils: navigate + utility lookup present
    - unit chapter: function-vs-module: preference guidance present
    - unit chapter: entry-exit-register-placement: entry/exit + register + tool placement present
  - evidence:
    - section presence check in `learning/llvm/docs/ir-pass-manager.md`

- [x] M4: LTO, intrinsics, examples, and e2e PDF
  Write LTO thin/full placement and assurance, intrinsics use/add, and curated in-tree example passes (from `explore-lto-pipes`, `explore-intrinsics`, `explore-ex-passes`). Polish sparse citations. Confirm Goal via report PDF with sibling included. Touches `learning/llvm/docs/ir-pass-manager.md`, `learning/llvm/docs/report.pdf` (build output), optionally `learning/llvm/docs/refs.bib`.
  - reads: RD9, RD10, RD11, DD1, DD2, DD4
  - tests:
    - unit chapter: lto-thin-full-placement: LTO section present
    - unit chapter: intrinsics-use-add: intrinsics section present
    - unit chapter: example-passes-curated: curated examples with run hints present
    - e2e docs: report-pdf-with-sibling: PDF build succeeds; chapter content in product path
  - evidence:
    - `cd learning/llvm/docs && ./scripts/build.sh report`

- [x] M5: Apply RU1
  Put the IR pass-manager chapter on its own PDF page (RU1.1). Fix table cell overflow in the Typst PDF so dense path/code cells wrap instead of clipping (RU1.2). Touches `learning/llvm/docs/ir-pass-manager.md`, `learning/llvm/docs/style-overrides.typ`, and rebuilds `learning/llvm/docs/report.pdf`.
  - reads: RD1, DD2
  - [x] Chapter starts on a new page (RU1.1)
  - [x] Table cells wrap / no overflow (RU1.2)
  - tests:
    - unit layout: chapter-pagebreak: typst pagebreak before chapter H1
    - unit layout: table-cells-wrap: table/raw wrap rules in style-overrides
    - e2e docs: report-pdf-with-sibling: `./scripts/build.sh report` succeeds
  - evidence:
    - `cd learning/llvm/docs && ./scripts/build.sh report`
  - Superseded by: M7 — EP-hook table in §9.2.2

- [x] M6: Apply RU2
  Verify and correct PDF outline nesting for seed Lowering / RISCV so §5 is not under §4 and §5.1+ are not under the prose “Shared after isel…” (RU2.1). Trim Navigate to a single seed IR-overview pointer without Pass-structure dual-cite or restated hierarchy/SSA (RU2.2–RU2.3). Touches `learning/llvm/docs/report.md`, `learning/llvm/docs/ir-pass-manager.md`, and rebuilds `learning/llvm/docs/report.pdf`.
  - reads: RD1, RD6, DD2, DD4
  - [x] PDF outline hierarchy correct (RU2.1)
  - [x] Navigate skeletal pointer only (RU2.2, RU2.3)
  - tests:
    - unit outline: pdf-outline-lowering: PDF bookmarks — §5 sibling of §4; §5.1–5.4 under §5; §6–8 siblings; no “Shared after isel” bookmark
    - unit chapter: navigate-seed-pointer: Navigate cites only `# LLVM IR overview`; no Pass-structure dual-cite; no restated Module→…/SSA bullet list
    - e2e docs: report-pdf-with-sibling: `./scripts/build.sh report` succeeds
  - evidence:
    - `cd learning/llvm/docs && ./scripts/build.sh report`
    - PDF outline walk (bookmark First/Next chain)

- [x] M7: Apply RU3
  Deepen PDF §9.1 and §9.2 for a first-time reader. Keep the top-down boxed view, with clear entry and exit points. Explain how the New and Legacy pass managers are wired under optimization levels, and how clang and opt relate, including whether both use `buildPerModuleDefaultPipeline(Level)` and whether that makes the pass sequence the same. Cover RISC-V passes: registry, where they sit, and how they are registered, without turning this into a machine-pass chapter. Add diagrams and real code snippets that the report PDF can render. Turn the §9.2.2 extension-point hook table into a list. Add one file-list subsection for the files §9.1 and §9.2 use, without renumbering §9.1.1–§9.1.4. Drop the shared report body font from 10pt to 8pt. Spot-check PassBuilder, BackendUtil, TargetPassConfig, and the curated example-pass anchors against the pin. Honor CONV3, CONV4, and CONV5. Touches `learning/llvm/docs/ir-pass-manager.md`, the shared report style under `learning/llvm/docs/`, and rebuilds `learning/llvm/docs/report.pdf`.
  - reads: RD1, RD2, RD3, RD8, RD11, DD1, DD3, DD4
  - tests:
    - unit chapter: wiring-opt-levels: §9.1 states New vs Legacy under optimization levels, and states whether clang and opt both use `buildPerModuleDefaultPipeline(Level)` and whether the pass sequence is the same
    - unit chapter: riscv-registry-placement: §9.1 or §9.2 names the RISC-V pass registry, where those passes sit, and how they are registered, with path and symbol anchors
    - unit chapter: ep-hooks-as-list: §9.2.2 EP hooks are a list; `registerPipelineEarlySimplificationEPCallback` is not inside a table cell
    - unit layout: body-font-minus-two: shared report body size is 8pt
    - unit chapter: important-files-list: one subsection lists the important files for §9.1 and §9.2, and §9.1.1–§9.1.4 keep their numbers
    - unit chapter: diagrams-and-snippets: §9.1 and §9.2 each contain one diagram and one real code snippet that the PDF renders
    - unit chapter: pin-anchors-spot-check: PassBuilder, BackendUtil, TargetPassConfig, and the curated example-pass anchors still match the pin
    - unit outline: pdf-outline-lowering: PDF bookmarks still match CONV4
    - e2e docs: report-pdf-with-sibling: `./scripts/build.sh report` succeeds
  - evidence:
    - `cd learning/llvm/docs && ./scripts/build.sh report`
    - `artifacts/bg/M7/collate.md`

# Next Steps

1. `mark-completed`

