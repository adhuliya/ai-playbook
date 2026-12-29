# Collate M5
- result: pass
- evidence: `rg` headings on `learning/llvm/docs/report.md`: spine H1s present; RU1.1–RU1.8 sections present (MLIR/Profiling/BOLT; Pass structure + dump tips; Same stages via clang driver; llvm-mc caveats; Full/Thin LTO + lld; Phase entry/exit under driver; Listing CPU/subtarget attrs; ELF tools + key options). `cd learning/llvm/docs && ./scripts/build.sh report`: exit 0; PDF 9 pages (252266 bytes). Preview per BUILD.md (`./scripts/serve-preview.sh`): HTTP 200 on `/preview/index.html`, `/preview/report-browser.md`, `/report.pdf`. Pin `7a3b1d5c172a53b8d4167407290f1634b520c060` still in report.
- job: `.dev-notes/activities/seed-draft/artifacts/bg/M5/extend.md` — result `done`; all ten cases pass
- joins: none
- next: none
