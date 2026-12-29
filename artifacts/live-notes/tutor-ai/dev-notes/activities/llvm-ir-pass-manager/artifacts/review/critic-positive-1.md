# Critic positive
## Keep
### Seed four-layer map stays the box; chapter deepens IR only
- weight: load-bearing
- where: `learning/llvm/docs/report.md` `## Pass structure (clang, opt, llc)`; `learning/llvm/docs/ir-pass-manager.md` H1 intro + `### Beyond pre-ISel`; `RD1`; `DD2`; `DD3`
- why: Seed keeps the four-layer table and dump tips; thin stub only points to the sibling. Chapter opens by naming that map and states it deepens the IR layer only; past pre-ISel is a pointer to seed + codegen docs. Churning the stub into a rewrite, or expanding machine PM here, collapses the boxed high-level view and the incremental-detail contract.

### Sibling multi-file include + e2e PDF
- weight: load-bearing
- where: `learning/llvm/docs/scripts/build.sh` `run_report`; `learning/llvm/docs/ir-pass-manager.md`; `RD1`; `DD2`; `M1`; `M4`; `M5`; `env.md`
- why: `pandoc report.md ir-pass-manager.md` keeps seed YAML/spine first and chapter second. Env + M4/M5 rebuilds exit 0 and write `learning/llvm/docs/report.pdf`. Drop the second input or the body file and the Goal PDF no longer carries the working chapter.

### Path+symbol PM wiring, alter, and debug (M2)
- weight: strong
- where: `learning/llvm/docs/ir-pass-manager.md` `## How the New IR pass manager is wired…`; `## Altering IR pass pipelines…`; `## Debug the IR pass manager`; `RD2`; `RD3`; `RD4`; `CONV2`; `M2`
- why: opt/clang/llc subsections anchor drivers and symbols (`PassBuilder`, `BackendUtil::RunOptimizationPipeline`, `TargetPassConfig::addISelPasses` / `CodeGenPassBuilder::addISelPasses`). Alter covers registry / EP / `-passes` / clang `-mllvm`; debug covers list/print/bisect. Strip anchors or blur tool boundaries and day-to-day navigation against the pin fails.

### Authoring maps: analyses, mutate homes, kinds, register/placement (M3)
- weight: strong
- where: `learning/llvm/docs/ir-pass-manager.md` `## Navigate and modify IR…`; `## Analysis use…`; `## When function vs module…`; `## Entry / exit, registration, and tool placement`; `RD5`–`RD8`; `M3`
- why: Working-note tables and homes (AA/DT/LVI; IRBuilder/utils; Prefer|When kinds; EP + tool-vs-not-feasible) give a complete-enough authoring picture without cookbook bloat. Remove them and RD5–RD8 lose the stitch that DD1/DD4 require.

### LTO placement+verify, intrinsics, curated examples (M4)
- weight: strong
- where: `learning/llvm/docs/ir-pass-manager.md` `## ThinLTO vs Full LTO…`; `## LLVM IR intrinsics…`; `## In-tree example passes…`; `RD9`–`RD11`; `DC02`; `M4`
- why: Phase/builder/EP tables plus verify flags/commands; use-vs-add intrinsic path; short in-tree table with `opt -passes=` / plugin hints. Evidence: section presence + e2e PDF. Lose these and study/experiment and LTO assurance drop out of the delivered chapter.

### Chapter pagebreak + dense table wrap (M5 / RU1)
- weight: nice
- where: `learning/llvm/docs/ir-pass-manager.md` typst `#pagebreak()` before H1; `learning/llvm/docs/style-overrides.typ` `wrap-inline-code` / `show table.cell`; `M5`
- why: Chapter starts on its own PDF page; path/code cells wrap instead of clipping. Revert and the sibling remains includable but the report PDF loses readable layout for the dense path tables the chapter relies on.
