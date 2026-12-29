# Define the LLVM learning-book project

| Key | Value |
|---|---|
| status | Paused |
| kind | full |
| stage | design |
| conventions | ok |
| review-comments | on |
| continue | auto |
| slug | define-project |
| branch | none |
| base-branch | main |
| ticket | none |
| notes | prior: Active |

# Goal

Rewrite `.dev-notes/definition.md` into a personal project charter. It states the LLVM subject, the path from a short report to a book, the homes `learning/llvm/docs/` and `artifacts/`, and the shared catch-up guideline. This activity does not write the report.

# Scope

This activity rewrites `.dev-notes/definition.md` into the project charter. The charter covers audience, subject, the scale ladder from about a 7-page report to a book, the homes `learning/llvm/docs/` and `artifacts/`, the navigation need, and the shared LLVM catch-up guideline, including the Revision chapter. It does not scaffold `learning/llvm/docs/`, write the report, or name later activities.

The charter is the project scope that later activities extend. They grow one report in `learning/llvm/docs/` and keep it pinned to the `llvm-project` submodule through explicit catch-up activities.

# Background and Special Notes

User dump lives in `.dev-notes/definition.md` (REF1). Pain: LLVM source reading loses the higher-level picture while feature work still needs real source lines. The charter must support moving between levels without drowning in uncorrelated detail.

# Current Design

See `spec-design.md`.

# Current Plan

Rewrite `.dev-notes/definition.md` in two passes, then check the whole file. Pass 1 writes Purpose through Navigation. Pass 2 writes Catch-up and Revision record. The section order is fixed (DD8). Heading checks plus a read of each section are the evidence. No report scaffold.

# Milestones

- [x] M1: Write purpose through navigation
  Replace the idea dump with the charter's first five sections in `.dev-notes/definition.md`: Purpose, Audience, Subject, Scale and homes, and Navigation.
  - reads: RD1, RD2, RD3, RD4, RD5, RD6, DD1, DD2, DD3, DD4, DD8, REF1
  - tests:
    - unit charter-file: charter-file-exists: the file has the H1 and the first five H2s
    - unit audience: reader-is-you: the Audience section says you are the only reader
    - unit subject: names-c11-ir-riscv: the Subject section names C11, LLVM IR, and the RISCV backend
    - unit scale: names-seven-pages-and-growth: the Scale section names about 7 pages and growth in place
    - unit homes: names-docs-and-artifacts: the Scale section names `learning/llvm/docs/` and `artifacts/`
    - unit navigation: names-levels-and-source: the Navigation section names several levels and real source lines
    - integration homes-boundary: docs-uses-dev-doc-report-html: `learning/llvm/docs/` is tied to `dev-doc` formats `report` and `html`
  - evidence:
    - `rg -n '^## (Purpose|Audience|Subject|Scale and homes|Navigation)$' .dev-notes/definition.md`
- [x] M2: Write catch-up and the revision record
  Add the Catch-up and Revision record sections to `.dev-notes/definition.md`. State the pin, the explicit sync, path-and-symbol citations, upward review, and the small-versus-large rule.
  - reads: RD7, RD8, DD5, DD6, DD7, DD8, REF2
  - tests:
    - unit catch-up: names-pin-citation-and-explicit-sync: Catch-up names the submodule pin, a path-and-symbol citation, and one explicit activity per sync
    - unit revision: names-revision-chapter: Revision record requires a report chapter that names commits and tags
    - integration catch-up-boundary: parents-and-small-large: Catch-up reviews parents and introductions, and it separates small effects from large ones
  - evidence:
    - `rg -n '^## (Catch-up|Revision record)$' .dev-notes/definition.md`
- [x] M3: Confirm the charter matches the goal
  Read `.dev-notes/definition.md` as one charter. Confirm every required section is present and the idea-dump opening is gone.
  - reads: RD1, RD2, RD3, RD4, RD5, RD6, RD7, RD8, DD1, DD8
  - tests:
    - e2e `.dev-notes/definition.md`: charter-covers-goal: all seven H2s exist, and the file states the personal charter rather than the raw dump
  - evidence:
    - `rg -q '^## Purpose$' .dev-notes/definition.md && rg -q '^## Audience$' .dev-notes/definition.md && rg -q '^## Subject$' .dev-notes/definition.md && rg -q '^## Scale and homes$' .dev-notes/definition.md && rg -q '^## Navigation$' .dev-notes/definition.md && rg -q '^## Catch-up$' .dev-notes/definition.md && rg -q '^## Revision record$' .dev-notes/definition.md`

# Next Steps

1. Stopped after M3 passed. Charter is written. Remaining: `mark-completed`.
Resume: kind full, stage design, conventions ok, next `continue: auto`
