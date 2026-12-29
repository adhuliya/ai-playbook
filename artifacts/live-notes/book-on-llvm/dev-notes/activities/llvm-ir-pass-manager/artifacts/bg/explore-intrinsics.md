# Explore: use / add LLVM IR intrinsics

## Use from a pass

- ID enum: `Intrinsic::trap`, `Intrinsic::ctpop`, … from generated `llvm/IR/IntrinsicEnums.inc` (via `llvm/IR/Intrinsics.h`).
- Declare / insert into module:
  - `Intrinsic::getOrInsertDeclaration(Module *M, Intrinsic::ID, ArrayRef<Type*> OverloadTys = {})` — create-or-reuse `Function*` (`llvm/include/llvm/IR/Intrinsics.h`, impl `llvm/lib/IR/Intrinsics.cpp`).
  - Overloaded: pass one type per `llvm_any*_ty` (e.g. `ctlz` needs `DivTy`).
  - Lookup-only: `getDeclarationIfExists` (no insert).
- Call: `CallInst::Create(Decl, Args, …)` or `IRBuilder::CreateIntrinsic(ID, OverloadTypes, Args, …)` / helpers (`CreateFAbs`, …) in `llvm/include/llvm/IR/IRBuilder.h`.
- Match existing: `m_Intrinsic<Intrinsic::fabs>(…)` in `PatternMatch.h`.

### Minimal example — `llvm.trap` (non-overloaded)

- TableGen: `def int_trap` in `llvm/include/llvm/IR/Intrinsics.td` (~2093).
- Pass use (`LowerGlobalDtors.cpp` ~218):
  - `CallInst::Create(Intrinsic::getOrInsertDeclaration(&M, Intrinsic::trap), "", FailBB);`
- Overloaded sibling pattern (`IntegerDivision.cpp` ~166–167):
  - `Intrinsic::getOrInsertDeclaration(F->getParent(), Intrinsic::ctlz, DivTy);`

## Add a new intrinsic (in-tree)

Per `llvm/docs/ExtendingLLVM.md` “Adding a new intrinsic function”:

1. Document in LangRef (`llvm/docs/LangRef*` / ExtendingLLVM step 1).
2. TableGen entry in `llvm/include/llvm/IR/Intrinsics.td` (target-independent) **or** `IntrinsicsX86.td` / `IntrinsicsAArch64.td` / … (included at end of `Intrinsics.td` ~2972+). Set memory props (`IntrNoMem`, …), `ImmArg` if needed; `llvm_any*_ty` ⇒ overloaded name suffix.
3. Optional fold: `llvm/lib/Analysis/ConstantFolding.cpp`.
4. Tests under `llvm/test/*`.
5. Codegen: map ID in `SelectionDAGBuilder.cpp` (e.g. `Intrinsic::trap` → `ISD::TRAP` ~7995); target patterns in `llvm/lib/Target/*/*.td` if needed.

### Regenerate expectations

- CMake: `llvm/include/llvm/IR/CMakeLists.txt` runs tblgen on `Intrinsics.td` → build artifacts `IntrinsicEnums.inc` (`-gen-intrinsic-enums`) and `IntrinsicImpl.inc` (`-gen-intrinsic-impl`); target `intrinsics_gen`.
- Rebuild pulls new `Intrinsic::foo` IDs; no checked-in `.inc` edit.
- After ID lands: update LangRef + lit tests that dump intrinsic names / signatures.

## Pointers only (out of scope detail)

- Constrained FP: `llvm/docs/AddingConstrainedIntrinsics.md`.
- Clang builtin map: `ClangBuiltin<"…">` on the `.td` def → `getIntrinsicForClangBuiltin`.
