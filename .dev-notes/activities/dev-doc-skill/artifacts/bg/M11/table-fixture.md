# Job m11-table-fixture
- result: done
- changed: `.agents/skills/dev-doc/templates/style-overrides.typ`; `.agents/skills/dev-doc/templates/report.md`; `.agents/skills/dev-doc/scripts/verify.sh`; `.agents/skills/dev-doc/sample/*` via compile; `.dev-notes/activities/dev-doc-skill/artifacts/bg/M11/verify/`
- tests: `cd .agents/skills/dev-doc && ./scripts/verify.sh m11`: VERIFY OK; `./scripts/verify.sh all`: VERIFY OK
- case: table-layout-proof-40: pass
- notes: Pandoc equal-% pipe tables rewritten to `(auto,) * N` so sparse cols stay narrow; ZWSP wrap covers 40+ ids; proof PDF + layout extract under `artifacts/bg/M11/verify/`; SKILL.md / rendering.md left to m11-authoring-notes
