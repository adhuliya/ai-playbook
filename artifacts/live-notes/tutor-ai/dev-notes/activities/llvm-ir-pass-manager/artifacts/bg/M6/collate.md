# Collate
- milestone: M6
- result: pass
- jobs: inline parent (hierarchy + navigate); no worker round
- evidence:
  - `cd learning/llvm/docs && ./scripts/build.sh report`: exit 0
  - pdf-outline-lowering: §5 sibling of §4; §5.1–5.4 under §5; §6–8 siblings; no Shared-after-isel bookmark
  - navigate-seed-pointer: cites `# LLVM IR overview` only; Pass structure called out as manager map; no Module/SSA restatement list
