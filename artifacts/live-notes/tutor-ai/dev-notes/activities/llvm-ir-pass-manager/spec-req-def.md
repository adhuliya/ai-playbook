# Requirement Definition

## Problem: Seed map names pass structure; day-to-day IR pass work needs a deeper chapter

`seed-draft` shipped a high-level LLVM working map in `learning/llvm/docs/report.md`, including a seed-level Pass structure note. That map stays the spine. When you change or add IR passes across clang, opt, and llc (and LTO), you need a working chapter that stays in its own file, cites the pin, and includes into the report—without rewriting the skeleton. This activity writes that chapter under the charter in `.dev-notes/definition.md`.

## RD1: Separate includable chapter file
- kind: software-interface
- Deliver the chapter as body-only `learning/llvm/docs/ir-pass-manager.md`. Include it into the report PDF via pandoc multi-file input in `learning/llvm/docs/scripts/build.sh` (`report.md` then `ir-pass-manager.md`) (DC03). Add a thin stub/link under the seed `## Pass structure` section in `learning/llvm/docs/report.md` only; do not rewrite the rest of the seed-draft skeleton. Preview may still be single-file unless extended later.

## RD2: How the IR pass manager runs in clang, opt, and partly llc
- kind: end-user-interface
- Explain how the (new) IR pass manager is wired for `clang`, `opt`, and `llc` through pre-ISel passes llc invokes (DC04). Machine/codegen and legacy PM beyond pre-ISel stay at pointer depth to the seed and official docs. Tie claims to the pinned `llvm-project` and official docs.

## RD3: Alter the pass manager in source and on the CLI
- kind: end-user-interface
- Show how to change pipelines in source (PassBuilder / registration hooks) and via command-line levers (`-passes=`, `-mllvm`, related flags). Enough to try and to find the right source entry.

## RD4: Debug the pass manager and passes
- kind: end-user-interface
- Document practical debug levers: print/list pipelines, debug-pass-manager, print-before/after, crash bisect patterns, and clang/`-mllvm` equivalents where they differ.

## RD5: Use analysis passes by convention
- kind: end-user-interface
- Explain conventions for requesting and using analyses (alias analysis, range/value tracking, dominator tree, and close peers): getAnalysis / AnalysisManager patterns, preservation, and common pitfalls at working-note depth.

## RD6: Navigate and modify IR for passes
- kind: end-user-interface
- Give enough Module → Function → BasicBlock → Instruction / SSA navigation to read and write IR passes. Cover how to modify IR safely and where to look for utilities (`IRBuilder`, instruction/block helpers, common transform utilities). Prefer pointers into the seed IR overview over duplicating it; deepen only where pass work needs more.

## RD7: Function pass vs module pass preference
- kind: end-user-interface
- Give clear guidance on when a function pass vs a module pass (and related IR pass kinds if needed) is preferred, with feasibility notes for the tools in scope.

## RD8: Pass entry/exit, registration, and tool placement
- kind: end-user-interface
- Explain pass entry and exit (run contract, analyses, preservation), how to register a pass, and how to add it only to clang, only to opt, only to llc, or to combinations that make sense—and what is not feasible.

## RD9: LTO thin/full placement and assurance
- kind: end-user-interface
- Explain how to decide whether a pass should run under ThinLTO and/or Full LTO, which pipelines to hook, and how to verify it actually runs there.

## RD10: LLVM IR intrinsics for pass authors
- kind: end-user-interface
- Explain how to use existing LLVM IR intrinsics from a pass and how to add a new intrinsic when needed (declaration sites, TableGen/IR hooks at working-note depth, and where to start in-tree).

## RD11: In-tree example passes to study and experiment
- kind: end-user-interface
- Point to concrete in-tree example / teaching / small real passes (paths + symbols) the reader can open, study, and experiment with under `opt` / clang. Prefer a short curated set over an encyclopedia. No out-of-tree sample pass tree in this activity (DC02).
