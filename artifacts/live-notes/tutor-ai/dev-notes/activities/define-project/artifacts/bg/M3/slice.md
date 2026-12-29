# Slice M3

## Current Design

The only product file is `.dev-notes/definition.md`. Do not scaffold `learning/llvm/docs/` and do not write the report. The H1 names the project. The H2 order is Purpose, Audience, Subject, Scale and homes, Navigation, Catch-up, Revision record (DD8). Purpose, audience, subject, scale, homes, and navigation are one writing pass. Catch-up and the revision record are the next pass. Catch-up text follows the pin, the explicit sync, upward review, the small-versus-large rule, and path-and-symbol citations (DD5, DD6, DD7). It does not add a refresh script. Heading checks are the runnable evidence. Each case also requires a read of that section for the named phrase.


- [ ] M3: Confirm the charter matches the goal
  Read `.dev-notes/definition.md` as one charter. Confirm every required section is present and the idea-dump opening is gone.
  - reads: RD1, RD2, RD3, RD4, RD5, RD6, RD7, RD8, DD1, DD8
  - tests:
    - e2e `.dev-notes/definition.md`: charter-covers-goal: all seven H2s exist, and the file states the personal charter rather than the raw dump
  - evidence:
    - `rg -q '^## Purpose$' .dev-notes/definition.md && rg -q '^## Audience$' .dev-notes/definition.md && rg -q '^## Subject$' .dev-notes/definition.md && rg -q '^## Scale and homes$' .dev-notes/definition.md && rg -q '^## Navigation$' .dev-notes/definition.md && rg -q '^## Catch-up$' .dev-notes/definition.md && rg -q '^## Revision record$' .dev-notes/definition.md`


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

## Cases
- RD1: e2e: charter-covers-goal (planned for M3)

### DD1: Charter-only deliverable
- cites: DC01
- This activity rewrites `.dev-notes/definition.md` and stops there. It does not add a future-activity roadmap or a first-report content spine. Later activities plan their own work from that charter.


### DD8: Charter section order
- cites: DC10
- `.dev-notes/definition.md` uses one H1 and these H2 sections, in order: Purpose, Audience, Subject, Scale and homes, Navigation, Catch-up, Revision record.


## DC01: Charter-only deliverable
- level: design-choice
- chosen: Rewrite `.dev-notes/definition.md` only. No future-activity roadmap and no first-report content spine in this activity.
- why: User chose (a). Future activities invent their own roadmaps. Keeps this activity a charter, not a plan of books.
- alternatives:
  - Definition plus named activity roadmap: rejected; user wants later activities free to plan.
  - Definition plus 7-page topic spine: rejected; topic order belongs to the activity that writes the report.


## DC10: Charter section order
- level: design-choice
- chosen: `.dev-notes/definition.md` uses one H1 and these H2 sections, in order: Purpose, Audience, Subject, Scale and homes, Navigation, Catch-up, Revision record.
- why: Each section is the home of one requirements cluster. A later activity can open one section.
- alternatives:
  - Keep the dump headings Qualities, Whats, and Resources: rejected; that shape mixes policy with a question list.
  - Put the catch-up guideline in a second file: rejected; the charter stays one file.

