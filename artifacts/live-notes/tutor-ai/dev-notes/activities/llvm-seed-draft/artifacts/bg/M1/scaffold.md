# Job m1-scaffold-worker
- result: done
- changed: `learning/llvm/docs/` (scaffold tree via `scaffold.sh --formats=report,html`)
- tests: `cd learning/llvm/docs && ./scripts/build.sh report`: exit 0; wrote `learning/llvm/docs/report.pdf`
- case: unit scaffold: formats-report-html-only: pass
- case: unit scaffold: build-scripts-present: pass
- case: integration docs-scaffold: report-build-smoke: pass
- notes: Starters under `learning/llvm/docs/`: `report.md` + `preview/` html. No deck/poster/cheatsheet/docx/latex starter files. `scripts/build.sh` and `scripts/serve-preview.sh` present and executable. `BUILD.md` names `./scripts/build.sh report` and `./scripts/serve-preview.sh`. Evidence: `ls docs`; `test -x learning/llvm/docs/scripts/build.sh && test -x learning/llvm/docs/scripts/serve-preview.sh`; `cd learning/llvm/docs && ./scripts/build.sh report`.
