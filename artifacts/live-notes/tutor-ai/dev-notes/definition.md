# Learning with AI agents

## Purpose

This repository holds learning activities and documents for multiple topics. Some topics use graded tutoring; others grow a formal working reference (or both). Agents help plan curricula, write documents, and navigate real codebases.

## Audience

You are the primary reader. Notes and references are working aids while you learn or change code.

## Topic layout

Each topic lives under the learning root `learning/<slug>/` (wired via `.dev-notes/learning/skillup.dir.txt` → `../../learning`):

| Path | Role |
|------|------|
| `learning.md` (+ `journal.md`, `notes.md`) | Curriculum / progress / local paths |
| `knowledge/` | Session-grown durable notes |
| `docs/` | Optional polished long-form reference (`dev-doc`) |
| `practice/` | Optional owned exercises |
| `<lab>/` | Optional Project Lab (often a git submodule) |

Workon activities stay under `.dev-notes/activities/`, not inside a topic folder.

## LLVM topic

Subject: LLVM tools and libraries. The personal working reference maps compiler theory to concrete source at several black-box levels. Emphasis: LLVM IR, lowering toward machine instructions, and the RISCV backend. Language focus: C11 with some C++. Small subsystems in scope include the command line, common data structures, coding conventions, and TableGen.

### Homes

| Home | Path |
|------|------|
| Formal report / book | `learning/llvm/docs/` (`dev-doc` formats `report` and `html` only) |
| Lab checkout | `learning/llvm/llvm-project` (git submodule) |
| Skillup notes | `learning/llvm/knowledge/` |
| Support / research packs | activity `artifacts/` under `.dev-notes/activities/*/` and `learning/llvm/knowledge/artifacts/resources/` |

The report starts around seven pages and grows in place into a longer reference. Catch-up and Revision rules below apply to that report and its pin.

### Catch-up

The report describes one `learning/llvm/llvm-project` submodule commit. That commit is the pin (currently `7a3b1d5c172a53b8d4167407290f1634b520c060`).

Each intended sync is an explicitly created catch-up activity. The sync is not automatic. Small drift shows up about every six months as an expected rate, not a calendar.

The catch-up activity diffs cited paths from the current pin to the chosen commit. A citation names a repo path and a symbol (function, class, TableGen definition, or heading). The prose quotes the source lines. The citation does not use a line number. Catch-up re-reads the symbol when the path changed.

Catch-up updates only sections whose cited files changed. It also reviews parent sections and introductions that refer to a changed sub-section. It may split the report into aspects and use sub-agents so each aspect stays within context.

A feature activity does not refresh unrelated sections. The pin moves after the catch-up work.

A small effect updates only the affected sentences, block diagram, dependency, or operation type. A large effect rewrites the high-level claim those items carry. A new LLVM feature the report does not cite yet waits for a feature activity.

### Revision record

The report keeps a Revision chapter. Each catch-up appends one entry naming the LLVM commits/tags for that sync and what changed (including small and large effects on sentences, diagrams, dependencies, and operation types).
