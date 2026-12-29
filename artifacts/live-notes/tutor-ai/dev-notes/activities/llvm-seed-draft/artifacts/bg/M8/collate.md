# Collate M8
- result: pass
- evidence: `rg -n -e '--target' -e '-march' -e '-mcpu' -e '-mabi' learning/llvm/docs/report.md`: all four flags on the Clang driver line `clang --target=riscv64-unknown-elf -march=rv64gc -mabi=lp64d -mcpu=<cpu> hello.c` (line 807)
- evidence: `rg -n -e '--precompile' -e '-include-pch' learning/llvm/docs/report.md`: both commands at lines 827-828 (`clang --precompile -x c-header header.h -o header.pch`, `clang -include-pch header.pch main.c -o main`)
- evidence: `rg -n '^# ' learning/llvm/docs/report.md`: eight headings present (How to use this note, Day-to-day tools, Core mental model and phase map, LLVM IR overview, Lowering and RISCV, ELF exploration tools, Try from the CLI, Revision)
- evidence: `git diff -- learning/llvm/docs/ir-pass-manager.md`: empty, exit 0
- evidence: `cd learning/llvm/docs && ./scripts/build.sh report`: exit 0; `learning/llvm/docs/report.pdf` written 2026-12-01 01:17 (762557 bytes)
- evidence: `curl -sS -o /dev/null -w '%{http_code}' --max-time 5 http://127.0.0.1:8765/preview/`: HTTP 200
- joins: none
- next: none
