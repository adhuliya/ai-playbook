# Slice M2

## Current Design

The only product file is `.dev-notes/definition.md`. Do not scaffold `learning/llvm/docs/` and do not write the report. The H1 names the project. The H2 order is Purpose, Audience, Subject, Scale and homes, Navigation, Catch-up, Revision record (DD8). Purpose, audience, subject, scale, homes, and navigation are one writing pass. Catch-up and the revision record are the next pass. Catch-up text follows the pin, the explicit sync, upward review, the small-versus-large rule, and path-and-symbol citations (DD5, DD6, DD7). It does not add a refresh script. Heading checks are the runnable evidence. Each case also requires a read of that section for the named phrase.


- [ ] M2: Write catch-up and the revision record
  Add the Catch-up and Revision record sections to `.dev-notes/definition.md`. State the pin, the explicit sync, path-and-symbol citations, upward review, and the small-versus-large rule.
  - reads: RD7, RD8, DD5, DD6, DD7, DD8, REF2
  - tests:
    - unit catch-up: names-pin-citation-and-explicit-sync: Catch-up names the submodule pin, a path-and-symbol citation, and one explicit activity per sync
    - unit revision: names-revision-chapter: Revision record requires a report chapter that names commits and tags
    - integration catch-up-boundary: parents-and-small-large: Catch-up reviews parents and introductions, and it separates small effects from large ones
  - evidence:
    - `rg -n '^## (Catch-up|Revision record)$' .dev-notes/definition.md`

## RD7: Pin and shared catch-up guideline
- kind: internal-behavior
- The charter pins the report to one `llvm-project` submodule commit (DC05). It holds one shared catch-up guideline (DC06, DC07, DC08, DC09). Each intended sync is an explicitly created catch-up activity. A citation names a repo path and a symbol, and the prose quotes the source lines. The citation does not use a line number. Catch-up diffs the cited path and re-reads the symbol. It updates the sections those paths affect, and it also reviews parent sections and introductions that refer to a changed sub-section. A sub-agent takes one aspect. The pin moves after that work. Feature activities do not refresh unrelated sections. A small effect updates only the affected sentences, block diagram, dependency, or operation type. A large effect rewrites the high-level claim those items carry.


## RD8: Revision chapter
- kind: end-user-interface
- The charter requires the report to keep a Revision chapter (DC08). Each catch-up activity appends one entry. The entry names the LLVM commits and tags for that sync and states what changed, including small and large effects on sentences, diagrams, dependencies, and operation types.

## Cases
- RD7: unit: names-pin-citation-and-explicit-sync (planned for M2)
- RD7: integration: parents-and-small-large (planned for M2)
- RD8: unit: names-revision-chapter (planned for M2)

### DD5: Pin and shared catch-up guideline
- cites: DC05, DC06
- The charter states that the report describes one `llvm-project` submodule commit, and it contains the one catch-up guideline for that pin. Each intended sync is a new catch-up activity. That activity diffs cited paths, updates the sections those paths affect, and reviews parent and introduction text that refers to a changed sub-section. Sub-agents take separate aspects. The pin moves after that work. Feature activities do not refresh unrelated sections.


### DD6: Small and large edits, plus a Revision chapter
- cites: DC07, DC08
- A small effect updates only the affected sentences, block diagram, dependency, or operation type. A large effect rewrites the high-level claim, including the diagram, dependency, or operation type that carries it. The report keeps a Revision chapter. Each catch-up appends one entry that names the LLVM commits and tags for that sync and states what changed.


### DD7: Cite a path and a symbol
- cites: DC09
- A citation names a repo path and a symbol. The symbol is a function, a class, a TableGen definition, or a heading. The prose quotes the source lines. The citation does not use a line number. Catch-up diffs the path and re-reads the symbol.


### DD8: Charter section order
- cites: DC10
- `.dev-notes/definition.md` uses one H1 and these H2 sections, in order: Purpose, Audience, Subject, Scale and homes, Navigation, Catch-up, Revision record.


## DC05: Pin plus one shared catch-up guideline
- level: design-choice
- chosen: The report is pinned to one `llvm-project` submodule commit. The charter holds one shared catch-up guideline. A feature activity does not invent its own full-tree refresh. The procedure inside the guideline is still open.
- why: User accepted the pin, and asked for a practical long-run catch-up scheme. Per-activity full refresh does not scale when each activity covers only part of LLVM.
- alternatives:
  - Each section names its own commit and may stay stale: still open as a procedure choice, not the project rule.
  - Charter says only "keep current" and leaves the rule to the first writing activity: rejected; the user wants one shared guideline.


## DC06: Explicit catch-up over cited diffs
- level: design-choice
- chosen: Each intended LLVM sync is an explicitly created catch-up activity. It is not automatic. That activity diffs cited paths from the current pin to the chosen commit, updates only the sections whose cited files changed, then moves the pin. It splits the report into aspects and uses sub-agents so each aspect stays within context. Feature activities do not refresh unrelated sections. How high-level concept drift is detected is still open.
- why: User accepted option (a), asked for sub-agents per aspect, and stated that each sync is an explicit activity.
- alternatives:
  - Feature activity refreshes only the paths it edits, leaving mixed pins: rejected.
  - Catch-up re-reads the whole report: rejected.
  - Automatic catch-up on every LLVM commit: rejected; the user creates one activity per intended sync.


## DC07: Upward drift from a changed sub-section
- level: design-choice
- chosen: Catch-up reviews a section whose cited files changed, and it also reviews higher-level text that refers to that section, including a parent section and an introduction. A sub-section change can shift that higher-level concept by a small or a large degree. Both degrees are in scope. Small shifts are the common case, on the order of some part of LLVM every six months. Large shifts are rarer. How much of the parent text is rewritten for each degree is still open.
- why: User accepted option (a) and added indirect references. A file diff alone misses a parent claim that only points at the sub-section.
- alternatives:
  - Review only the section whose files changed: rejected; parent and introduction references can go stale.
  - Add a release-notes pass for uncited features: rejected with option (a).
  - Refresh high-level chapters only on a separate slower activity: rejected with option (a).


## DC08: Small and large edits, plus a Revision chapter
- level: design-choice
- chosen: Label each upward effect small or large. A small effect updates only the affected sentences, block diagram, dependency, or operation type. A large effect rewrites the high-level claim, including the diagram, dependency, or operation type that carries that claim. The report keeps a Revision chapter. Each catch-up appends one entry. The entry names the LLVM commits and tags for that sync and states what changed.
- why: User accepted a small-versus-large split and added diagrams, dependencies, operation types, and a Revision chapter that records commits and tags.
- alternatives:
  - Always rewrite the parent summary: rejected.
  - Touch the parent only on a large effect: rejected; a small effect can still change a sentence, a diagram, a dependency, or an operation type.
  - No revision log: rejected; the user wants each sync recorded.


## DC09: Cite a path and a symbol
- level: design-choice
- chosen: A citation names a repo path and a symbol. The symbol is a function, a class, a TableGen definition, or a heading. The report quotes the source lines in the prose. The citation does not use a line number. Catch-up diffs the path and re-reads the symbol.
- why: User chose (a). Quoted lines stay in the prose. The locator does not rot when nearby lines move.
- alternatives:
  - Path and line number: rejected; a line shift is not a concept change.
  - Path only: rejected; a whole-file re-read is wider than the claim.


## DC10: Charter section order
- level: design-choice
- chosen: `.dev-notes/definition.md` uses one H1 and these H2 sections, in order: Purpose, Audience, Subject, Scale and homes, Navigation, Catch-up, Revision record.
- why: Each section is the home of one requirements cluster. A later activity can open one section.
- alternatives:
  - Keep the dump headings Qualities, Whats, and Resources: rejected; that shape mixes policy with a question list.
  - Put the catch-up guideline in a second file: rejected; the charter stays one file.

- REF2: llvm-project submodule
  - source: `learning/llvm/llvm-project/` (git submodule)
  - kept: context-only
  - learned: Concrete LLVM tree the learning material must map to; not edited by this activity.

