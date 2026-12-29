## Navigate and modify IR (utilities)

### Navigate: Module → Function → BasicBlock → Instruction

Seed already maps the spine; do not re-learn it here. Point:

- `artifacts/report-pass-ir-excerpt.md` — **Module → Function → BasicBlock → Instruction**, SSA, types, instruction families (from `learning/llvm/docs/report.md`)

Day-to-day walk for a pass author:

1. **`Module`** — `llvm::Module` (`llvm/include/llvm/IR/Module.h`): functions, globals, named metadata, data layout / triple.
2. **`Function`** — `llvm::Function`: iterate `for (Function &F : *M)` or `M->getFunction(...)`; body is a CFG of blocks; entry has no preds / no PHI.
3. **`BasicBlock`** — `llvm::BasicBlock`: ordered instructions; ends in one terminator. CFG edges = terminator successors.
4. **`Instruction`** — `llvm::Instruction` <: `User` <: `Value`: one op; most define an SSA value. Use-def via `Value` users / `User` operands (`llvm/include/llvm/IR/User.h`).

SSA merge = `PHINode`. Memory is not SSA (`alloca` / `load` / `store`). Well-formedness ≠ parse success — check with the verifier below after edits.

### Mutate utilities (where to look)

Paths under `learning/llvm/llvm-project/`. Prefer create with `IRBuilder`, then replace/RAUW, then local cleanup; reach for CFG / SSA helpers when the shape changes.

| Concern | Path / symbol | When |
|---|---|---|
| Create & insert | `llvm/include/llvm/IR/IRBuilder.h` — `IRBuilder` / `IRBuilderBase`, `SetInsertPoint`, `Create*` | Default emit at an insert point (name / DebugLoc). |
| Bare BB | `llvm/include/llvm/IR/BasicBlock.h` — `BasicBlock::Create`; `splitBasicBlock` / `splitBasicBlockBefore` | Empty block, or simple mid-block split (no DT/MSSA update). |
| One-inst place / move / erase | `llvm/include/llvm/IR/Instruction.h` — `insertBefore`/`insertAfter`/`insertInto`, `moveBefore`/`moveAfter`, `removeFromParent`, `eraseFromParent`, `clone` | Low-level; prefer `IRBuilder` for create. |
| Opcode factories | `llvm/include/llvm/IR/Instructions.h` — `*Inst::Create` | Build a specific opcode without the builder (still must insert). |
| RAUW / drop | `llvm/include/llvm/IR/Value.h` — `replaceAllUsesWith`, `takeName`, `deleteValue` | Redirect uses then drop; never raw-`delete` a `Value*`. |
| Survive RAUW/erase | `llvm/include/llvm/IR/ValueHandle.h` — `WeakVH`, `WeakTrackingVH`, `AssertingVH`, `CallbackVH` | Hold pointers across erase / RAUW. |
| Replace + erase one inst | `llvm/include/llvm/Transforms/Utils/BasicBlockUtils.h` — `ReplaceInstWithValue`, `ReplaceInstWithInst` | Swap one inst for a value/inst and erase the original (iterator-safe). |
| CFG / block edits | same `BasicBlockUtils.h` — `SplitBlock`, `SplitEdge`, `SplitBlockPredecessors`, `MergeBlockIntoPredecessor`, `DeleteDeadBlock(s)`, `EliminateUnreachableBlocks`, `DeleteDeadPHIs` | Structural BB edits; pass `DomTreeUpdater` / `MemorySSAUpdater` when those analyses must stay valid. |
| Local DCE / simplify | `llvm/include/llvm/Transforms/Utils/Local.h` — `RecursivelyDeleteTriviallyDeadInstructions`, `isInstructionTriviallyDead`, `SimplifyInstructionsInBlock`, `ConstantFoldTerminator`, `removeUnreachableBlocks`, `changeToUnreachable`, `replaceDominatedUsesWith` | Dead-inst cleanup, local CFG fold, dominated RAUW after edits. |
| Re-form SSA (multi-def) | `llvm/include/llvm/Transforms/Utils/SSAUpdater.h` — `SSAUpdater` (`Initialize`, `AddAvailableValue`, `GetValueAtEndOfBlock` / `GetValueInMiddleOfBlock`, `RewriteUse`) | Unstructured rewrite: many available defs → PHIs for uses. Batch: `SSAUpdaterBulk` (`SSAUpdaterBulk.h`). |
| Clone / inline | `llvm/include/llvm/Transforms/Utils/Cloning.h` — `CloneBasicBlock`, `CloneFunction` / `CloneFunctionInto`, `CloneModule`, `InlineFunction` | Duplicate BB/function/module or inline a call; fill `ValueToValueMapTy`. |
| Validate after mutate | `llvm/include/llvm/IR/Verifier.h` — `verifyFunction`, `verifyModule` | Assert well-formed IR post-transform (debug / tests). |

Habit: `IRBuilder` create → `ReplaceInst*` / `Value::replaceAllUsesWith` → `Local` recursive DCE. Use `BasicBlockUtils` / `SSAUpdater` when CFG or multi-block defs change. Pass `DomTreeUpdater` / `MemorySSAUpdater` into utils that accept them when the pass preserves those analyses.
