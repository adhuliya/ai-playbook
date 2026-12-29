# Collate M2
- result: pass
- evidence: `rg -n 'PassBuilder|pre-ISel|pre-isel|RunOptimizationPipeline|runPassPipeline' learning/llvm/docs/ir-pass-manager.md`: matches (wiring anchors present)
- evidence: `rg -n 'passes=|PassRegistry|registerPipeline|mllvm|fpass-plugin' learning/llvm/docs/ir-pass-manager.md`: matches (source+CLI alter present)
- evidence: `rg -n 'debug-pass-manager|print-passes|print-pipeline|print-before|fdebug-pass-manager' learning/llvm/docs/ir-pass-manager.md`: matches (debug levers present)
- evidence: `cd learning/llvm/docs && ./scripts/build.sh report`: exit 0
- joins: none — m2-wiring/alter/debug packs stitched in order under one H1; PassBuilder/EP/PassRegistry and llc pre-ISel vs mid-end `-passes=` agree across sections; machine PM stays seed pointer
- next: none
