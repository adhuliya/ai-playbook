# Research pack: LLVM IR overview

Pin: `learning/llvm/llvm-project` @ `7a3b1d5c172a53b8d4167407290f1634b520c060`.
Stitch target: ~1–2 pages inside the ~7-page seed (DC01 IR overview after tools + phase map).
Authority: pinned tree + in-tree / official docs only (DC04). Sparse path+symbol cites (DC03). Working notes to myself while changing LLVM (CONV4).

## Placement: black-box I/O at the boundaries

IR is the shared currency of the middle. Front end (Clang etc.) emits a `Module`; middle (`opt` and friends) transforms that `Module`; backend (`llc` / CodeGen) consumes LLVM IR and produces machine code / object.

Treat the crossings as black boxes with clear I/O:

- **In from FE:** AST / codegen → builds IR via `IRBuilder` into a `Module` owned by an `LLVMContext`. I do not need Clang internals for the seed.
- **Out to BE:** well-formed `Module` (textual `.ll` or bitcode `.bc`) → CodeGen. CodeGenerator.md: target-independent codegen translates “the LLVM internal representation to the machine code”. Detail of SelectionDAG/GlobalISel lives in the lowering pack, not here.

Quote lock (three equivalent forms): LangRef Introduction — IR exists as in-memory compiler IR, on-disk bitcode, and human-readable assembly; “The three different forms of LLVM are all equivalent.”

## Mental model: Module → Function → BasicBlock → Instruction

Top-down container story I keep in my head:

1. **`Module`** — translation unit. Holds functions, globals, aliases/ifuncs, named metadata, data layout, target triple. LangRef “Module Structure”; C++ `llvm::Module`.
2. **`Function`** — `define` / `declare`. Body is a CFG of basic blocks. First block is the entry; no predecessors; no PHI in entry. LangRef “Functions”; C++ `llvm::Function`.
3. **`BasicBlock`** — ordered instructions ending in exactly one terminator (`ret`, `br`, `switch`, …). Forms the CFG edges. LangRef functionstructure / terminators; C++ `llvm::BasicBlock`.
4. **`Instruction`** — one op; most produce an SSA `Value`. C++ `llvm::Instruction` <: `User` <: `Value`.

Globals (`@name`) vs locals (`%name`): LangRef Identifiers. Unnamed temps share a per-function counter with BB labels and unnamed params.

Ownership / uniquing context: `llvm::LLVMContext` (type and constant tables). Builder sugar when emitting: `llvm::IRBuilder`.

Well-formedness ≠ parse success. LangRef Well-Formedness: verifier catches dominance / shape bugs. C++ `llvm::verifyModule` / Verifier.h.

## SSA

LangRef Abstract: LLVM is an SSA-based representation. Each non-void instruction defines a value at most once; uses refer to that definition. Control-flow merges use `phi` (`PHINode`). Memory is not SSA: `alloca` / `load` / `store` (and mem2reg later) are how FE usually starts before promoting to registers.

Use-def graph: `Value` tracks users; `User` holds operand `Use`s. Instructions are the large class of users (`User.h`).

## Types (seed-level)

Typed IR is the optimization lever (LangRef Type System). For the seed map I only need:

- **First-class** types: values instructions can produce (integers `iN`, floats, `ptr`, vectors, …).
- **Aggregates:** arrays, structs (incl. opaque / named).
- **Function types:** signatures; not first-class values themselves in the usual sense of “in a register”.
- **`void`**, **`label`** (BB targets), **`metadata`**, **`token`** — special; not normal SSA payloads.

`DataLayout` + target triple on the `Module` encode ABI/layout assumptions the middle and backend rely on. Do not deep-dive ABI here.

## Instruction families (seed shortlist)

LangRef Instruction Reference groups:

| Family | Role for me | Examples |
|--------|-------------|----------|
| Terminators | End every BB; build CFG | `ret`, `br`, `switch`, `unreachable`, invoke/EH forms |
| Binary / bitwise | ALU on SSA values | `add`, `mul`, `and`, `shl`, … |
| Memory / addressing | Non-SSA memory + GEP | `alloca`, `load`, `store`, `getelementptr`, atomics |
| Conversion | Type changes | `bitcast`, `trunc`, `zext`, `ptrtoint`, … |
| Other | Control values, calls, PHI | `phi`, `call`, `select`, `icmp`/`fcmp`, `extractvalue` |

Vector / aggregate ops exist; seed only names them as “typed bulk ops”, not a catalog.

C++ mirrors live under `llvm/IR/Instructions.h` (`AllocaInst`, `LoadInst`, `StoreInst`, `GetElementPtrInst`, `CallInst`, `PHINode`, `ReturnInst`, …).

## Bitcode vs textual IR

Same IR, two on-disk shapes (plus in-memory):

- **Textual (`.ll`):** LangRef syntax; human debug / `opt -S` / patches. Asm parse/write in-tree.
- **Bitcode (`.bc`):** BitCodeFormat.md — bitstream container + LLVM IR encoding; fast load (JIT-friendly per LangRef). Reader/Writer: `llvm/Bitcode/BitcodeReader.h`, `BitcodeWriter.h` (`WriteBitcodeToFile`).

Unified load path: `llvm/IRReader/IRReader.h` — `parseIR` / `getLazyIRModule` auto-detect bitcode vs assembly.

Seed claim: tools accept either; I pick `.ll` when reading by eye, `.bc` when piping machines.

## Candidate anchors (sparse)

| Claim area | Path | Symbol / heading |
|------------|------|------------------|
| Three forms + SSA | `llvm/docs/LangRef.md` | Abstract; Introduction |
| Module / Function / BB shape | `llvm/docs/LangRef.md` | Module Structure; Functions |
| Types | `llvm/docs/LangRef.md` | Type System; First Class Types |
| Instruction families | `llvm/docs/LangRef.md` | Instruction Reference (+ Terminator / Binary / Memory / Other) |
| Bitcode | `llvm/docs/BitCodeFormat.md` | Overview; LLVM IR Encoding |
| Codegen consumes IR | `llvm/docs/CodeGenerator.md` | Introduction |
| In-memory Module | `llvm/include/llvm/IR/Module.h` | `Module` |
| Function / BB / Inst | `llvm/include/llvm/IR/{Function,BasicBlock,Instruction,Value,Type}.h` | `Function`, `BasicBlock`, `Instruction`, `Value`, `Type` |
| SSA use-def | `llvm/include/llvm/IR/User.h` | `User` |
| Emit helper | `llvm/include/llvm/IR/IRBuilder.h` | `IRBuilder` |
| Context | `llvm/include/llvm/IR/LLVMContext.h` | `LLVMContext` |
| Verify | `llvm/include/llvm/IR/Verifier.h` | verifier API |
| Dual on-disk load | `llvm/include/llvm/IRReader/IRReader.h` | `parseIR` |
| Bitcode I/O | `llvm/include/llvm/Bitcode/{BitcodeReader,BitcodeWriter}.h` | reader API; `WriteBitcodeToFile` |

No line numbers. No blog cites.

## Stitch notes (~1–2 pages)

Order that fits the spine:

1. One paragraph: IR sits between FE emit and BE consume; three equivalent forms.
2. One short hierarchy: Module / Function / BB / Instruction + CFG terminator rule.
3. SSA + phi vs memory (`alloca`/`load`/`store`) in a few sentences.
4. Types: first-class vs aggregates vs special; point at LangRef Type System, not a type encyclopedia.
5. Instruction family table (terminators, ALU, memory, convert, other/call/phi) — examples only.
6. `.ll` vs `.bc` + `IRReader` auto-detect; one cite each to LangRef Introduction and BitCodeFormat Overview.
7. Two or three path+symbol anchors in the prose (Module.h `Module`, LangRef Functions, CodeGenerator Introduction). Leave lowering/RISCV and tool CLI walkthroughs to sibling packs.

Out of scope for this pack: pass manager catalogs, metadata deep dive, debug info format, ThinLTO summary, Clang AST→IR walk.
