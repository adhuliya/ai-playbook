# Plan Outline

This activity adds a separate LLVM IR pass-manager working chapter beside the seed report, includes it in the PDF build, and leaves the seed skeleton alone except for a thin stub. Research comes from small explore packs; the shipped product is the stitched chapter. Final check: report PDF builds with the sibling included and the required sections present.

- Plumbing (details: `agent-activity.md` M1)
  - M1: Sibling file + multi-file pandoc + seed stub — parts: `learning/llvm/docs/ir-pass-manager.md`, `learning/llvm/docs/scripts/build.sh`, Pass structure stub; tests: unit, integration
- Chapter body (details: `agent-activity.md` M2–M3)
  - M2: How the IR PM runs, how to alter it, how to debug (clang/opt/llc through pre-ISel) — parts: chapter sections for RD2–RD4; tests: unit
  - M3: IR navigate/modify, analyses, function vs module, entry/exit and registration — parts: chapter sections for RD5–RD8; tests: unit
- Placement extras + e2e (details: `agent-activity.md` M4)
  - M4: LTO thin/full, intrinsics, curated example passes; polish citations; e2e PDF — parts: RD9–RD11 sections + `learning/llvm/docs/` build; tests: unit, e2e `./scripts/build.sh report`
- Review layout (details: `agent-activity.md` M5)
  - M5: Apply RU1 — chapter page break + table cell wrap — parts: `learning/llvm/docs/ir-pass-manager.md`, `learning/llvm/docs/style-overrides.typ`; tests: unit, e2e
- Review outline + skeletal Navigate (details: `agent-activity.md` M6)
  - M6: Apply RU2 — PDF outline verify/harden Lowering prose; Navigate seed IR-overview pointer only — parts: `learning/llvm/docs/report.md`, `learning/llvm/docs/ir-pass-manager.md`; tests: unit outline, unit chapter, e2e
- Review §9.1–§9.2 (details: `agent-activity.md` M7)
  - M7: Apply RU3 — clearer wiring and alter sections, hook list, file list, 8pt body, pin spot-check — parts: chapter §9.1–§9.2 and shared report style; tests: unit, e2e `./scripts/build.sh report`
- Decisions: working-notes complete picture (not a cookbook); in-tree examples only; sibling + multi-file + stub; llc stops at pre-ISel
- More: `agent-activity.md` `# Current Plan`
