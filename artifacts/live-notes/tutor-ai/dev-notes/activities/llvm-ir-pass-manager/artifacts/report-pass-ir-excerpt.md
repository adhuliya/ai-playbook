# Excerpt: learning/llvm/docs/report.md — Pass structure + LLVM IR overview

source: learning/llvm/docs/report.md
kept: Pass structure section through Bitcode vs textual IR (seed spine for this activity)

## Pass structure (clang, opt, llc)

Four IR layers, four managers (seed-level):

| Layer | What runs | Manager in practice |
|-------|-----------|---------------------|
| Clang AST | `ASTConsumer` / `FrontendAction` plugins | Clang frontend actions, not `opt` (`clang/docs/RAVFrontendAction.md`) |
| LLVM IR | mid-end transforms / analyses | **New** pass manager via `PassBuilder` (`llvm/docs/NewPassManager.md`); `opt -passes=` |
| SelectionDAG / MIR | isel + machine passes | Codegen still largely **legacy** PM (`llvm/docs/WritingAnLLVMPass.md` warning); `llc` / clang `-S`/`-c` |
| MC | encode / emit object or asm | MC layer after machine IR; `llvm-mc` for isolated assemble/disassemble |

Day-to-day: new PM for IR opt (`opt`, clang `-O*`, LTO pipelines); legacy PM
still owns much of codegen. Dump tips:

- List IR passes: `opt -print-passes`
- Trace new-PM run: `opt -passes=… -debug-pass-manager`
- Print pipeline string: `opt -passes=… -print-pipeline-passes` (see
  `PassesOptions.td` / `NewPassManager.md`)
- Legacy codegen structure: `llc -debug-pass=Structure` (`WritingAnLLVMPass.md`)
- Through clang: `-mllvm -debug-pass-manager` / `-mllvm -debug-pass=Structure`
  as appropriate; `-###` to confirm argv

# LLVM IR overview

IR is the shared currency of the middle. Front end emits a `Module`; middle
(`opt` and friends) transforms that `Module`; backend (`llc` / CodeGen)
consumes LLVM IR and produces machine code / object. CodeGenerator.md:
target-independent codegen translates "the LLVM internal representation to the
machine code" (`llvm/docs/CodeGenerator.md`, Introduction).

Quote lock on three equivalent forms — LangRef Introduction: IR exists as
in-memory compiler IR, on-disk bitcode, and human-readable assembly; "The three
different forms of LLVM are all equivalent."

## Module → Function → BasicBlock → Instruction

1. **`Module`** — translation unit. Holds functions, globals, aliases/ifuncs,
   named metadata, data layout, target triple. LangRef "Module Structure"; C++
   `llvm::Module` (`llvm/include/llvm/IR/Module.h`).
2. **`Function`** — `define` / `declare`. Body is a CFG of basic blocks. First
   block is the entry; no predecessors; no PHI in entry. LangRef "Functions";
   C++ `llvm::Function`.
3. **`BasicBlock`** — ordered instructions ending in exactly one terminator
   (`ret`, `br`, `switch`, …). Forms the CFG edges. C++ `llvm::BasicBlock`.
4. **`Instruction`** — one op; most produce an SSA `Value`. C++
   `llvm::Instruction` <: `User` <: `Value`.

Globals (`@name`) vs locals (`%name`): LangRef Identifiers. Ownership /
uniquing context: `llvm::LLVMContext`. Builder sugar when emitting:
`llvm::IRBuilder`. Well-formedness ≠ parse success — LangRef Well-Formedness;
verifier catches dominance / shape bugs (`llvm/include/llvm/IR/Verifier.h`).

## SSA

LangRef Abstract: LLVM is an SSA-based representation. Each non-void
instruction defines a value at most once; uses refer to that definition.
Control-flow merges use `phi` (`PHINode`). Memory is not SSA: `alloca` /
`load` / `store` (and mem2reg later) are how FE usually starts before promoting
to registers. Use-def graph: `Value` tracks users; `User` holds operand `Use`s
(`llvm/include/llvm/IR/User.h`).

## Types (seed-level)

Typed IR is the optimization lever (LangRef Type System). For this map I only
need:

- **First-class** types: integers `iN`, floats, `ptr`, vectors, …
- **Aggregates:** arrays, structs (incl. opaque / named)
- **Function types:** signatures
- **`void`**, **`label`**, **`metadata`**, **`token`** — special; not normal
  SSA payloads

`DataLayout` + target triple on the `Module` encode ABI/layout assumptions the
middle and backend rely on.

## Instruction families

| Family | Role | Examples |
|--------|------|----------|
| Terminators | End every BB; build CFG | `ret`, `br`, `switch`, `unreachable` |
| Binary / bitwise | ALU on SSA values | `add`, `mul`, `and`, `shl` |
| Memory / addressing | Non-SSA memory + GEP | `alloca`, `load`, `store`, `getelementptr` |
| Conversion | Type changes | `bitcast`, `trunc`, `zext`, `ptrtoint` |
| Other | Control values, calls, PHI | `phi`, `call`, `select`, `icmp`/`fcmp` |

C++ mirrors live under `llvm/IR/Instructions.h` (`AllocaInst`, `LoadInst`,
`StoreInst`, `GetElementPtrInst`, `CallInst`, `PHINode`, `ReturnInst`, …).

## Bitcode vs textual IR

Same IR, two on-disk shapes (plus in-memory):

- **Textual (`.ll`):** LangRef syntax; human debug / `opt -S` / patches.
- **Bitcode (`.bc`):** bitstream container + LLVM IR encoding
  (`llvm/docs/BitCodeFormat.md`, Overview); fast load.

Unified load path: `llvm/include/llvm/IRReader/IRReader.h` — `parseIR` /
`getLazyIRModule` auto-detect bitcode vs assembly. I pick `.ll` when reading by
eye, `.bc` when piping machines.
