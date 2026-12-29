# Engine interface and call-site scheme

Working design for the analysis interface, the fact representation, and the call-site protocol. It answers the user's planning notes: a general interface that also defines the compound approaches, compact and fast values, and a clean call-site scheme. The records `spec-design.md` (DD2 to DD6) hold the short, binding form; this file holds the reasoning and the open points. M2 and M3 confirm or change it with measurements.

Terms follow the code today. **Top** is the most precise value and the identity of Meet; **Bot** is the most approximate value. `Meet` merges two facts toward Bot. A nil or absent value is Top unless an analysis sets another default.

## 1. Goals the interface must meet

1. General: any analysis fits, forward or backward, finite or infinite domain, entity-keyed or not.
2. The same interface defines the compound approaches: SPAN (an analysis that asks others for statement views), Lerner (lock-step analyses that rewrite statements), and cascading (a sequence of analyses and transformations). A compound analysis is itself a spec over a product of component facts.
3. Fast: no boxing of small values, no per-fact map when a few words do, no per-instruction fact storage unless asked.
4. Ready for the interprocedural engine: the call-site protocol (section 5) is built here and tested here, so the next sibling only chooses contexts.

## 2. The spec is stateless; the engine owns the run

Today an `Analysis` owns a worklist and a graph (`WorkList()`, `SetGraph`). That blocks reuse as a component: two analyses cannot share one traversal, and a compound analysis cannot call a component on an arbitrary statement.

Proposal: a spec is a set of pure functions over facts. The engine owns the graph, the worklist, and the fact maps.

```go
// F is the fact (data-flow value) at a program point. Value types are fine.
type Spec[F any] interface {
    Name() string
    Direction() Direction                 // Forward or Backward
    Boundary(fn *spir.Function) F         // fact at entry (forward) or exit (backward)
    Top() F                               // identity of Meet
    Meet(dst *F, src F) (changed bool)    // dst = dst meet src, in place
    Equal(a, b F) bool
    Transfer(in F, insn spir.Insn, env *Env) F   // one instruction, in the analysis direction
}
```

Optional capabilities, found once by type assertion when the engine starts (no per-call assertion):

| Capability | Purpose |
|---|---|
| `EdgeTransfer[F]` | for a conditional branch, return one fact per edge (interval refinement); default: the same fact on both edges |
| `Widener[F]` | `Widen(dst *F, src F) bool`, applied at loop heads |
| `BlockTransfer[F]` | transfer a whole block at once (a precomputed gen/kill) |
| `FrameOps[F]` | split and overlay a fact by entity visibility (section 5); default for facts built on `EntityMap` |
| `StmtView[F]` | SPAN: from a fact, give simpler views of a statement |
| `StmtGraph[F]` | Lerner: replace a statement by a small graph |
| `Rewrite[F]` | cascading: produce a transformed graph from the facts |

The last three are the interfaces `span.go`, `lerners.go`, and `cascading.go` already sketch; they embed `Spec[F]`. This sibling does not implement them. It proves that they can be written over the base interface: M3 ends with a test-only compound spec (a product of two small specs run in lock step) so the claim is checked.

`Env` carries what a transfer function may read: the TU, the current function, the visibility partition (section 5), and the call-site lowering helpers. It carries no analysis state.

A driver needs one non-generic face, because the registry holds analyses with different `F`: `Runner` (`Run(tu, opts) (Result, error)`). `NewRunner[F](Spec[F])` builds it. A compound over many components uses a small erased adapter (`Spec[any]`) and pays for the boxing only there.

The code above is written with Go generics only for clarity. The value path is a choice to make in M2 by a benchmark spike on `456.hmmer` (botbot and a bit-set liveness): generics, concrete non-generic code for fixed value shapes (a 64-bit word, a two-word range, a small struct), and the boxed `lattice.Lattice` path. The user expects plain 64-bit operations to beat generics; on a close result choose the concrete path. The scheme does not depend on the choice: the spec, the runner, the value containers, and the toolkit are separate parts behind small interfaces, so changing the path touches the runner and the value types only.

## 3. Fact representation: small, specific, mostly default

Rule: the analysis picks the representation that fits its values. The engine only needs `Meet`, `Equal`, and a copy.

| Analysis | Value of one entity | Fact |
|---|---|---|
| Interval | two 64-bit words (min, max) plus two flag bits; Top is an empty range, Bot is the full range of the type; the entity's type gives the signedness | `EntityMap[Range]`, default Top (unset) or Bot (a global at entry) |
| Points-to | a set of up to three pointees stored inline (3 x `EntityId`, a count); more pointees spill to a shared sorted slice or a bitset; a flag means "any" (Bot) | `EntityMap[PtsSet]`, default Top (empty) |
| Liveness | one bit | a bitset over the dense index of the entities of the function, or a sorted small set; default Top (not live) |
| Reaching definitions | a set of definition ids, same small-set form as points-to | `EntityMap[DefSet]`, default Top (empty) |

`EntityMap[V]` is the shared container for entity-keyed facts:

- Sparse with a default: an entity that is absent has the default value. Only entities that differ are stored. A new local costs nothing until it is assigned.
- Small-size path: up to about 8 entries live in a sorted array on the value itself; more entries use an open-addressing table.
- Copy on write: a fact copied for a branch shares its storage until it is written. This makes the per-edge pair cheap.
- Strong and weak update, `Restrict(keep)`, and `Overlay(other, keep)` (section 5) are methods.
- Equality and Meet iterate the smaller side.

Storage: the engine keeps one fact per block boundary (IN and OUT, or only the one a direction needs). A per-instruction fact is computed on demand by replaying the block (`FactAt(insn)`); `--dump-facts=insn` and the tests use it. A run does not allocate per-instruction maps.

M2 measures this: Go benchmarks per value type (meet, equal, copy, update) and the per-run allocation count on `456.hmmer`, against the numbers recorded in M1.

## 4. The intra runner

Input: a function, a spec, a boundary fact, and a call handler (section 5). Output: the boundary fact at the far end (the exit fact of a forward run, the entry fact of a backward run), the block facts, and an error. It is deterministic (blocks visited in the spec's order, ties by block id). A malformed fact returns an error that names the function. A branch block holds an edge pair built by the runner (OD25). Loop heads get `Widen` when the spec has it.

The default call handler is the sound stub (RD5): havoc the shared entities, make the call result unknown. The interprocedural engine passes its own handler. The runner has no idea of context.

## 5. The call-site protocol

Notation: call `k: r = F(a1, ..., an)` in caller C. `D` is the fact the analysis direction brings to the call. Entities are of two kinds from the point of view of one call:

- **Shared:** globals, heap objects (allocation sites), and the locals and parameters whose address escapes (any function's; section 6). The callee can read or write them.
- **Private to a function:** its other locals, parameters, and temporaries. No other function can name them.

The partition is computed once per TU from SPIR (the toolkit's escaped-location query) and exposed as `Env.IsShared(eid)`.

### Forward analysis (Points-to, Interval, Reaching definitions)

1. **Split.** `D` into `Shared(D)` and `Frame(D)`, the private part of C.
2. **Prologue.** Build the callee's entry fact `E`: start from `Shared(D)`, leave every callee-private entity at its default, then run the synthetic assignments `p1 := a1`, ..., `pn := an` through the analysis's own `Transfer`, reading each `ai` in `D`. `E` is what the interprocedural engine hands to the callee run, and it is the key for a value-context method. The call site id is the key for a call string.
3. **Callee run.** The callee ends with the return cell assigned (below). Let `X` be the fact at each return, merged.
4. **Epilogue.** Run the synthetic assignment `r := ret(F)` in `X`. Then `After = Frame(D) overlay Shared(X')`, where the result of the assignment is carried over. The callee's private entities (locals, formals, return cell) are dropped here: this is the clean-up. The caller's frame returns untouched, because the callee could not name it.

### Backward analysis (Liveness)

The roles flip.

1. **Split** the fact `D` after the call into `Shared(D)` and `Frame(D)`.
2. **Prologue toward the callee exit.** `X = Shared(D)`; then run the backward transfer of `r := ret(F)`: it kills `r` and makes `ret(F)` live when `r` is live in `D`.
3. **Callee run backward** from `X` to the callee entry fact `N`.
4. **Epilogue toward the caller.** Run the backward transfer of `p1 := a1, ..., pn := an` in `N` (each kills `pi` and makes `ai` live when `pi` is live). Then `Before = (Frame(D) minus r) overlay Shared(N')`. Callee privates are dropped. The frame passes around the call.

Both directions use the same four primitives: split, overlay, synthetic assignment through `Transfer`, and the drop of the callee privates. No analysis writes call code. An analysis that is not entity-keyed implements `FrameOps` itself.

### The return cell

The callee has many `return o` instructions. The runner lowers each to `ret(F) := o`, an ordinary assignment to a per-function pseudo-entity, so every analysis handles a return as it handles an assignment. `ret(F)` is private to `F`. Open point: its representation (section 7).

### Synthetic assignments

The prologue and the epilogue need `pi := ai` and `r := ret(F)` as instructions the analysis can transfer. Call arguments are simple operands (`CallSiteArgs`), so the assignment is a simple copy. The runner builds the instruction values in memory without adding them to the TU. Open point: whether `span/pkg/spir` has a constructor for this (section 7).

### Calls the protocol does not enter

- A callee with no body (declaration only, a library function): the sound stub (havoc the shared entities, unknown result). Known allocators are handled by the analysis (heap objects).
- An indirect call: the set of target functions comes from the type match (points-to value) or, for the interprocedural engine, from its own resolution. Each target is run and the results are met. With no usable target: the stub.
- Variable-argument calls: the fixed parameters are bound; the extra arguments are ignored by the callee side and read by the caller side.

## 6. Recursion and the clean-up of locals

Entities are per function, not per call instance. In a recursive call the caller and the callee have the same private entity ids. The scheme is safe because the callee entry fact `E` is built from `Shared(D)` only: the caller's private values never enter the callee, and `Frame(D)` waits at the call site and comes back unchanged. The callee's private entities begin at their default each time.

One gap: an escaped local of a recursive function is shared by id but is a different memory cell in each instance. The rule: an escaped local of a function in a recursion cycle is a summary location, so only weak updates apply to it. The toolkit marks these (call graph strongly connected components over direct calls; an indirect call counts conservatively). Without this rule a strong update in the callee instance could overwrite the caller's value of the same id.

The same rule makes the clean-up exact: nothing of the callee is left in the caller's fact except what the callee wrote into shared entities.

## 7. Open points to settle in M2 and M3

1. Return cell: a pseudo-entity id. Candidates: the function's own entity id (it is never otherwise a variable cell, but analyses must not test `IsVariable()` on it), or an engine-reserved id range. Pick in M3 after reading `EntityId` packing.
2. Synthetic instructions: a constructor in `span/pkg/spir` (a small accessor, with a test; CONV9 allows it) or an engine-side lightweight statement type. Pick in M3.
3. Aggregate arguments and returns (a struct passed by value): the assignment copies the fields; the toolkit lists the field entities of a record entity.
4. The global initializer function: analyzed once before `main` by the interprocedural engine, with its exit fact as `main`'s shared entry fact. The intra runner treats it as any function.
5. Value path (generics, concrete shapes, boxed): decided by the M2 benchmark, with a bias to concrete types.
6. Cost of `Shared`: a TU with very many escaped locals makes the shared set large. The map is sparse, so only entities with non-default values are touched; measure on `456.hmmer`.
7. The old `Analysis` interface is replaced. The interprocedural files (`run_ipa.go`, `callstrings.go`) are ported to compile and keep their tests (DC11); the next sibling rebuilds them on this protocol.
