## In-tree example passes (study / experiment)

Short curated set for open / study / `opt` experiment. NewPM-first. Paths under
`learning/llvm/llvm-project/llvm/`. No out-of-tree sample pass tree here — experiment against
the pin. Drop Ciao (MIR / llc). Authority: pin + `PassRegistry.def` names.

Plugin picks need an examples build. Lit `%loadnewpmbye` /
`%loadexampleirtransforms` expand to
`-load-pass-plugin=<shlib_dir>/{Bye,ExampleIRTransforms}<ext>`
(`llvm/test/lit.cfg.py`).

| Pass | Path / symbol | Why study | Run hint |
|------|---------------|-----------|----------|
| Hello | `lib/Transforms/Utils/HelloWorld.cpp` — `HelloWorldPass` (`OptionalPassInfoMixin`); header `include/llvm/Transforms/Utils/HelloWorld.h` | Minimal NewPM function pass: print name, `PreservedAnalyses::all()`. | `opt -passes=helloworld -disable-output t.ll` (lit: `test/Transforms/HelloNew/helloworld.ll`) |
| Count visits | `lib/Transforms/Utils/CountVisits.cpp` — `CountVisitsPass` | Tiny visit/stats pass; `STATISTIC` + preserve-all; shows up in default pipelines. | `opt -passes=count-visits -stats -disable-output t.ll` |
| Bye plugin | `examples/Bye/Bye.cpp` — `Bye` (+ `LegacyBye`) | Teaching plugin: parse callback (`goodbye`), `registerVectorizerStartEPCallback`, legacy `RegisterPass`, `-plugin-arg`. | `opt -load-pass-plugin=<build>/lib/Bye.so -passes=goodbye -plugin-arg=Bye,-wave-goodbye -disable-output t.ll` |
| Tut SimplifyCFG | `examples/IRTransforms/SimplifyCFG.cpp` — local `SimplifyCFGPass` (anon; **not** Scalar `SimplifyCFGPass`) | US LLVM Dev Meeting tutorial CFG rewrite (dead blocks, const br, merge); v1–v3 DomTree / PatternMatch ladder. | `opt -load-pass-plugin=<build>/lib/ExampleIRTransforms.so -passes=tut-simplifycfg -plugin-arg=SimplifyCFG,v1 -S t.ll` |
| Strip dead prototypes | `lib/Transforms/IPO/StripDeadPrototypes.cpp` — `StripDeadPrototypesPass` | Short real module pass: erase unused decls / GV prototypes. | `opt -passes=strip-dead-prototypes -S t.ll` |
| Lower ifunc | `lib/Transforms/Utils/LowerIFunc.cpp` — `LowerIFuncPass` | Ultra-short module transform wrapping `lowerGlobalIFuncUsersAsGlobalCtor`. | `opt -passes=lower-ifunc -S t.ll` |
| Lower atomic | `lib/Transforms/Scalar/LowerAtomicPass.cpp` — `LowerAtomicPass` | Small readable IR walk: strip atomics / fences / RMW. | `opt -passes=lower-atomic -S t.ll` |
| DCE | `lib/Transforms/Scalar/DCE.cpp` — `DCEPass` | Classic real DCE; worklist + `isInstructionTriviallyDead`; next step after Hello. | `opt -passes=dce -S t.ll` |
| Annotation→MD | `lib/Transforms/IPO/Annotation2Metadata.cpp` — `Annotation2MetadataPass` | Compact module pass: `@llvm.global.annotations` → `!annotation`. | `opt -passes=annotation2metadata -S t.ll` |

Registry aliases (built-ins): `PassRegistry.def` —
`FUNCTION_PASS("helloworld"…)`, `"count-visits"`, `"dce"`, `"lower-atomic"`;
`MODULE_PASS("strip-dead-prototypes"…)`, `"lower-ifunc"`, `"annotation2metadata"`.
Plugin names come from the parse callbacks above, not that `.def`.

Study order I use: Hello → CountVisits → DCE / LowerAtomic → StripDeadPrototypes /
LowerIFunc / Annotation2Metadata → Bye → tut-simplifycfg.
