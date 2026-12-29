# Review report
## Evidence
- scope: milestones M1, M2, M3, M4, M5
- env: ready
- M1: fail
- M2: pass
- M3: pass
- M4: pass
- M5: pass
## Proposals
### Drop duplicate IR hierarchy in Navigate
- severity: should
- where: `learning/llvm/docs/ir-pass-manager.md` `## Navigate and modify IR (utilities)`
- change: Keep one pointer to seed `# LLVM IR overview` / Module→Function walk; drop restated hierarchy / SSA bullets; retain mutate-utilities table and verifier habit
- why: CONV2 / RD6 prefer pointer into seed; skeletal box then incremental detail, not re-list
- from: negative
- keep: honored `Authoring maps: analyses, mutate homes, kinds, register/placement (M3)`
### Point Navigate only at IR overview
- severity: should
- where: `learning/llvm/docs/ir-pass-manager.md` Navigate “Seed **Pass structure** / IR overview”
- change: Cite only `# LLVM IR overview` (Module→Function heading); leave Pass structure for manager / tool map
- why: Pass structure is four-layer manager map; walk lives under IR overview — dual cite mis-sends reader
- from: negative
- keep: honored `Seed four-layer map stays the box; chapter deepens IR only`
### Score M1 body-only after optional pagebreak
- severity: should
- where: `artifacts/review/M1.md` · packet `M1` / `M5` · `learning/llvm/docs/ir-pass-manager.md` L1–5 · `RD1` · `RU1.1`
- change: Treat M1 sibling-file-present as no YAML + H1 after optional typst `#pagebreak()`; do not score RD1 unmet from M1.md alone; leave pagebreak in place
- why: M5 / RU1.1 intentionally prepends pagebreak; body-only means no YAML, not “must open with `#`”
- from: negative
- keep: honored `Chapter pagebreak + dense table wrap (M5 / RU1)`
## Questions
### Pin-check chapter path+symbol anchors?
- ask: Spot-check a short PassBuilder / BackendUtil / TargetPassConfig / example-pass anchor list against pin `7a3b1d5c…`, or accept residual risk for working-notes citations?
- recommend: Spot-check a short list (M2 wiring + one example row); record any miss as follow-up
- why-it-matters: Unlocks or kills a factual-correctness pass beyond M2–M4 section-presence evidence
