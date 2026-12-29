# Collate M3
- result: pass
- evidence: `rg -n 'AAManager|DominatorTreeAnalysis|LazyValueAnalysis|getResult' docs/ir-pass-manager.md`: exit 0; AA/DT/LVI + getResult in Analysis use section
- evidence: `rg -n 'IRBuilder|BasicBlockUtils|SSAUpdater|verifyFunction|Module →' docs/ir-pass-manager.md`: exit 0; navigate spine + mutate table present
- evidence: `rg -n 'function pass|module pass|FunctionPass|ModulePass|CGSCC' docs/ir-pass-manager.md`: exit 0; kind preference + CGSCC/adaptor guidance present
- evidence: `rg -n 'PreservedAnalyses|registerPipeline|PassBuilderCallback|PassPlugin|opt-only|clang' docs/ir-pass-manager.md`: exit 0; run/PA, plugin/EP register, tool placement matrix present
- evidence: `cd docs && ./scripts/build.sh report`: exit 0; PDF build ok
- joins: none — packs order navigate → analysis → kinds/reg; entry/exit cross-refs alter/wiring + analysis; EP table overlap with M2 alter section intentional (pointer)
- next: none
