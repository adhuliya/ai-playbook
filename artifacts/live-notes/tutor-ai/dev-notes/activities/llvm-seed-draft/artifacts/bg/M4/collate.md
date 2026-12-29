# Collate M4
- result: pass
- evidence: `cd learning/llvm/docs && ./scripts/build.sh report` (job): exit 0; `learning/llvm/docs/report.pdf` 188167 bytes still present. HTML per BUILD.md = `learning/llvm/docs/preview/` + `./scripts/serve-preview.sh`; job smoke HTTP 200 on `/preview/index.html`, `/preview/report-browser.md`, `/report.pdf`. Re-check: preview artifacts present; spine H1s + pin `7a3b1d5c172a53b8d4167407290f1634b520c060` still in `learning/llvm/docs/report.md`.
- job: `.dev-notes/activities/seed-draft/artifacts/bg/M4/e2e.md` — result `done`; case `e2e docs: report-pdf-and-html` pass
- joins: none
- next: none
