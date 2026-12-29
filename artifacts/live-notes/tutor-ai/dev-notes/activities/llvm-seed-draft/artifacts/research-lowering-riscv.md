# Lowering + RISCV — research pack

Pin: `learning/llvm/llvm-project` @ `7a3b1d5c172a53b8d4167407290f1634b520c060`.
Authority: this tree + in-tree / llvm.org docs matching it. No blogs.
Stitch target: ~1–2 pages after tools / phases / IR. Defer TableGen encyclopedias.

## Mental map — IR toward machine instructions

After middle-end IR is ready, codegen turns LLVM IR into target machine code.
Official spine in `llvm/docs/CodeGenerator.md` ("The high-level design of the code generator"):

1. Instruction selection — IR → target ops (virtual regs, SSA MIR)
2. Scheduling and formation — linearize the selected DAG into `MachineInstr`s
3. SSA machine opts (optional)
4. Register allocation
5. Prolog / epilog
6. Late machine opts
7. Code emission (asm or object)

Two instruction-selection frameworks sit at step 1:

- **SelectionDAG** — classic; DAG per basic block; still the default path most of the time.
- **GlobalISel** — newer; whole-function generic MIR (`gMIR`); intended replacement for SelectionDAG / FastISel (`llvm/docs/GlobalISel/index.md`).

Shared after isel: MIR passes, RA, frame, MC emission. Target hooks live under `llvm/lib/Target/<Arch>/`.

## SelectionDAG — overview depth only

Build illegal DAG from IR → optimize → legalize types → optimize → legalize ops → optimize → select target nodes → schedule / emit `MachineInstr`s.
Doc process: `llvm/docs/CodeGenerator.md` section "SelectionDAG Instruction Selection Process".

Key ideas I keep returning to:

- `SelectionDAG` / `SDNode` — target-independent DAG until select (`llvm/include/llvm/CodeGen/SelectionDAG.h`, `SelectionDAGNodes.h`).
- `TargetLowering` — what is legal; custom lowering hooks (`CodeGenerator.md` "The `TargetLowering` class").
- Patterns in `*InstrInfo.td` drive a lot of matching; leftover custom C++ in `*ISelDAGToDAG*` / `*ISelLowering*`.
- Output is SSA `MachineInstr` until RA.

RISCV SelectionDAG entry: `RISCVPassConfig::addInstSelector` → `createRISCVISelDagLegacyPass`; classes `RISCVDAGToDAGISel`, `RISCVTargetLowering`.

## GlobalISel — overview depth only

Core pipeline (`llvm/docs/GlobalISel/Pipeline.md`):

1. `IRTranslator` — LLVM IR → gMIR
2. `Legalizer` — shape ops the target can handle
3. `RegBankSelect` — bind vregs to register banks
4. `InstructionSelect` — gMIR → target MIR

Operates on the whole function; shares MIR with the rest of codegen.
RISCV wires all four via `RISCVPassConfig` (`addIRTranslator`, `addLegalizeMachineIR`, `addRegBankSelect`, `addGlobalInstructionSelect`) and keeps target GISel pieces under `llvm/lib/Target/RISCV/GISel/` (`RISCVCallLowering`, `RISCVLegalizerInfo`, `RISCVRegisterBankInfo`, `RISCVInstructionSelector`).
Toggle from tools: `-global-isel` (`llvm/lib/CodeGen/CodeGenOptions.td` field `global-isel`).

## RISCV backend — where it lives

Home directory: `llvm/lib/Target/RISCV/`.

| Role | Path / symbol |
|------|----------------|
| Target root TableGen | `RISCV.td` → `def RISCV : Target` |
| Features / extensions | `RISCVFeatures.td` (`class RISCVExtension`, many `FeatureStdExt*`) |
| TargetMachine + pass pipeline | `RISCVTargetMachine`, `RISCVPassConfig` |
| Subtarget | `RISCVSubtarget` (`ParseSubtargetFeatures` in ctor path) |
| SelectionDAG lowering / select | `RISCVTargetLowering`, `RISCVDAGToDAGISel` |
| Frame / instr / regs | `RISCVFrameLowering`, `RISCVInstrInfo`, `RISCVRegisterInfo` |
| GlobalISel | `GISel/` as above; `RISCVGISel.td`, `RISCVInstrGISel.td` |
| Triple registration | `LLVMInitializeRISCVTargetInfo` — `riscv32`, `riscv64`, `riscv32be`, `riscv64be` |
| Codegen registration | `LLVMInitializeRISCVTarget` — `RegisterTargetMachine<RISCVTargetMachine>`, pass init |
| User-facing extension status | `llvm/docs/RISCVUsage.md` |

In-tree docs worth opening while stitching: `CodeGenerator.md`, `GlobalISel/` (esp. `Pipeline.md`), `WritingAnLLVMBackend.md` (backend shape; SPARC-oriented examples), `RISCVUsage.md`.

## How a feature crosses codegen (high level)

Typical path when I chase an ISA extension end-to-end:

1. **Declare** — `RISCVFeatures.td` (`RISCVExtension` / `FeatureStdExt…`); pulled in by `RISCV.td`.
2. **Expose on CLI** — feature name becomes a `-mattr=` / march piece; `RISCVSubtarget` parses feature string (`ParseSubtargetFeatures`).
3. **Describe instructions** — gated defs in `RISCVInstrInfo*.td` (predicates from features).
4. **Lower / select** — SelectionDAG: `RISCVISelLowering` + DAG patterns; GlobalISel: legalizer / selector / banks under `GISel/`.
5. **Late target passes** — `RISCVPassConfig` inserts RISCV-only MIR passes (e.g. `RISCVInsertVSETVLI`, expand-pseudos) around the shared codegen pipeline.
6. **Assemble / MC** — `MCTargetDesc/`, AsmParser / AsmPrinter.

I do not need the full TableGen catalog for the seed page — just this crossing story plus one concrete extension example later if space allows.

## Try-from-CLI pointers (`llc`)

`llc` is the IR→machine driver (`llvm/tools/llc/`). Useful knobs I actually use:

- `-mtriple=riscv64-unknown-elf` or `riscv32-unknown-linux-gnu` — override triple (`llcdriver.cpp` `mtriple`; arches named in `RISCVUsage.md` / `LLVMInitializeRISCVTargetInfo`).
- `-mattr=+m,+a,+f,+d,+c` or `-mattr=help` — extension bits (`CodeGenToolOptions.td` `mattr`).
- `-mcpu=` — CPU / processor model when needed.
- `-global-isel` / `-global-isel-abort=` — force GlobalISel path.
- `-filetype=asm|obj` — asm dump vs object.
- Stop / print MIR around isel when debugging (common codegen `-stop-after=` / print-before patterns via the shared pass manager).

Example sketch (once a built `llc` is on PATH):

```text
llc -mtriple=riscv64-unknown-elf -mattr=+m,+a -filetype=asm foo.ll -o foo.s
llc -mtriple=riscv64-unknown-elf -global-isel -filetype=asm foo.ll -o foo-gisel.s
```

Clang front-door alternative for the same target: `-target riscv64-… -march=rv64gc` (extension story documented in `RISCVUsage.md`; keep clang details light here — tools pack owns the tour).

## Candidate anchors (sparse)

**Docs**

- `llvm/docs/CodeGenerator.md` — high-level codegen stages; SelectionDAG process; `TargetMachine` / `TargetLowering` / `MachineInstr`
- `llvm/docs/GlobalISel/index.md` — why GlobalISel; relation to SelectionDAG / FastISel
- `llvm/docs/GlobalISel/Pipeline.md` — IRTranslator → Legalizer → RegBankSelect → InstructionSelect
- `llvm/docs/RISCVUsage.md` — `riscv32` / `riscv64` triples; `-march` profiles; extension status
- `llvm/docs/WritingAnLLVMBackend.md` — backend layout under `llvm/lib/Target`

**Tree**

- `llvm/lib/Target/RISCV/RISCV.td` — `def RISCV : Target`
- `llvm/lib/Target/RISCV/RISCVFeatures.td` — `class RISCVExtension`, `FeatureStdExt*`
- `llvm/lib/Target/RISCV/RISCVTargetMachine.cpp` — `LLVMInitializeRISCVTarget`, `RISCVPassConfig`
- `llvm/lib/Target/RISCV/RISCVISelLowering.h` — `RISCVTargetLowering`
- `llvm/lib/Target/RISCV/RISCVISelDAGToDAG.h` — `RISCVDAGToDAGISel`
- `llvm/lib/Target/RISCV/GISel/RISCVInstructionSelector.cpp` — `RISCVInstructionSelector`
- `llvm/lib/Target/RISCV/TargetInfo/RISCVTargetInfo.cpp` — `LLVMInitializeRISCVTargetInfo`
- `llvm/include/llvm/CodeGen/SelectionDAGISel.h` — SelectionDAG isel base
- `llvm/include/llvm/CodeGen/GlobalISel/IRTranslator.h` (and siblings Legalizer / RegBankSelect / InstructionSelect)
- `llvm/lib/CodeGen/CodeGenOptions.td` — `global-isel`
- `llvm/tools/llc/lib/llcdriver.cpp` — `mtriple`

## Stitch notes (for the ~1–2 page section)

Open with the seven-stage codegen map, then name both isel frameworks in one breath.
Home the RISCV tree; one short "feature crosses codegen" walk.
Close with two `llc` commands (SelectionDAG default vs `-global-isel`) and the `riscv32`/`riscv64` triple table.
Cite ~3–5 anchors in the shipped page — enough to navigate, not an atlas.
Leave deep `.td` pattern lore and ADT digressions for a later chapter.
