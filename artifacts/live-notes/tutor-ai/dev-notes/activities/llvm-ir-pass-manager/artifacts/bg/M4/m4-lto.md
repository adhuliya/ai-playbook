# Job m4-lto
- result: done
- changed: `.dev-notes/activities/llvm-ir-pass-manager/artifacts/bg/M4/pack-lto.md`
- tests: section presence in pack (no learning/llvm/docs/ edit; no build cmd in prompt): Thin/Full pre/post builders, EP callbacks, clang/lld hooks, placement decision, debug verify covered with path+symbol anchors
- case: lto-thin-full-placement: pass
- notes: Pack only; stitch into `learning/llvm/docs/ir-pass-manager.md` later. Voice matches seed working notes. Relies on chapter wiring/alter for non-LTO EP map; this pack owns Thin vs Full phase placement and LTO-specific verify levers. Confirmed builders/EPs/`lto::opt`/lld `createConfig` against pin.
