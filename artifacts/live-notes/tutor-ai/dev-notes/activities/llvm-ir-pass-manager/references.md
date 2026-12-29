# References

- REF1: seed-draft activity (predecessor skeleton)
  - source: `.dev-notes/activities/seed-draft/`
  - kept: context-only
  - learned: Seed report in `learning/llvm/docs/report.md` is the high-level spine; status Paused near complete. Pass structure and IR overview sections already exist at seed depth. This activity must not rewrite that skeleton.
- REF2: seed report (include target)
  - source: `learning/llvm/docs/report.md`
  - kept: excerpt (`artifacts/report-pass-ir-excerpt.md`)
  - learned: User wants a separate chapter file included into this report. Existing Pass structure + IR overview are seed-level; excerpt keeps that spine for drafting without rewriting the skeleton.
- REF3: Pass structure + IR overview excerpt
  - source: `learning/llvm/docs/report.md` (§ Pass structure through Bitcode vs textual IR)
  - kept: excerpt (`artifacts/report-pass-ir-excerpt.md`)
  - learned: Seed anchors for new/legacy PM dump tips and Module→Instruction / SSA / types / instruction families; chapter should point here rather than rewrite.
- REF4: Planning explore packs
  - source: `artifacts/bg/explore-*.md` (docs-include, pm-entry, lto-pipes, ir-utils, aa-dt, intrinsics, ex-passes)
  - kept: context-only (reports in place)
  - learned: Include via pandoc multi-file; PassBuilder entry map; Thin/Full EPs; IR utils lookup; NewPM AA/DT/LVI; intrinsic add/use; curated helloworld/Bye/DCE-style examples.

