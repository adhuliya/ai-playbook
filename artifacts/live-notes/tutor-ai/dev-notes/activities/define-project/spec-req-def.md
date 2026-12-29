# Requirement Definition

## Problem: Project dump is not yet a charter future work can trust

The repo aims to grow a customized LLVM learning and reference book, but `.dev-notes/definition.md` is still an idea dump. Without a clear charter (audience, scale ladder from a short report to a book, update model, and the high-level↔source navigation need), later activities cannot expand content safely as LLVM moves. This activity turns that dump into a durable project definition. It does not write the report or the book.

## RD1: Durable project charter in definition.md
- kind: end-user-interface
- Rewrite `.dev-notes/definition.md` into a short, stable project charter a fresh agent can trust. Keep the vision, qualities, and "Whats?" intent from the dump. Drop raw brainstorm tone. Make the file the single home for project scope. This activity's only product file is that charter (DC01).

## RD2: Scale ladder without shipping content
- kind: internal-behavior
- Define start-small (about a 7-page report) and expand-on-demand toward a book as project policy. This activity must not create the report, the book, a topic spine, or a named activity roadmap (DC01). The charter states the scale policy and the content home (DC03). Later activities choose topics and steps.

## RD3: High-level ↔ source navigation as the primary need
- kind: end-user-interface
- The charter must center your need: keep a usable high-level picture at several levels, still work against real LLVM source lines, and map feature work across components without drowning in uncorrelated detail.

## RD4: Personal audience
- kind: end-user-interface
- Write the charter for you alone, as a working reference while you change LLVM (DC02). Do not add teaching material for peers, students, or new contributors.

## RD5: Document home and support files
- kind: internal-behavior
- The charter must name `learning/llvm/docs/` as the one living report, maintained with the `dev-doc` skill, and repo-root `artifacts/` as the home for local references, programs, patches, and other files that support that report (DC03). Formats are `report` and `html` only (DC04). Those paths are not `.dev-notes/activities/` scratch space. This activity records the policy. It does not scaffold `learning/llvm/docs/`.

## RD6: Subject bound from the dump
- kind: end-user-interface
- The charter keeps the dump's subject. Cover LLVM and its tools and libraries. Map compiler theory to concrete source. Describe data and operations at several levels, with lower levels as black boxes that have clear inputs and outputs. Include diagrams, a core mental model, and how a feature crosses compiler phases. Focus on C11, with some C++. Cover small subsystems (command line, common data structures, coding conventions, TableGen). Tell you how to try a feature from the command line. Emphasize LLVM IR, lowering to machine instructions, and the RISCV backend. Point local standards and tool docs at repo-root `artifacts/` (C11, ELF, compiler theory, linker scripts, and similar). Word every "try it" line for you, not for a class (DC02).

## RD7: Pin and shared catch-up guideline
- kind: internal-behavior
- The charter pins the report to one `llvm-project` submodule commit (DC05). It holds one shared catch-up guideline (DC06, DC07, DC08, DC09). Each intended sync is an explicitly created catch-up activity. A citation names a repo path and a symbol, and the prose quotes the source lines. The citation does not use a line number. Catch-up diffs the cited path and re-reads the symbol. It updates the sections those paths affect, and it also reviews parent sections and introductions that refer to a changed sub-section. A sub-agent takes one aspect. The pin moves after that work. Feature activities do not refresh unrelated sections. A small effect updates only the affected sentences, block diagram, dependency, or operation type. A large effect rewrites the high-level claim those items carry.

## RD8: Revision chapter
- kind: end-user-interface
- The charter requires the report to keep a Revision chapter (DC08). Each catch-up activity appends one entry. The entry names the LLVM commits and tags for that sync and states what changed, including small and large effects on sentences, diagrams, dependencies, and operation types.
