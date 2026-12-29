# Slice M2

## Current Design

The engine is `span/pkg/analysis` (the spec interface, the runner), the fact containers and values (`span/pkg/analysis/lattice` and the analysis files), and the clients in `span/pkg/clients`; `registry.go` maps a name to a client and `span analyze` drives it. The engine reads a loaded TU (`span/pkg/spir`) and never edits it. An analysis is a stateless spec; the runner owns the graph, the worklist, and the fact maps (DD2). Facts are compact and sparse with a default (DD4). A call follows one protocol: split shared and private, bind through the analysis's own transfer, overlay, drop the callee's locals (DD5); without an interprocedural engine a call is a sound stub. Every analysis reaches a fixed point on every function, in both directions, deterministically (DD3). Analyses are built one at a time as full slices (DD6). The reasoning and the open points are in `artifacts/engine-interface-scheme.md`. Builds and tests run in the dev container. The evidence signals are the unit and lit tests, `make dev-suite` with its analyze stage, and `make go-cov` with the gates of DD9.


- [ ] M2: The spec interface, the runner, and botbot
  Write the OD25 reproduction first. Define the stateless spec and its optional capabilities, rebuild the runner on it (one fact per branch edge, widening at loop heads, determinism, errors in place of panics, graph-only bodies skipped, per-instruction facts on demand), and repair `botbot` forward and backward on it. Run the value-path spike (generics, concrete fixed shapes, boxed; bias to concrete, DC12) and record the choice. Port the interprocedural files to compile (DC11). Touches `span/pkg/analysis`, `span/pkg/clients`, and `span/test/analyze`.
  - reads: RD2, RD3, DD1, DD2, DD3, DD10
  - tests:
    - unit: `spec-capabilities`: the runner finds each optional capability; `compound-product-spec`: a test-only compound of two small specs runs in lock step
    - unit engine: `botbot-two-successor`, `edge-fact-pair`, `fixed-point-idempotent`, `deterministic-facts`, `widening-terminates`, `graph-only-body-skipped`, `backward-fixed-point`, `insn-fact-on-demand`
    - integration engine to SPIR: `engine-spir-boundary`: `botbot` forward and backward reach a fixed point on every corpus program
    - extend `span/test/analyze/botbot_smoke.analyze.c` with a two-successor program
  - evidence:
    - `cd span && go test ./pkg/analysis/...`
    - `scripts/run_in_docker.sh make test-span`

## RD2: One general analysis interface
- kind: software-interface
- An analysis is a stateless spec: direction, boundary fact, top, meet, equality, and a transfer function over one instruction. The engine owns the graph, the worklist, and the fact maps.
- Optional capabilities add what only some analyses need: per-edge transfer at a branch, widening, whole-block transfer, frame operations for calls, and the statement view and statement graph that SPAN, Lerner, and cascading use.
- The interface fits forward and backward analyses, finite and infinite domains, and entity-keyed and other facts. A compound analysis (a product of component specs) is itself a spec; a test-only compound proves it.
- The interface may replace the current `Analysis` interface. The reasoning is in `artifacts/engine-interface-scheme.md`.


## RD3: The intra engine and botbot
- kind: software-interface
- The runner reaches a fixed point on every function body of any loaded TU, in both directions. It is deterministic, never panics on a valid TU (an error names the function), and skips a graph-only body.
- A block with two successors carries one fact per edge, built by the runner (removes OD25). Loop heads get widening when the spec has it.
- `botbot` (forward and backward) is repaired and kept as the engine's smoke analysis: it propagates Bot, so a run must reach a fixed point on every corpus program.
- Per-instruction facts are computed on demand; a run stores block-boundary facts only.


## Cases
- RD2: unit: `spec-capabilities`, `compound-product-spec` (planned for M2)
- RD3: unit engine: `botbot-two-successor`, `edge-fact-pair`, `fixed-point-idempotent`, `deterministic-facts`, `widening-terminates`, `graph-only-body-skipped`, `backward-fixed-point`, `insn-fact-on-demand` (planned for M2)
- RD3: integration engine to SPIR: `engine-spir-boundary` (planned for M2)

### DD1: Scope and boundary
- cites: DC11, DC13
- Owns `span/pkg/analysis` (the interprocedural files only as DC11 says), `analysis/lattice`, `span/pkg/clients`, the `analyze` command's analysis names, and the dev-suite analyze stage.
- Does not own `span/pkg/spir` (a small accessor is allowed, with a test), `linker.go`, `spir.proto`, or `slang`. The next siblings own context methods and the three approaches, but this interface must carry them (DD2, DD5).
- Reuse what the audit rates sound; a new type needs a gap in `engine-review.md`.


### DD2: The spec interface
- cites: DC03, DC12
- A spec is stateless: `Name`, `Direction`, `Boundary`, `Top`, `Meet(dst, src)` in place, `Equal`, `Transfer(in, insn, env)`. The runner owns graph, worklist, and facts.
- Optional capabilities, found once at start: `EdgeTransfer`, `Widener`, `BlockTransfer`, `FrameOps`, `StmtView`, `StmtGraph`, `Rewrite`. The last three are the SPAN, Lerner, and cascading interfaces; they embed the base spec and are only specified here.
- A compound analysis is a spec over a product of component facts. A test-only compound (two small specs in lock step) proves the interface carries it.
- A non-generic `Runner` is the face for the driver and the registry. The value path (generics, concrete fixed shapes, or boxed) is chosen by the M2 spike with a bias to concrete types (DC12). The spec, the runner, the value containers, and the toolkit stay separate parts behind small interfaces, so a change of path touches the runner and the value types only.


### DD3: The runner
- cites: DC07
- Input: function, spec, boundary fact, call handler. Output: far-end fact, block facts, error. Deterministic order (spec order, ties by block id). A malformed fact is an error naming the function; no panic on a valid TU.
- A two-successor block holds an edge pair built by the runner. A spec without `EdgeTransfer` gives one fact for both edges. Loop heads (targets of back edges) apply `Widen` when present.
- A graph-only body is skipped. Per-instruction facts come from replaying a block (`FactAt`); the runner stores block-boundary facts only.
- `botbot` forward and backward are the engine smoke specs.


### DD10: Inherited facts to honor
- cites: DC13
- The IR facts the engine depends on are in `docs/spir-quirks.md` and `span/pkg/spir/dev-guide.md`. In particular: the global-init function has a body and no source name; `EntityStack` and `MainFuncIdSafe` are used by the analyses and stay; slang output has warnings (OD29) the engine tolerates; `span link` output is not trusted (use the xtu output); a graph-only function body is skipped; a `return` carries an operand directly.


## DC11: The interprocedural files are ported, not redesigned
- level: implementation-detail
- chosen: Replacing the `Analysis` interface forces edits to `run_ipa.go`, `callstrings.go`, and their tests. They are ported the least that keeps them compiling and their tests green; the next sibling rebuilds them on the call-site protocol. If a port is not worth its cost, the user decides whether to retire them (CONV8). (Agent default.)
- why: Call strings and value contexts belong to the next sibling, but a broken package blocks everything.
- alternatives:
  - Keep a legacy adapter for the old interface: two interfaces to maintain.
  - Delete them now: loses working code the user may want.


## DC13: Reuse what the audit finds sound
- level: implementation-detail
- chosen: Reuse the existing parts the M1 audit rates sound (the range arithmetic, `FactId`, the block worklist, the clients' transfer logic as a starting point). Replace the boxed `Lattice`/`Pair`/KV path where DC05 and DC12 say so. A new type needs a gap in `engine-review.md`. (Agent default.)
- why: The existing parts are tested; replacing everything loses that, and keeping everything blocks the speed goal.
- alternatives:
  - Rewrite the layer from scratch: loses tests and history.
  - Keep every existing type: conflicts with the speed goal.

## DC03: A stateless, general spec with optional capabilities
- level: design-choice
- chosen: An analysis is a stateless spec (direction, boundary, top, meet, equal, transfer). The engine owns the graph, the worklist, and the fact maps. Per-edge transfer, widening, whole-block transfer, frame operations, statement view, statement graph, and rewrite are optional capabilities. The current `Analysis` interface may be replaced. (User direction: general enough to define SPAN and Lerner as compound analyses over single-analysis specs, and open to changing the existing interface. The shape is the agent's proposal.)
- why: A component analysis must be callable on any statement and fact, with no traversal state, so a compound analysis can drive several of them in one traversal.
- alternatives:
  - Keep the `Analysis` interface that owns a worklist and graph: a compound analysis cannot share a traversal.
  - One fat interface with every method: forces every analysis to stub methods it does not need.


## DC12: The value path is chosen by measurement, with a bias to plain concrete types
- level: major-implementation-detail
- chosen: M2 runs a benchmark spike on `456.hmmer` (botbot and a bit-set liveness) of three paths: Go generics (`Spec[F]`), concrete non-generic code for fixed value shapes (a 64-bit word, a two-word range, a small struct), and the boxed `Lattice` interface. The user expects plain 64-bit operations to win over generics. If the result is close, the concrete path is chosen. Make practical choices during the build, and keep the parts modular: the interface in DC03 does not depend on the choice, and a change of path touches the runner and the value types only. (User note; the spike is the agent's plan.)
- why: Generics avoid boxing but may add dictionary dispatch and type-parameter plumbing; fixed-shape concrete code is the simplest and may be the fastest.
- alternatives:
  - Generics only: clean, but a possible cost on the hot path.
  - Boxed `Lattice` interface only: simple, slower for small values.


## DC07: Per-edge facts through an optional capability
- level: design-choice
- chosen: For a block with two successors the runner keeps a (true, false) pair at its end. A spec without the edge capability gives one fact, used on both edges; a spec with it (Interval) gives two. (Agent default.)
- why: OD25 is the runner asserting that the client returned a pair. Interval needs per-edge facts; the other analyses should not have to know.
- alternatives:
  - Every client builds the pair: repeats the same code and keeps the OD25 failure mode.
  - No per-edge facts: interval cannot refine on conditions.


