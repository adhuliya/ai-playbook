# Requirement Definition

## Problem: RHPL talk needs a tight SPAN PDF deck

RHPL 2026 needs a SPAN presentation that Raghavan Komondoor can speak in 15 minutes, with questions extra, as a PDF. The journal manuscript and defence deck exist, but there is no RHPL talk at that length. The public PDF may keep backup slides after thank-you only when each slide states why it is there. This activity sits in the SPAN paper repo and produces that deck from the journal sources.

## RD1: Fifteen-minute speaking RHPL PDF
- kind: end-user-interface
- revised-by: RU2.14
- Deliver a Beamer PDF talk that Raghavan Komondoor can speak in 15 minutes. Questions are extra. Presenter is Raghavan Komondoor. Audience sees SPAN motivation, mechanism, examples, obligations, policy, results, and novelty vs Lerner/cascading. Backup slides may follow thank-you only with a stated reason.

## RD2: Starter outline and paper fidelity
- kind: end-user-interface
- Cover every beat in `misc/rhpl-ppt.md`. Use the reviewed order: results at the end, and cascading and Lerner just before novelty. Draw technical content from the journal tree rooted at `main.tex` (and existing figures/examples), not from invented examples that contradict the paper.
