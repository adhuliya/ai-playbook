# Job m2-debug
- result: done
- changed: `.dev-notes/activities/llvm-ir-pass-manager/artifacts/bg/M2/pack-debug.md`, `.dev-notes/activities/llvm-ir-pass-manager/artifacts/bg/M2/m2-debug.md`, `.dev-notes/activities/llvm-ir-pass-manager/artifacts/sub-agents-log.txt`
- tests: pin path/symbol check for print/debug flags (`PrintPasses.cpp`, `PassesOptions.td`, `NewPMDriver.cpp`, clang `Options.td` / `BackendUtil.cpp`, `OptBisect.md`): confirmed in tree
- case: debug-levers: pass
- notes: Pack is stitch input for chapter debug section (RD4); does not edit `learning/llvm/docs/`. llc NewPM vs legacy `-debug-pass` distinction called out; machine PM left as seed pointer.
