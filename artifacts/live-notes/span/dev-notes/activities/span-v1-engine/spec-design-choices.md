# Design Decisions

## DC01: Points-to depth: heap sites, array summary, function pointers as regular pointers
- level: design-choice
- chosen: Add one heap object per allocation site (`malloc`, `calloc`, `realloc`) and one summary location per array. A function pointer is a regular pointer; its pointee set is the set of functions that match its function type. The engine does not resolve call targets. (User choice.)
- why: SPEC programs allocate and use arrays and function pointers constantly; without them the points-to sets say little. Treating a function pointer like any pointer keeps one mechanism.
- alternatives:
  - Keep the current stack, global, and field model: least work, but heap and array accesses stay unmodeled.
  - Resolve indirect call targets inside the engine: belongs with the interprocedural layers, not the intra engine.

## DC02: Sound, conservative call stubs
- level: design-choice
- chosen: Without an interprocedural engine, every analysis assumes at a call that the callee may change globals, escaped locals and parameters, and heap objects. The call result is unknown. (User choice.)
- why: A stand-alone intra result must be sound; the interprocedural layers later replace the stub with callee facts and only gain precision.
- alternatives:
  - Identity through the call (today): precise but unsound, and later layers would inherit wrong facts.

## DC03: A stateless, general spec with optional capabilities
- level: design-choice
- chosen: An analysis is a stateless spec (direction, boundary, top, meet, equal, transfer). The engine owns the graph, the worklist, and the fact maps. Per-edge transfer, widening, whole-block transfer, frame operations, statement view, statement graph, and rewrite are optional capabilities. The current `Analysis` interface may be replaced. (User direction: general enough to define SPAN and Lerner as compound analyses over single-analysis specs, and open to changing the existing interface. The shape is the agent's proposal.)
- why: A component analysis must be callable on any statement and fact, with no traversal state, so a compound analysis can drive several of them in one traversal.
- alternatives:
  - Keep the `Analysis` interface that owns a worklist and graph: a compound analysis cannot share a traversal.
  - One fat interface with every method: forces every analysis to stub methods it does not need.

## DC04: Build one analysis end to end, then the next, in rising complexity
- level: design-choice
- chosen: Order: `botbot` (the engine test), Liveness, Reaching definitions, Interval, Points-to. Each analysis is finished as a vertical slice (unit tests, lit tests, a full dev-suite run, its coverage gate, its doc section) before the next one starts. (User direction: finish one analysis fully, then the others one by one. Agent pick: Liveness first, because it is backward, has the simplest value, and proves the backward call protocol early.)
- why: The first real analysis exposes flaws in the interface while they are cheap to fix. Interval and Points-to exercise edges, widening, and rich values only after the interface has settled.
- alternatives:
  - Interval first: richest test of the interface, but a heavy first slice.
  - All analyses in parallel layers (all unit tests, then all dev-suite runs): flaws surface late.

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

## DC07: Per-edge facts through an optional capability
- level: design-choice
- chosen: For a block with two successors the runner keeps a (true, false) pair at its end. A spec without the edge capability gives one fact, used on both edges; a spec with it (Interval) gives two. (Agent default.)
- why: OD25 is the runner asserting that the client returned a pair. Interval needs per-edge facts; the other analyses should not have to know.
- alternatives:
  - Every client builds the pair: repeats the same code and keeps the OD25 failure mode.
  - No per-edge facts: interval cannot refine on conditions.

## DC08: Interval widens at loop heads; no narrowing in v1
- level: major-implementation-detail
- chosen: Widen to the type bounds at a loop head (a block that is the target of a back edge); integers only; floats are unknown. No narrowing pass in v1. (Agent default.)
- why: Widening is the minimum for termination; narrowing adds a second pass and more tests for little gain in the comparison of approaches.
- alternatives:
  - Widening with thresholds, or with a narrowing pass: more precise, more code and tests.
  - Capping the iteration count: not a real widening.

## DC09: Reaching definitions does not use points-to
- level: major-implementation-detail
- chosen: A store through a pointer, a field, or an array element is a weak definition of every escaped variable of the function. It does not read points-to facts. (Agent default.)
- why: The analyses stay independent, so the compound approaches decide how to combine them.
- alternatives:
  - Read points-to facts: more precise now, but couples two analyses in the engine layer.

## DC10: Coverage gates follow the IR work, over the engine packages
- level: design-choice
- chosen: New files 90%, other existing files 80%, measured over `span/pkg/analysis`, `span/pkg/analysis/lattice`, and `span/pkg/clients`. Excluded: `run_ipa.go`, `callstrings.go`, `span.go`, `lerners.go`, `cascading.go` (they belong to the next siblings) and generated code. (Agent default.)
- why: The same two-level gate held up on the IR layer; excluding the files of later siblings keeps the gate about this work.
- alternatives:
  - One repo-wide number: the user has not named one.
  - Include the interprocedural files: this sibling would test code it does not own.

## DC11: The interprocedural files are ported, not redesigned
- level: implementation-detail
- chosen: Replacing the `Analysis` interface forces edits to `run_ipa.go`, `callstrings.go`, and their tests. They are ported the least that keeps them compiling and their tests green; the next sibling rebuilds them on the call-site protocol. If a port is not worth its cost, the user decides whether to retire them (CONV8). (Agent default.)
- why: Call strings and value contexts belong to the next sibling, but a broken package blocks everything.
- alternatives:
  - Keep a legacy adapter for the old interface: two interfaces to maintain.
  - Delete them now: loses working code the user may want.

## DC12: The value path is chosen by measurement, with a bias to plain concrete types
- level: major-implementation-detail
- chosen: Concrete fixed-shape fact values (`TB`, later bit-sets and ranges) with `Spec[F]` generics only as the Spec API; no `Lattice` boxing on the hot path. M2 spike (microbench Meet/equal/transfer-like ops; see `artifacts/engine-baseline.md`): concrete ≈ generics (~1.005× on TB); boxed ~10× slower on TB and ~2.3× on a bit-set stand-in. Bias to concrete on a close result. (User note; measured in M2.)
- why: Generics avoid boxing but may add dictionary dispatch; fixed-shape concrete code is simplest and matched generics; boxing lost badly.
- alternatives:
  - Generics only: clean, measured nearly equal to concrete on TB.
  - Boxed `Lattice` interface only: simple, much slower for small values.

## DC13: Reuse what the audit finds sound
- level: implementation-detail
- chosen: Reuse the existing parts the M1 audit rates sound (the range arithmetic, `FactId`, the block worklist, the clients' transfer logic as a starting point). Replace the boxed `Lattice`/`Pair`/KV path where DC05 and DC12 say so. A new type needs a gap in `engine-review.md`. (Agent default.)
- why: The existing parts are tested; replacing everything loses that, and keeping everything blocks the speed goal.
- alternatives:
  - Rewrite the layer from scratch: loses tests and history.
  - Keep every existing type: conflicts with the speed goal.

## DC14: Return cell is the function entity id
- level: implementation-detail
- chosen: The return cell `ret(F)` is `EntityId(fn.Id())`. Analyses assign to it like any cell and must not require `IsVariable()`. (Agent default in M3.)
- why: No reserved id range; the function id is never otherwise a variable cell.
- alternatives:
  - Engine-reserved id range: clearer separation, more packing rules.

## DC15: Synthetic copies use a spir constructor
- level: implementation-detail
- chosen: `spir.CopyAssign` builds in-memory copy assignments that are not inserted into the TU. (Agent default in M3; CONV9 small accessor.)
- why: Analyses transfer real instruction shapes; no parallel statement type.
- alternatives:
  - Engine-side lightweight statement type: avoids spir touch, duplicates IR concepts.

## DC16: Aggregate args and returns are field copies
- level: implementation-detail
- chosen: The toolkit lists field entities of a record; the protocol runs per-field `CopyAssign`. (Agent default in M3.)
- why: Matches the entity model; no opaque blob copy.
- alternatives:
  - Treat the whole aggregate as one entity: loses field precision.

## DC17: Coverage excludes legacy boxed lattice and pending pointsto
- level: implementation-detail
- chosen: `go-cov` also filters the boxed lattice leftovers (`pair`, `kvlattice`, `maysets`, `lattice.go`, `factchanged*`, `topbot`), `analysis/util.go`, and `pointsto.go` until those clients are rebuilt on Spec. (Agent default in M4; extends DC10.)
- why: Zero-coverage superseded code would fail the old-file gate while the Spec path is built analysis-by-analysis.
- alternatives:
  - Keep them in the gate and write legacy tests: wastes effort on code being replaced.

## DC18: Reaching-defs weak stores use a heapBot flag
- level: implementation-detail
- chosen: Without points-to, a weak store or shared havoc sets `ReachFact.heapBot` (compact may-Bot) instead of updating every escaped location. (Agent default in M5 after OOM.)
- why: Per-escaped-key unions explode on large TUs; heapBot stays sound for a may-analysis and finishes the dev suite in seconds.
- alternatives:
  - Union every store id into every escaped var: sound, too slow / OOM.
  - Require points-to for weak stores: conflicts with DC09.

## DC19: Call exit Meets per-return assignments; no return cell
- level: design-choice
- replaces: DC14
- chosen: Intended call scheme drops the return cell. Bind `formal := actual` with in-memory `CopyAssign`. At each return-site fact, transfer in-memory `result := <return operand>`. Meet those results with engine `Meet` (more approximate). Write the met value onto the call result, then drop callee locals. Backward seeds each return site from the live call result and uses the backward transfer of the same assignments. Keep Spec `Meet`; do not rename it to Join. Synthetics stay `CopyAssign` (DC15). Shipped code may keep `ret(F)` lowering until a later change; the next sibling follows this handoff. (User replan after return-cell discussion.)
- why: A merged exit alone loses return operands after locals are dropped. A return cell needs clients to treat a function id as a cell; current interval, reaching defs, and points-to Transfers do not. Per-return Meet uses only real assignment Transfer.
- alternatives:
  - Keep `ret(F)` as the merged exit slot: one fact, but clients must accept a non-variable cell.
  - Run `{result = o1, result = o2}` in sequence: the last assignment kills the others.
  - Rename Meet to classical Join: same values, large API rename.
