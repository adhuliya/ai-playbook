# Collate M4
- result: pass
- evidence: `rg -n 'ThinLTO|FullLTO|buildThinLTO|buildLTO|lto-debug-pass-manager' learning/llvm/docs/ir-pass-manager.md`: matches (Thin/Full builders, EP, `--lto-debug-pass-manager`)
- evidence: `rg -n 'Intrinsic::|getOrInsertDeclaration|Intrinsics\.td|CreateIntrinsic' learning/llvm/docs/ir-pass-manager.md`: matches (use/add path + trap example)
- evidence: `rg -n 'helloworld|HelloWorldPass|Bye|strip-dead-prototypes|opt -passes=' learning/llvm/docs/ir-pass-manager.md`: matches (curated table + run hints)
- evidence: `cd learning/llvm/docs && ./scripts/build.sh report`: exit 0; `learning/llvm/docs/report.pdf` present
- evidence: `pdftotext learning/llvm/docs/report.pdf - | rg -n 'ThinLTO|Intrinsic::|helloworld' | head`: ThinLTO, Intrinsic::, helloworld in PDF text
- joins: packs → stitch order LTO then intrinsics then examples; no overlap/gap; cases lto-thin-full-placement, intrinsics-use-add, example-passes-curated, report-pdf-with-sibling all pass
- next: none
