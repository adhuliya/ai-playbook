# Slice M3

## Current Design

The engine is `span/pkg/analysis` (the spec interface, the runner), the fact containers and values (`span/pkg/analysis/lattice` and the analysis files), and the clients in `span/pkg/clients`; `registry.go` maps a name to a client and `span analyze` drives it. The engine reads a loaded TU (`span/pkg/spir`) and never edits it. An analysis is a stateless spec; the runner owns the graph, the worklist, and the fact maps (DD2). Facts are compact and sparse with a default (DD4). A call follows one protocol: split shared and private, bind through the analysis's own transfer, overlay, drop the callee's locals (DD5); without an interprocedural engine a call is a sound stub. Every analysis reaches a fixed point on every function, in both directions, deterministically (DD3). Analyses are built one at a time as full slices (DD6). The reasoning and the open points are in `artifacts/engine-interface-scheme.md`. Builds and tests run in the dev container. The evidence signals are the unit and lit tests, `make dev-suite` with its analyze stage, and `make go-cov` with the gates of DD9.


- [ ] M3: Fact containers, the toolkit, and the call-site protocol
  Build `EntityMap`, the small-set and bit forms, and their benchmarks. Build the toolkit: escaped locations, the shared and private partition, summary locals of recursive functions, the functions that match a function type, the havoc set, and the lowering of a call and a return into synthetic assignments with the return cell. Implement the protocol (split, bind, overlay, drop) and the havoc stub, and test it with a test-only context-insensitive driver, forward and backward, with recursion. Settle the open points of the scheme (section 7). Touches `span/pkg/analysis`, `analysis/lattice`, and possibly a small accessor in `span/pkg/spir`.
  - reads: RD4, RD5, DD1, DD4, DD5, DD10
  - tests:
    - unit values: `entity-map-default`, `entity-map-cow`, `small-set-spill`, `entity-map-restrict-overlay`
    - benchmark: `value-benchmarks`: results recorded in `artifacts/engine-baseline.md`
    - unit toolkit: `escaped-locations`, `shared-private-partition`, `recursion-summary-locals`, `type-matched-functions`, `call-havoc-set`, `call-lowering`
    - integration toolkit to SPIR: `toolkit-spir-boundary`: answers on corpus TUs equal hand-written expectations
    - integration call protocol: `call-protocol-forward`, `call-protocol-backward`, `call-protocol-recursion`
  - evidence:
    - `cd span && go test ./pkg/analysis/...`
    - `cd span && go test -bench . ./pkg/analysis/lattice/...`

## RD4: Fast, compact data-flow values
- kind: internal-behavior
- Each analysis stores its values in the smallest form that fits: an interval is two 64-bit numbers plus flags; a points-to set holds up to three pointees inline and spills when larger; liveness is a bit per entity; a definition set uses the small-set form.
- Entity-keyed facts are sparse with a default: an entity that is absent has the default value (Top or Bot, per analysis), so a fact costs in proportion to the entities that differ. Copies share storage until written.
- Speed and memory are measured: Go benchmarks per value type, and the dev-suite run time and allocations per analysis against the M1 baselines. A slower or larger result than the baseline needs a recorded reason.


## RD5: The call-site protocol and sound stubs
- kind: software-interface
- The engine provides the call-site scheme the interprocedural engine will use: split a fact into the part the callee can see (globals, heap objects, escaped locals) and the caller's private frame; bind actual arguments to formal parameters and the return value to the call result through the analysis's own transfer function; overlay the callee's shared result on the caller's frame; drop the callee's locals. It works for forward and for backward analyses, for recursion, and leaves the choice of context (call string or value) to the next sibling.
- Without an interprocedural engine, a call uses the sound stub: the callee may change globals, escaped locals and parameters, and heap objects; the call result is unknown (DC02).
- A small toolkit gives every analysis the same answers: the shared-or-private partition, the escaped locations of a function, the functions that match a function type, and the havoc set of a call. It reads only the loaded TU.
- The protocol is tested here by a test-only context-insensitive driver on recursive and non-recursive programs.


## Cases
- RD4: benchmark: `value-benchmarks` (planned for M3)
- RD5: integration call protocol: `call-protocol-forward`, `call-protocol-backward`, `call-protocol-recursion` (planned for M3)

### DD1: Scope and boundary
- cites: DC11, DC13
- Owns `span/pkg/analysis` (the interprocedural files only as DC11 says), `analysis/lattice`, `span/pkg/clients`, the `analyze` command's analysis names, and the dev-suite analyze stage.
- Does not own `span/pkg/spir` (a small accessor is allowed, with a test), `linker.go`, `spir.proto`, or `slang`. The next siblings own context methods and the three approaches, but this interface must carry them (DD2, DD5).
- Reuse what the audit rates sound; a new type needs a gap in `engine-review.md`.


### DD4: Fact representation
- cites: DC05
- Entity-keyed facts use `EntityMap[V]`: sparse with a default, small-array path up to about 8 entries, copy on write, strong and weak update, `Restrict`, `Overlay`.
- Values: interval = two 64-bit words plus flags; points-to = three inline pointees, spill to a shared set, flag for "any"; liveness = bit per entity; definitions = the small-set form. Sizes and thresholds are measured in M2 and M3.
- Go benchmarks exist per value type; the dev-suite time and allocations per analysis are compared with the M1 baselines.


### DD5: The call-site protocol and the toolkit
- cites: DC06, DC02, DC01
- Shared entities: globals, heap objects, and escaped locals and parameters. Private: all other locals. The toolkit computes the partition once per TU.
- Forward at a call: split; entry fact = shared part plus the synthetic assignments `formal := actual` through `Transfer`; run the callee; result = caller frame overlaid with the callee's shared exit, plus `result := ret(F)`; callee privates dropped. Backward mirrors it with the backward transfer of the same assignments.
- `return o` is lowered to `ret(F) := o`. Escaped locals of a function in a recursion cycle are summary locations (weak updates only).
- Without an interprocedural engine: the havoc stub (shared entities become Bot, result unknown). Indirect calls and callees with no body use the stub. The toolkit also gives the functions that match a function type.
- A test-only context-insensitive driver tests the protocol, forward and backward, with and without recursion.
- Open points are listed in `artifacts/engine-interface-scheme.md` section 7.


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

## DC05: Compact, analysis-specific values; sparse entity facts with a default
- level: design-choice
- chosen: Each analysis picks its value form (interval as two 64-bit words plus flags; points-to as three inline pointees with spill; liveness as bits). An entity-keyed fact is a sparse map with a default value, copy on write; absent entities have the default. The engine stores block-boundary facts only and replays a block for a per-instruction fact on demand. (User direction and examples; sizes and thresholds are measured in M2.)
- why: Speed and memory are first-class goals, and most entities share the default value.
- alternatives:
  - A boxed `Lattice` value per entity in a hash map (today): allocation and indirection on every operation.
  - Dense arrays per function: fast but large for functions with many entities and few differing values.


## DC06: The call-site protocol: split, bind through transfer, overlay, drop
- level: design-choice
- chosen: At a call, split the fact into shared entities (globals, heap objects, escaped locals) and the caller's private frame. Bind arguments to parameters, and the return value to the call result, with synthetic assignments run through the analysis's own transfer function (backward analyses run the backward transfer of the same assignments). Overlay the callee's shared result on the caller's frame; drop the callee's locals. A `return o` is lowered to an assignment to a per-function return cell. Escaped locals of a function in a recursion cycle are summary locations (weak updates only). Details in `artifacts/engine-interface-scheme.md`. (User asked for a clean scheme; the scheme is the agent's proposal.)
- why: It needs no per-analysis call code, is exact for the frame, is safe for recursion because the callee's entry fact never holds the caller's private values, and leaves context choice to the next sibling.
- alternatives:
  - Pass the whole fact into the callee and back (today): leaks caller locals into the callee and callee locals into the caller; unsound for recursion.
  - Each analysis writes its own call code: repeated, easy to get wrong.


## DC02: Sound, conservative call stubs
- level: design-choice
- chosen: Without an interprocedural engine, every analysis assumes at a call that the callee may change globals, escaped locals and parameters, and heap objects. The call result is unknown. (User choice.)
- why: A stand-alone intra result must be sound; the interprocedural layers later replace the stub with callee facts and only gain precision.
- alternatives:
  - Identity through the call (today): precise but unsound, and later layers would inherit wrong facts.


## DC01: Points-to depth: heap sites, array summary, function pointers as regular pointers
- level: design-choice
- chosen: Add one heap object per allocation site (`malloc`, `calloc`, `realloc`) and one summary location per array. A function pointer is a regular pointer; its pointee set is the set of functions that match its function type. The engine does not resolve call targets. (User choice.)
- why: SPEC programs allocate and use arrays and function pointers constantly; without them the points-to sets say little. Treating a function pointer like any pointer keeps one mechanism.
- alternatives:
  - Keep the current stack, global, and field model: least work, but heap and array accesses stay unmodeled.
  - Resolve indirect call targets inside the engine: belongs with the interprocedural layers, not the intra engine.


