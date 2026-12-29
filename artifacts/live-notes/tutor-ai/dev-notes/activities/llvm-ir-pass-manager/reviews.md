# Reviews

## RU1: Chapter page break and table overflow

status: closed
scope: milestones M1–M4

state: Active; M1–M4 checked; Goal e2e held. Hierarchy/table-header chrome
fix already landed outside this cycle. User opens review for PDF layout
of the sibling chapter and dense tables.

- RU1.1 (user): Start the IR pass-manager chapter on a new page in the PDF — applied → M5
- RU1.2 (user): Fix table cell overflow (most cells clip / overflow in the PDF) — applied → M5

## RU2: Outline nesting + skeletal boxed-view review

status: closed
scope: milestones M1–M5; critic focus: factual correctness of chapter details; skeletal guidelines so the reader can form a boxed high-level view with incremental detailing (seed map stays the box; chapter deepens without rewriting the spine)

state: Active; M5 checked. agent-review report ready (env ready; M1 fail on
H1-first vs pagebreak; M2–M5 pass). Critics: no must; skeletal keeps
honored. Applied: hierarchy verify/harden + Navigate skeletal → M6; M1
score noted.

- RU2.1 (user): Fix PDF hierarchy completely: section 5 must not nest under section 4; sections 5.1–8 must not nest under the prose “Shared after isel: MIR passes…” (seed Lowering / RISCV region in `learning/llvm/docs/report.md` and any related PDF outline/TOC cause) — planned → M6
- RU2.2 (agent-review): Drop duplicate IR hierarchy / SSA restatement in Navigate; keep one pointer to seed `# LLVM IR overview` plus mutate-utilities table and verifier habit (`learning/llvm/docs/ir-pass-manager.md` Navigate; CONV2 / RD6) — planned → M6
- RU2.3 (agent-review): Point Navigate only at `# LLVM IR overview` (Module→Function); do not cite Pass structure for the IR walk — planned → M6
- RU2.4 (agent-review): Score M1 body-only as no YAML + H1 after optional typst `#pagebreak()`; do not treat M1.md fail as RD1 unmet; leave pagebreak in place (aligns with M5 / RU1.1) — noted: M5 pagebreak intentional; M1 H1-first check too strict; RD1 not unmet

## RU3: §9.1–§9.2 readability, tables, and conventions

status: closed
scope: milestones M6; joins M1–M5 (shipped chapter). User limit: PDF §9.1 and §9.2.

state: Active; M7 checked. CONV3, CONV4, and CONV5 recorded at close. Chapter edits for §9.1 and §9.2 applied by M7. §9.1 is "How the New IR pass manager is wired". §9.2 is "Altering IR pass pipelines".

- RU3.1 (user): Long hook names overflow table cells (`registerPipelineEarlySimplificationEPCallback`). User named §9.1.1; that heading is "opt" and has no table. The spilling hook table is §9.2.2 "Source: extension points (EP hooks)": columns EP hook / Manager (one word) / Rough place. Same shape repeats in §9.7.2 and §9.8; those copies wait. Prefer a list for this hook table. Other tables still spill, or one column is extra wide while a needed column is squeezed. Narrow a one-word column. Record the table-formatting policy in conventions. Doc edit this cycle: §9.2.2 only — applied → M7
- RU3.2 (user): In §9.1–§9.2, cover RISC-V passes: their registry, where they sit, and how they are registered — applied → M7
- RU3.3 (user): Reduce the body font by two points so more text fits on one page. This is a document style change, not sliced to §9.1–§9.2 — applied → M7
- RU3.4 (user): Add a subsection in section 9 that lists the important files. This round: files that §9.1 and §9.2 depend on — applied → M7
- RU3.5 (user): Record in conventions the heading-hierarchy rules from the outline fixes, so the same nesting mistake is not repeated (RU2.1: a later H1 must not nest under the previous H1; a prose line must not become a parent bookmark) — applied → CONV4
- RU3.6 (user): Make §9.1 more descriptive for a first reading. Explain how the New and Legacy pass managers are wired under optimization levels, and how clang and opt relate. Answer whether `buildPerModuleDefaultPipeline(Level)` is used by both, and whether that makes their pass sequence the same — applied → M7
- RU3.7 (user): Define how section 9 stays current when LLVM upstream is pulled. This round: apply that method to §9.1 and §9.2 — applied → M7
- RU3.8 (user): Raise readability for a first-time reader. Keep the top-down boxed view, with clear entry/exit criteria and entry/exit points. Concentrate this cycle on §9.1 and §9.2; later sections wait. This limit applies to the content points above — applied → M7
- RU3.9 (user): Use diagrams and real code snippets in §9.1 and §9.2 — applied → M7
- RU3.10 (user): Pin-spot-check PassBuilder / BackendUtil / TargetPassConfig / example anchors against the pin (deferred at RU2 apply; copied from agent notes) — applied → M7
