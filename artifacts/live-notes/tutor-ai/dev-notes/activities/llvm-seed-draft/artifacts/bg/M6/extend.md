# Job m6-extend-worker
- result: done
- changed: `learning/llvm/docs/report.md`, `learning/llvm/docs/preview/report-browser.md`, `learning/llvm/docs/report.pdf`
- tests: `cd learning/llvm/docs && ./scripts/build.sh report`: exit 0; PDF 9 pages (262480 bytes). `rg -F -- '-Xlld' learning/llvm/docs/report.md`: no matches. HTML preview: refreshed `preview/report-browser.md` from `report.md`; serve smoke HTTP 200 on `/preview/index.html`, `/preview/report-browser.md`, `/report.pdf`
- case: linker-passthrough-wl: pass
- case: per-stage-major-ops: pass
- case: spine-sections-present: pass
- case: report-pdf-and-html: pass
- notes: Spine H1s kept. RU2.1: `-Wl,`/`-Xlinker` beside `-mllvm`/`-Xclang`; no forbidden linker-knob spelling. RU2.2: new H2 Per-stage major operations (FE→IR, mid-end, codegen, MC/object, link). Small growth; page count stayed 9. No children. Pin unchanged. refs.bib untouched.
