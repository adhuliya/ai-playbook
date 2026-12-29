# Design Decisions

## DC01: Split v1 into seven layer siblings
- level: design-choice
- chosen: Siblings by layer. A infra (TODO 0,1), B slang cross-TU (2), C SPIR review + textual dump + `span as`/`dis` (3), D core engine + four analyses (4), E call strings + value-context (5,6), F SPAN, Lerner, cascading (7,8,9), G benchmark comparison (10).
- why: Matches the layered build in the Broad Approach; each sibling has one outcome and one test boundary.
- alternatives:
  - One sibling per TODO item (11-12): too many records; items 7-9 share one orchestration design.
  - Four coarse siblings: each too large to plan and test as one unit.

## DC02: Create siblings in waves
- level: design-choice
- chosen: Create A now. Create each later sibling when its prerequisites are Complete.
- why: Later designs depend on real results of earlier layers; early scope guesses go stale.
- alternatives:
  - All seven now at `Planning`: stale scopes to rewrite.
  - A, B, C, D now: C and D share the IR contract and are better sequenced after A's audit.

## DC03: Dev container is the single environment
- level: design-choice
- chosen: Build and test inside the dev container (Linux, LLVM 19); scripts wrap `docker run`. Go-only unit tests may also run natively.
- why: The Makefile and `slang` assume `/usr/lib/llvm-19`; this host is macOS arm64 with no `protoc`.
- alternatives:
  - Support native macOS and the container: two paths to keep green.
  - Native macOS only: breaks the existing Makefile and CI path.

## DC04: Done condition is the two-pair, three-approach comparison
- level: design-choice
- chosen: v1 is done when Points-to with Liveness and Points-to with Interval run on SPAN, Lerner, and cascading over the first benchmark set, with one result table. The set grows later (SIR, coreutils).
- why: The user stated both pairs; the benchmark set is intentionally open-ended.
- alternatives:
  - Require all SPEC 2006 including gcc and perlbench: blocks v1 on scaling work.
  - 2-3 benchmarks only: too small to compare approaches.

## DC05: Parent coordinates; siblings own product code
- level: major-implementation-detail
- chosen: `span-v1` writes no product code. A parent milestone is checked when its sibling is Complete and the sibling's e2e passes. Each sibling starts with an audit of existing code, then fills gaps.
- why: Existing code covers part of TODO 4 and 5; auditing avoids rewrites. This is the agent's default (the user did not state it).
- alternatives:
  - Parent also builds shared pieces: blurs sibling boundaries.

## DC06: Full benchmark suite decided with the user at M7
- level: design-choice
- chosen: The full benchmark suite, its setup, and the result-collection criteria are decided with the user when `span-v1-bench` is planned. Until then only the dev suite (DC07) exists.
- why: The user will add SIR and coreutils programs and wants to shape the criteria with the agent.
- replaces: DC04
- alternatives:
  - Fix a 4-5 program SPEC set now: premature; ignores the user's later additions.

## DC07: Dev suite drives development
- level: design-choice
- chosen: M1 selects 2-3 medium-sized SPEC benchmarks (the user confirms the picks) and builds the unit test suite. This dev suite drives testing and development of M2-M6. The full suite runs only for the final comparison.
- why: Medium programs find real failures quickly; the full suite is too slow for each change.
- alternatives:
  - Use the full suite throughout: slow feedback.
  - Unit tests only: misses real-program failures until the end.

## DC08: Coverage target is per sibling
- level: implementation-detail
- chosen: Each sibling measures coverage for its layer, sets its own target during its planning, and reports it at completion. No repo-wide number is fixed now.
- why: Layers differ (C++ frontend, Go engine); the user asked for "good coverage" without a number.
- alternatives:
  - One repo-wide threshold now: arbitrary and hard to meet in the frontend.
