# Explore: IR create / mutate / delete utilities

Paths under `learning/llvm/llvm-project/`. Pass-author lookup only.

| Concern | Path / symbol | When to use |
|---|---|---|
| Create & insert insts | `llvm/include/llvm/IR/IRBuilder.h` — `IRBuilder` / `IRBuilderBase`, `SetInsertPoint`, `Create*` | Default way to emit new IR at an insert point with name/DebugLoc. |
| Create bare BB | `llvm/include/llvm/IR/BasicBlock.h` — `BasicBlock::Create` | Allocate empty block; wire preds/succs yourself or via utils. |
| Split BB in place | `BasicBlock.h` — `splitBasicBlock` / `splitBasicBlockBefore` | Simple mid-block split; no DT/MSSA update. |
| Inst insert / move / erase | `llvm/include/llvm/IR/Instruction.h` — `insertBefore`/`insertAfter`/`insertInto`, `moveBefore`/`moveAfter`, `removeFromParent`, `eraseFromParent`, `clone` | Low-level place/move/delete one instruction; prefer IRBuilder for create. |
| Opcode factories | `llvm/include/llvm/IR/Instructions.h` — `*Inst::Create` | Build specific opcode without IRBuilder (rare; still must insert). |
| RAUW / value delete | `llvm/include/llvm/IR/Value.h` — `replaceAllUsesWith`, `takeName`, `deleteValue` | Redirect uses then drop; never `delete` a `Value*` directly. |
| Survive RAUW/delete | `llvm/include/llvm/IR/ValueHandle.h` — `WeakVH`, `WeakTrackingVH`, `AssertingVH`, `CallbackVH` | Hold pointers across erase/RAUW safely. |
| Replace + erase one inst | `llvm/include/llvm/Transforms/Utils/BasicBlockUtils.h` — `ReplaceInstWithValue`, `ReplaceInstWithInst` | Swap one inst for value/inst and erase original (updates iterator). |
| CFG edit (blocks) | `BasicBlockUtils.h` — `SplitBlock`, `SplitEdge`, `SplitBlockPredecessors`, `MergeBlockIntoPredecessor`, `DeleteDeadBlock(s)`, `EliminateUnreachableBlocks`, `DeleteDeadPHIs` | Structural BB edits; pass `DomTreeUpdater`/`MemorySSAUpdater` when analyses must stay valid. |
| Local DCE / simplify | `llvm/include/llvm/Transforms/Utils/Local.h` — `RecursivelyDeleteTriviallyDeadInstructions`, `isInstructionTriviallyDead`, `SimplifyInstructionsInBlock`, `ConstantFoldTerminator`, `removeUnreachableBlocks`, `changeToUnreachable`, `replaceDominatedUsesWith` | Dead-inst cleanup, local CFG fold, dominated RAUW after edits. |
| Re-form SSA after multi-def | `llvm/include/llvm/Transforms/Utils/SSAUpdater.h` — `SSAUpdater` (`Initialize`, `AddAvailableValue`, `GetValueAtEndOfBlock`/`GetValueInMiddleOfBlock`, `RewriteUse`) | Unstructured rewrite: many available defs → PHIs for uses. |
| Batch SSA rewrite | `llvm/include/llvm/Transforms/Utils/SSAUpdaterBulk.h` — `SSAUpdaterBulk` | Same problem for many variables; finish with `RewriteAndOptimizeAllUses`. |
| Clone IR | `llvm/include/llvm/Transforms/Utils/Cloning.h` — `CloneBasicBlock`, `CloneFunction` / `CloneFunctionInto`, `CloneModule`, `InlineFunction` | Duplicate BB/function/module or inline a call; fill `ValueToValueMapTy`. |
| Validate after mutate | `llvm/include/llvm/IR/Verifier.h` — `verifyFunction`, `verifyModule` | Assert well-formed IR post-transform (debug / tests). |

## Notes

- Prefer `IRBuilder` create → `ReplaceInst*` / `Value::replaceAllUsesWith` → `Local` recursive DCE; use `BasicBlockUtils`/`SSAUpdater` when CFG or multi-block defs change.
- Pass `DomTreeUpdater` / `MemorySSAUpdater` into utils that accept them when the pass preserves those analyses.
