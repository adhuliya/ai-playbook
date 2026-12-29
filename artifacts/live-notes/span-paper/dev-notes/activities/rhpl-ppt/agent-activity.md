# RHPL 2026 SPAN Presentation

| Key | Value |
|---|---|
| status | Active |
| kind | thin |
| stage | design |
| conventions | pending |
| review-comments | on |
| continue | auto |
| slug | rhpl-ppt |
| branch | none |
| base-branch | master |
| ticket | none |
| notes | RU3 closed. M5 applies the CFG animations. |

# Goal

Deliver a PDF Beamer talk on SPAN for RHPL 2026 (presenter: Raghavan Komondoor) that can be spoken in 15 minutes, with questions extra. Keep the starter beats, the reviewed slide order, and journal fidelity from the `main.tex` tree.

# Scope

In scope: the Beamer deck under `rhpl2026-ppt/`, every starter-outline beat, the reviewed order (results at the end; cascading and Lerner just before novelty), backup slides after thank-you only with a stated reason, and a build that produces PDF.

Out of scope: rewriting the journal paper, new experiments, talk video/TTS, and a main talk longer than 15 minutes of speaking.

# Background and Special Notes

SPAN = Synergistic Program Analyzer; journal accepted at *Science of Computer Programming*. Collaboration via statement views (producers/consumers), not persistent transformations. Prior assets: `rhpl2026_proposal.tex`, defence Beamer at `20260223-defence/ppt/`, starter `misc/rhpl-ppt.md`. Paper digest: `artifacts/agent-notes.md`. Guide feedback: `artifacts/feedback.md`. RU2.14 set the speaking length to 15 minutes, questions extra. The public PDF keeps backup slides only with a reason.

# Current Design

See `spec-design.md`.

# Current Plan

RU3 is closed. M5 is checked. The three example walks are CFG animations of facts, views, and computed facts. Each analysis keeps one color. The main talk is still written for 15 minutes of speaking. Next is `mark-completed`.

# Milestones

- [x] M1: RHPL Beamer PDF covering the starter outline
  Create `rhpl2026-ppt/` Beamer sources, author slides for every outline beat with content grounded in the journal `main.tex` tree and useful defence-deck patterns, and produce `rhpl2026-ppt/main.pdf`.
  - reads: RD1, RD2, DD1, DD2, REF1, REF2
  - tests:
    - e2e build-pdf: `make` (or recorded latexmk) in `rhpl2026-ppt/` yields `main.pdf`
    - e2e outline-check: PDF section order matches starter outline beats in REF1
  - evidence:
    - `cd rhpl2026-ppt && make` exits 0; `main.pdf` is 39 pages
    - starter beats are present; reviewed order from M3 places results at the end and cascading plus Lerner just before novelty
    - journal motivating program is on page 15; result tables are pages 30–33
  - Superseded by: M3 — slide order and result placement
- [x] M2: Apply RU1 (motivating example, acceptance wording, result tables)
  Update `rhpl2026-ppt/` slides: show journal motivating code+CFG; say SCP accepted (no under-review); add trimmed PTA+LV, constants, and performance tables. Rebuild PDF.
  - reads: RD1, RD2, DD2, REF2
  - [x] Motivating example figure on journal slide (RU1.1)
  - [x] Accepted-SCP wording on thank-you (RU1.2)
  - [x] Trimmed result tables PTA+LV, constants, performance (RU1.3)
  - tests:
    - e2e build-pdf: `cd rhpl2026-ppt && make` yields `main.pdf`
    - e2e content-check: motivating frame shows code+CFG; thank-you has no under-review; three trimmed tables present
  - evidence:
    - `cd rhpl2026-ppt && make` (PDF builds; 23 pages)
- [x] M3: Apply RU2 (guide feedback on the RHPL deck)
  Update `rhpl2026-ppt/` slides for the guide feedback: payoff, separate views, overlay examples, obligations and policy, results at the end, and backup slides after thank-you. Leave the 15-minute length unapplied.
  - reads: RD1, RD2, DD2, REF2
  - [x] Payoff, overwrite limits, separate views, overlay examples (RU2.1–RU2.4, RU2.15)
  - [x] Obligations, policy, and rewritten policy outcomes (RU2.6–RU2.10)
  - [x] Results at the end, all rows, captions, interval analysis spelling (RU2.5, RU2.11, RU2.12, RU2.16)
  - [x] Cascading and Lerner intro, novelty, backup slides (RU2.12, RU2.13, RU2.17)
  - Superseded by: M5 — example animation form
  - tests:
    - e2e build-pdf: `cd rhpl2026-ppt && make` yields `main.pdf`
    - e2e content-check: payoff names precision and time/memory; diagrams keep separate views; examples use overlays; Theta is absent; result tables sit at the end with all benchmark rows and no parenthetical percentages; three backup slides follow thank-you, each with a reason
  - evidence:
    - `cd rhpl2026-ppt && make` (PDF builds; 42 pages)
- [x] M4: Fit the main talk to 15 minutes of speaking
  Shorten the main-talk frames in `rhpl2026-ppt/` so the talk through thank-you can be spoken in 15 minutes. Keep every required beat. Leave the backup slides after thank-you.
  - reads: RD1, RD2, DD2, REF1, REF2
  - tests:
    - e2e build-pdf: `cd rhpl2026-ppt && make` yields `main.pdf`
    - e2e speak-fit: main-talk frames end at thank-you; backup slides stay after thank-you; required beats remain; the main talk is written to be spoken in 15 minutes
  - evidence:
    - `cd rhpl2026-ppt && make` exits 0; `main.pdf` is 39 pages
    - thank-you is page 36; backup slides are pages 37–39, each with a reason
    - 25 spoken frames through thank-you; overlay pages are animation steps
    - required beats remain; slide text fits 15 minutes when the speaker points at result tables instead of reading every row
- [x] M5: Apply RU3 (CFG animation on the example slides)
  Replace the bullet walks in `rhpl2026-ppt/` with TikZ CFG animations on the interval example, the live-variables example, and the journal explanation. Show facts, views, and computed facts. Use one color per analysis. Keep the motivating program slide and the 15-minute speaking fit.
  - reads: RD1, RD2, DD1, DD2, REF2
  - tests:
    - e2e build-pdf: `cd rhpl2026-ppt && make` yields `main.pdf`
    - e2e content-check: the three example frames animate a CFG with facts, views, and computed facts; the two example titles say Collaboration; each analysis keeps one color; the motivating program slide remains
    - e2e speak-fit: main-talk frames end at thank-you; backup slides stay after thank-you; required beats remain; the main talk is written to be spoken in 15 minutes
  - evidence:
    - `cd rhpl2026-ppt && make` exits 0; `main.pdf` is 40 pages
    - Collaboration frames animate a CFG with facts, views, and computed facts
    - points-to is blue, interval analysis is orange, live variables is green
    - motivating program slide remains; thank-you is page 37; backups are pages 38–40
    - spoken frames through thank-you stay the same count; captions stay one line

# Next Steps

1. `mark-completed`
2. `create-guide` if the user guide is missing at complete
