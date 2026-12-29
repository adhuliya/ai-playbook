# Job m7-style
- result: done
- changed: learning/llvm/docs/style-overrides.typ
- tests: `rg -n "outset" learning/llvm/docs/style-overrides.typ`: no match (exit 1); inline-code box has no vertical outset
- case: table-inline-code-fits: pass
- notes: Shared `show raw.where(block: false)` box drops `outset: (y: 3pt)`. Inset stays `(x: 3pt, y: 0pt)`. Inline size stays 7.2pt. This file does not set the 8pt body font. No table-cell rule: the outset painted outside the line box in every chapter, so the global drop keeps other inline code inside the line box too.
