# Journal

## Created: LLVM IR pass manager chapter (→ Planning)
- goal: separate docs chapter on IR pass manager (clang/opt/llc), included into seed report without rewriting skeleton
- from: builds on `seed-draft`; catalog appended

## Approved: Plan locked (Planning → Approved)
- M1–M4; RD1–RD11; DD1–DD4; e2e `./scripts/build.sh report`
- next: conventions-ok then start-building

## Building: Begin M1 include plumbing (Approved → Active)
- conventions: ok; continue: ask
- next: M1 sibling + multi-file build + seed stub

## Milestone: M1 include plumbing
- sibling `learning/llvm/docs/ir-pass-manager.md`; multi-file `build.sh`; seed Pass structure stub; PDF embeds chapter
- evidence: `cd learning/llvm/docs && ./scripts/build.sh report`
- next: `continue` for M2

## Milestone: M2 IR PM run/alter/debug
- chapter sections wired/alter/debug through llc pre-ISel; collate pass
- evidence: section `rg` + `cd learning/llvm/docs && ./scripts/build.sh report`
- next: auto M3

## Milestone: M3 IR authoring
- analyses, IR navigate/mutate, function vs module, entry/exit+registration; collate pass
- evidence: section `rg` + PDF build
- next: auto M4

## Milestone: M4 LTO/intrinsics/examples + e2e
- chapter complete; PDF embeds sibling; collate pass
- evidence: section `rg` + `cd learning/llvm/docs && ./scripts/build.sh report` + pdftotext
- next: `mark-completed`

## Review: RU1 page break + table overflow
- RU1.1–RU1.2 → M5; cycle closed
- next: build M5

## Milestone: M5 Apply RU1
- typst `#pagebreak()` before chapter H1; table cell wrap + ZWSP in inline code
- evidence: chapter on PDF page 9 (Revision on 8); `./scripts/build.sh report`
- next: `mark-completed`

## Review: RU2 outline nesting + skeletal boxed-view (Active → Active)
- RU2.1–RU2.3 → M6; RU2.4 noted (M1 H1-first vs pagebreak); cycle closed
- next: build M6

## Milestone: M6 Apply RU2
- PDF outline: §5 sibling of §4; §5.1–5.4 under §5; §6–8 siblings; rewrote “Shared after isel” prose; Navigate → IR overview pointer only
- evidence: `./scripts/build.sh report` + outline walk
- next: `mark-completed`

## Review: RU3 §9.1–§9.2 readability
- RU3.5 → CONV4; CONV3 and CONV5 recorded; RU3.1–RU3.4 and RU3.6–RU3.10 → M7
- paths: `reviews.md`, `conventions.md`, `agent-activity.md` M7
- next: `continue` for M7

## Milestone: M7 Apply RU3
- §9.1–§9.2 deepened; hook list; file list; body 8pt; pin spot-check; RU3.1–RU3.4 and RU3.6–RU3.10 applied
- evidence: `cd learning/llvm/docs && ./scripts/build.sh report`; `artifacts/bg/M7/collate.md` pass
- next: `mark-completed`
