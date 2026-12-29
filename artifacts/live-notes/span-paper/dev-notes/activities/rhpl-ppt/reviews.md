# Reviews

## RU1: Motivating example, acceptance wording, result tables

status: closed
scope: in-progress M1 (`rhpl2026-ppt/`)

state: Active; M1 unchecked. Draft Beamer PDF builds (22 pages) via `make`. User opened cycle for deck content fixes before M1 check-off.

- RU1.1 (user): On the “Motivating program (journal)” slide, show the journal motivating example (`fig:example.motivating`: code + CFG), not only prose summary — applied → M2
- RU1.2 (user): Journal is accepted at Science of Computer Programming; drop “under review” / review-status wording from slides (e.g. thank-you frame) — applied → M2
- RU1.3 (user): Add trimmed journal result tables on slides: PTA+LV (`tab:results.live.pointsto`), PTA+intervals/constants (`tab:results.constants`), and performance (`tab:results.performance`); subset rows/columns to fit; omit def–use (`tab:results.defuse`) — applied → M2

## RU2: Guide feedback on the RHPL deck

status: closed
scope: milestones M2, plus joins with the M1 deck (`rhpl2026-ppt/`)

state: Active; M1, M2, M3, and M4 checked. The replan and M4 covered the 15-minute speaking length. Thank-you is followed by three backup slides, each with a reason.

- RU2.1 (user): Slide 3 — state the collaboration payoff up front: higher precision, and also the expected time/memory effect (journal: liveness can drop junk pairs so PTA often gets faster/smaller). — applied → M3
- RU2.2 (user): Slide 4 — “transformations overwrite the program” is not the only problem. Also name irreversibility / lost original program (journal cascading section) and the precision loss of coarse cascading on the motivating example (dead `init` store needs inline or a second PTA pass). — applied → M3
- RU2.3 (user): Slide 6 — each producer emits its own view; the consumer sends the incoming fact through each view and joins the results. Do not merge views into one `sts` box. — applied → M3
- RU2.4 (user): Slides 8, 10, 11 — make the PTA+IA, PTA+LV, and journal examples explain what happened and how the analyses helped each other, with step animation. — applied → M3
- RU2.5 (user): Slide 12 — drop the word “trimmed”; define Pairs; explain libquantum Mem=1.38 from the journal (small program; view-buffer overhead). Before results, explain why SPAN can cut PTA time and memory. State that SPAN does not make live-pointer points-to facts more precise; it drops dead pairs. — applied → M3
- RU2.6 (user): Slide 14 — split obligations into separate slides with small examples. Skip Θ for this talk. — applied → M3
- RU2.7 (user): Slide 15 — drop Θ. Show a picture: statement, incoming PTA fact, view from SV. Name the consumer and what “miss a write” means. Rewrite the bad-LV case: what went wrong, whose fault, and the policy fix. — applied → M3
- RU2.8 (user): Slide 16 — introduce what a policy is and its role before saying policy is not optional. — applied → M3
- RU2.9 (user): Slide 17 — expand the policy diagram: each producer’s view is separate; the consumer policy accepts or rejects each view. Before the diagram, show example views that a consumer accepts or rejects. — applied → M3
- RU2.10 (user): Slide 18 — rewrite the policy bullets so the audience can follow them. — applied → M3
- RU2.11 (user): Results — move all result tables to the end; show all benchmark rows; drop columns that do not fit; explain outlier values from the journal (placeholder reasons only if the paper is silent). PTA+LV currently sits too early versus later tables. — applied → M3
- RU2.12 (user): Do not compare with Lerner/cascading through the main talk. Introduce both briefly on one slide just before the novelty slide. Mention them in results. Put fuller “how they work” slides after the thank-you slide, with a stated reason (public upload). Spell out INA as interval analysis. — applied → M3
- RU2.13 (user): Slide 22 — first say briefly how Lerner and cascading work, then the advantages. — applied → M3
- RU2.14 (user): Main talk is 15 minutes of speaking; questions are extra. Backup slides may sit after thank-you, only with a stated reason (public upload). — applied → RD1, DD2, DC06, CONV1, M4
- RU2.15 (user): Main-talk examples (PTA+IA, PTA+LV, journal program) use Beamer overlays. Put the journal iteration walk (`fig:example.motivating.demo`) after thank-you as backup. — applied → M3
- RU2.16 (user): On result tables, drop parenthetical percentages. Show raw counts, or the paper’s normalized ratios. Explain columns in the caption. — applied → M3
- RU2.17 (user): After thank-you, three backup slides: journal iteration walk; how cascading works; how Lerner works. Each has a one-line reason (public upload). — applied → M3

## RU3: CFG animation for the example slides

status: closed
scope: milestone M1, plus joins with the current deck (`rhpl2026-ppt/`)

state: Active; M1–M4 checked; RU2 closed. Spoken frames 6, 7, and 9 are the interval example, the live-variables example, and the journal walk. Grill settled the CFG form, the Collaboration titles, the required colors, and the 15-minute speaking fit. M5 carries the deck edits.

- RU3.1 (user): On the interval example, replace the bullet walk with a CFG animation, even if the CFG has one node or a few. Show facts, the sequence of operations, and the view interaction. Retitle the frame to Collaboration on `if (*t < 1)`. — applied → M5
- RU3.2 (user): On the live-variables example, use the same CFG-and-facts animation. Retitle the frame to Collaboration on `x = *y`. — applied → M5
- RU3.3 (user): On the journal explanation frame after the motivating program, animate the journal CFG with facts, views, and computed facts. Keep the motivating program slide. — applied → M5
- RU3.4 (user): Give each analysis one fixed color for its facts, its views, and the facts computed from those views. Points-to, interval analysis, and live variables must stay distinguishable. — applied → M5
- RU3.5 (user): Keep the main talk writable for 15 minutes of speaking. The slide text should be followable without the presenter, but do not bloat it. The presenter may skip reading every line. — applied → M5



