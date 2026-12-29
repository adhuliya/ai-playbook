# Activities

High-level catalog. Details live in each activity folder.

## define-project: Define the LLVM learning-book project

Refine the project charter so later activities can grow a short report into a living LLVM reference book without rewriting the vision each time.

## seed-draft: Seed the first LLVM high-level report

Create and surgically grow the high-level LLVM working reference in `learning/llvm/docs/` with the dev-doc report and html formats, researched against the pinned `learning/llvm/llvm-project` checkout and official sources, so later activities can grow it in place.

## llvm-ir-pass-manager: LLVM IR pass manager working chapter

Add a separate `learning/llvm/docs/` chapter on the LLVM IR pass manager (clang, opt, partly llc): how it runs and is altered, debugging, analysis-use conventions, IR navigation for passes, function vs module pass choice, tool-specific registration, and LTO placement—included into the seed report without rewriting the core skeleton.
