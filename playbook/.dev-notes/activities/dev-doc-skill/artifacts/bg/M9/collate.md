# Collate M9
- result: pass
- evidence: `cd .agents/skills/dev-doc && ./scripts/verify.sh m9`: VERIFY OK — outline-hierarchy, ascii-headings, table-header-style, inline-code-no-y-outset, report-fontsize-8pt, table-column-wrap, skill-lean-notes, sample-regenerate
- evidence: `cd .agents/skills/dev-doc && ./scripts/verify.sh all`: VERIFY OK — prior suites plus same m9 asserts
- joins: none — theme (`style-overrides` / tokens 8pt / report.md) matches skill-docs authoring contract and verify asserts (no navy-bold headers, no `outset: (y:`, wrap/ZWSP, lean bookmark+ASCII notes); table-layout-proof PDF evidence under `artifacts/bg/M9/verify/` uses same theme path
- next: none
