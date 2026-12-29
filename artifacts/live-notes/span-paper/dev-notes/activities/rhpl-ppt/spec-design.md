# Design

## Current Design

Invariants: PDF Beamer under `rhpl2026-ppt/`; starter beats stay; reviewed order from DD2; technical claims match the journal `main.tex` tree; main talk aims at 15 minutes of speaking, questions extra. The three example walks animate a CFG with facts, views, and computed facts. Points-to is blue, interval analysis is orange, and live variables is green. Boundaries: no paper rewrite, no new experiments. Evidence: successful PDF build, reviewed-order check, and a main talk written for 15 minutes of speaking. Formal TF and policy diagrams stay paired. Backup slides stay after thank-you, each with a reason.

## Decisions

### DD1: Deck form and location
- cites: DC01, DC03, DC04
- Ship Beamer sources in `rhpl2026-ppt/` that produce `main.pdf` via `make` (`latexmk -pdf`). Lean TikZ diagrams; CambridgeUS theme aligned with defence look; do not fork the defence storyline.

### DD2: Content structure
- cites: DC02, DC05, DC06, DC07
- Slide order keeps the starter beats, with the reviewed placement: intro and payoff; separate-view transfer diagram; PTA and interval analysis as a CFG animation; PTA and live variables as a CFG animation; journal program, then a CFG walk; full transfer; obligations and unsound views without Theta; policy, then accepted and rejected views, then the per-view policy diagram; implementation; all result tables; one cascading and Lerner slide; novelty. Example animations show facts, views, and computed facts, with one color per analysis. Backup slides sit after thank-you. Cascading and Lerner are not compared through the earlier talk.

## Test Plan

- TC1 (RD1, RHPL PDF talk): e2e build-pdf; e2e content-check; e2e speak-fit
- TC2 (RD2, outline + paper fidelity): e2e outline-check

## Traceability

| RD | TC | Test cases | Paths |
|---|---|---|---|
| RD1 | TC1 | e2e: build-pdf (done by M5); e2e: content-check (done by M5); e2e: speak-fit (done by M5) | `rhpl2026-ppt/main.tex`, `rhpl2026-ppt/content.tex`, `rhpl2026-ppt/macros.sty` |
| RD2 | TC2 | e2e: outline-check (done by M1) | `rhpl2026-ppt/main.tex`, `rhpl2026-ppt/content.tex` |
