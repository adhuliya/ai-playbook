# Critic negative
## Findings
### Chapter restates seed IR hierarchy box
- kind: convention-fight
- severity: should
- where: `learning/llvm/docs/ir-pass-manager.md` `## Navigate and modify IR (utilities)` · `CONV2` · `RD6`
- issue:
  - Seed `# LLVM IR overview` / `## Module to Function to BasicBlock to Instruction` already boxes Module→Function→BB→Instruction + SSA
  - Chapter re-lists same spine before mutate utilities; CONV2 / RD6 prefer pointer into seed, deepen only for pass work
  - Dilutes skeletal map → incremental detail: box content repeated instead of deepened
- propose: Keep one pointer to seed IR overview; drop duplicate hierarchy / SSA bullets; retain mutate-utilities table and verifier habit

### Navigate cites Pass structure for IR walk
- kind: partial-rd
- severity: should
- where: `learning/llvm/docs/ir-pass-manager.md` Navigate “Seed **Pass structure** / IR overview”
- issue:
  - `## Pass structure (clang, opt, llc)` is four-layer manager map, not Module→Function walk
  - Walk lives under `# LLVM IR overview`; dual cite mis-sends reader to wrong box
- propose: Point only at `# LLVM IR overview` (Module→Function heading); leave Pass structure for manager / tool map

### M1 fail vs M5 pagebreak — packaging contradiction
- kind: contradiction
- severity: should
- where: `artifacts/review/M1.md` · packet `M1` / `M5` · `learning/llvm/docs/ir-pass-manager.md` L1–5 · `RD1` · `RU1.1`
- issue:
  - M1.md `result: fail` because file opens with ````{=typst}` `#pagebreak()` before H1
  - M5 intentionally adds that pagebreak; M5.md `chapter-pagebreak` passes; packet still marks M1 `[x]`
  - Body-only (RD1 / DD2) means no YAML; typst fence is layout, not front matter — fail is stale “starts with `#`” check, not unmet RD1
- propose: Treat M1 unit as: no YAML + H1 present after optional typst pagebreak; do not score RD1 unmet from M1.md alone

### Factual claims rest on section-presence only
- kind: evidence-gap
- severity: should
- where: `artifacts/review/M2.md` · `M3.md` · `M4.md` · packet TC2–TC11
- issue:
  - Focus asks factual correctness of path+symbol chapter detail
  - M2–M4 evidence is `rg` heading / keyword presence; e2e is PDF exit 0
  - No pin spot-check of anchors (PassBuilder / BackendUtil / TargetPassConfig / examples) against `7a3b1d5c…`
- propose: Spot-check a short anchor list against pin, or record accepted residual risk for working-notes citations
