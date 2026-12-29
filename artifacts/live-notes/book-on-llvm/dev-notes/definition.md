# Personal LLVM reference

## Purpose

This charter is the single home for project scope. The project builds one personal working reference on LLVM and its tools and libraries. You use that reference while you change LLVM, so the high-level picture stays available beside the source.

## Audience

You are the only reader. The charter and the later report speak to you while you change LLVM. Every line is a working note to you.

## Subject

The subject is LLVM and its tools and libraries. The reference maps compiler theory to concrete source. The reference describes data and operations at several levels. A lower level stays a black box with clear inputs and outputs.

Diagrams show structure and flow. One core mental model states what the rest of LLVM builds on. The reference shows how a feature crosses compiler phases. The reference separates the necessary core from optional parts. The reference names the entry and the exit of each phase in the source.

The language focus is C11, with some C++. Small subsystems stay in scope: the command line, common data structures, coding conventions, and TableGen. The reference tells you how to try a feature from the command line.

The emphasis is LLVM IR, lowering to machine instructions, and the RISCV backend. Local standards sit in repo-root `artifacts/`: C11, ELF, compiler theory, and linker scripts.

## Scale and homes

The report starts at about 7 pages. The same report grows in place into a book. The report home is repo-root `docs/`.

Later writing maintains `docs/` with the `dev-doc` skill. `docs/` uses the `dev-doc` formats `report` and `html` only. The format `report` is Pandoc Markdown to a Typst PDF. The format `html` is the Markdown preview.

Support files live in repo-root `artifacts/`. Support files are local references, programs, patches, and other files for the report. The charter records the scale and the homes. The charter does not create the report.

## Navigation

The reference keeps a usable picture at several levels. You work against real source lines. You map feature work across components without drowning in uncorrelated detail. You move from a high-level concept to the implementation that carries it. You map an observed behavior to the component that causes it.

## Catch-up

The report describes one `llvm-project` submodule commit. That commit is the pin.

Each intended sync is an explicitly created catch-up activity. The sync is not automatic. Small drift shows up about every six months. That interval is an expected rate. It is not a calendar.

The catch-up activity diffs cited paths from the current pin to the chosen commit. A citation names a repo path and a symbol. The symbol is a function, a class, a TableGen definition, or a heading. The prose quotes the source lines. The citation does not use a line number. Catch-up re-reads the symbol when the path changed.

Catch-up updates only sections whose cited files changed. It also reviews parent sections and introductions that refer to a changed sub-section. It splits the report into aspects and uses sub-agents so each aspect stays within context.

A feature activity does not refresh unrelated sections. The pin moves after the catch-up work.

A small effect updates only the affected sentences, block diagram, dependency, or operation type. A large effect rewrites the high-level claim those items carry.

A new LLVM feature the report does not cite yet waits for a feature activity.

## Revision record

The report keeps a Revision chapter. Each catch-up appends one entry. The entry names the LLVM commits and tags for that sync. The entry states what changed, including small and large effects on sentences, diagrams, dependencies, and operation types.
