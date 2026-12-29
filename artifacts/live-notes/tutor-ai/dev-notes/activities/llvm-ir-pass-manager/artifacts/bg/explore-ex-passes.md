# explore-ex-passes

Curated small in-tree LLVM IR passes (NewPM-first). Paths under `learning/llvm/llvm-project/llvm/`. Drop Ciao (MIR / llc). Plugins need examples build; lit `%loadnewpmbye` / `%loadexampleirtransforms` → `-load-pass-plugin=<shlib_dir>/{Bye,ExampleIRTransforms}<ext>`.

- `lib/Transforms/Utils/HelloWorld.cpp` — `HelloWorldPass` — Minimal NewPM function pass (`OptionalPassInfoMixin`); prints each function name. — `opt -passes=helloworld -disable-output t.ll` (see `test/Transforms/HelloNew/helloworld.ll`)
- `lib/Transforms/Utils/CountVisits.cpp` — `CountVisitsPass` — Tiny visit/stats pass wired into default pipelines; shows STATISTIC + `PreservedAnalyses::all()`. — `opt -passes=count-visits -stats -disable-output t.ll`
- `examples/Bye/Bye.cpp` — `Bye` (+ `LegacyBye`) — Teaching pass plugin: NewPM parse callback (`goodbye`), EP hook, legacy `RegisterPass`, `-plugin-arg`. — `opt -load-pass-plugin=<build>/lib/Bye.so -passes=goodbye -plugin-arg=Bye,-wave-goodbye -disable-output t.ll`
- `examples/IRTransforms/SimplifyCFG.cpp` — `SimplifyCFGPass` (anon) — US LLVM Dev Meeting tutorial CFG rewrite (dead blocks, const br, merge); v1–v3 DomTree / PatternMatch ladder. — `opt -load-pass-plugin=<build>/lib/ExampleIRTransforms.so -passes=tut-simplifycfg -plugin-arg=SimplifyCFG,v1 -S t.ll`
- `lib/Transforms/IPO/StripDeadPrototypes.cpp` — `StripDeadPrototypesPass` — Short real ModulePass: erase unused decls / GV prototypes. — `opt -passes=strip-dead-prototypes -S t.ll`
- `lib/Transforms/Utils/LowerIFunc.cpp` — `LowerIFuncPass` — Ultra-short module transform wrapping `lowerGlobalIFuncUsersAsGlobalCtor`. — `opt -passes=lower-ifunc -S t.ll`
- `lib/Transforms/Scalar/LowerAtomicPass.cpp` — `LowerAtomicPass` — Small readable IR walk: strip atomics / fences / RMW. — `opt -passes=lower-atomic -S t.ll`
- `lib/Transforms/Scalar/DCE.cpp` — `DCEPass` — Classic real DCE; worklist + `isInstructionTriviallyDead`; good next step after Hello. — `opt -passes=dce -S t.ll`
- `lib/Transforms/IPO/Annotation2Metadata.cpp` — `Annotation2MetadataPass` — Compact module pass over `@llvm.global.annotations` → `!annotation`. — `opt -passes=annotation2metadata -S t.ll`
