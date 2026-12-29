## LLVM IR intrinsics (use and add)

Intrinsics are named `Function`s the IR knows (`llvm.trap`, `llvm.ctlz.*`, …). A pass usually **uses** an existing ID; **add** only when no in-tree intrinsic fits. Authority: pin + `llvm/docs/ExtendingLLVM.md` (“Adding a new intrinsic function”). Path+symbol only.

### Use an existing intrinsic from a pass

IDs live in namespace `Intrinsic` (`llvm/include/llvm/IR/Intrinsics.h`); enum bodies come from generated `IntrinsicEnums.inc` (do not hand-edit).

| Step | Symbol / path | Notes |
|---|---|---|
| Declare / reuse in module | `Intrinsic::getOrInsertDeclaration(Module*, Intrinsic::ID, ArrayRef<Type*> OverloadTys = {})` — `Intrinsics.h` / `llvm/lib/IR/Intrinsics.cpp` | Create-or-reuse `Function*`. |
| Lookup only | `Intrinsic::getDeclarationIfExists` | No insert. |
| Overloaded | Pass one `Type*` per `llvm_any*_ty` in the `.td` def | e.g. `ctlz` needs the integer type. |
| Emit call | `CallInst::Create(Decl, Args, …)` or `IRBuilder::CreateIntrinsic(ID, OverloadTypes, Args, …)` / helpers (`CreateFAbs`, …) — `llvm/include/llvm/IR/IRBuilder.h` | Prefer builder when insert point / DebugLoc matter. |
| Match in patterns | `m_Intrinsic<Intrinsic::fabs>(…)` — `llvm/include/llvm/IR/PatternMatch.h` | Fold / rewrite existing calls. |

Minimal non-overloaded example — **`Intrinsic::trap`** (`llvm.trap`):

- TableGen: `def int_trap` in `llvm/include/llvm/IR/Intrinsics.td` (`IntrNoReturn`, `ClangBuiltin<"__builtin_trap">`).
- Pass use (`LowerGlobalDtors` in `llvm/lib/Transforms/Utils/LowerGlobalDtors.cpp`):

```cpp
CallInst::Create(Intrinsic::getOrInsertDeclaration(&M, Intrinsic::trap),
                 "", FailBB);
```

Overloaded sibling (`IntegerDivision.cpp`):  
`Intrinsic::getOrInsertDeclaration(F->getParent(), Intrinsic::ctlz, DivTy);`

### Add a new intrinsic (in-tree path)

Follow ExtendingLLVM; working-note depth only.

1. **LangRef** — document semantics / restrictions (`llvm/docs/LangRef*` / ExtendingLLVM step 1).
2. **TableGen** — entry in `llvm/include/llvm/IR/Intrinsics.td` (target-independent) **or** a target file included at the end of `Intrinsics.td` (`IntrinsicsX86.td`, `IntrinsicsAArch64.td`, …). Set memory props (`IntrNoMem`, …), `ImmArg` if needed; `llvm_any*_ty` ⇒ overloaded name suffix.
3. **Optional fold** — `llvm/lib/Analysis/ConstantFolding.cpp` (`canConstantFoldCallTo` / `ConstantFoldCall`).
4. **Tests** — `llvm/test/*` (names / signatures / behavior).
5. **Codegen** — map the ID in `llvm/lib/CodeGen/SelectionDAG/SelectionDAGBuilder.cpp` (e.g. `Intrinsic::trap` → `ISD::TRAP`); target patterns in `llvm/lib/Target/*/*.td` when needed.

#### Regenerate (no checked-in `.inc` edit)

- CMake: `llvm/include/llvm/IR/CMakeLists.txt` runs tblgen on `Intrinsics.td` → build `IntrinsicEnums.inc` (`-gen-intrinsic-enums`) and `IntrinsicImpl.inc` (`-gen-intrinsic-impl`); public target `intrinsics_gen`.
- Rebuild pulls new `Intrinsic::foo` IDs. After the ID lands: update LangRef + lit that dumps intrinsic names / signatures.

#### Pointers only (out of scope detail)

- Constrained FP: `llvm/docs/AddingConstrainedIntrinsics.md`.
- Clang builtin map: `ClangBuiltin<"…">` on the `.td` def → `getIntrinsicForClangBuiltin`.

Habit: search LangRef / `Intrinsics.td` first; `getOrInsertDeclaration` + `IRBuilder::CreateIntrinsic` for emit; climb ExtendingLLVM only when you truly need a new ID.
