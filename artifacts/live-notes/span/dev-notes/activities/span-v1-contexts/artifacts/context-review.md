# Context review

## Scope
- Inputs read: `span/pkg/analysis/callstrings.go`, `run_ipa.go`, `call_protocol.go`, `span/pkg/cmdline/analyze.go`, `run_ipa_test.go`, `analyze_test.go`, `span/test/analyze/waveA_inter.analyze.c`, `docs/analysis-engine.md`, `docs/analysis-quirks.md`.
- Nearby reads for findings: `span/pkg/analysis/runner.go`, `toolkit.go`, `spec.go`, `ipa.go`, `fact_dump.go`, `runner_dump.go`, `analyze.go`, `run_intra.go`, `call_protocol_test.go`, `span/pkg/clients/registry.go`, `livevars.go`, `pointsto.go`, `pointsto_legacy.go`, `reachingdefs.go`, `interval.go`, `botbot.go`, `span/pkg/spir/entitystack.go`, `tu_query.go`.
- Slice: `.dev-notes/activities/span-v1-contexts/artifacts/bg/M1/slice.md` (RD1, DD1, DD4, DC01, DC02).
- This file is the review half of `context-audit-baseline`. Inter smoke result belongs to the baseline job in `artifacts/context-baseline.md`. This file does not claim that smoke passed.
- No product code, tests, docs, Makefile, or activity record edited. No tests run.

## CallString
- path: `span/pkg/analysis/callstrings.go` `CallString`
- today: holds `klimit`, fixed arrays of `spir.FuncId` and `spir.CallSiteId`, length `CALL_STR_ARR_LEN` 4. Comparable, so it is a map key.
- decision: reuse (DD4 reuse target).

- path: `span/pkg/analysis/callstrings.go` `EmptyCallString`
- today: root string. Clamps `k` to 1..4. Arrays stay zero. `RunInterTU` uses this as the entry context.
- decision: reuse.

- path: `span/pkg/analysis/callstrings.go` `CallString.Extend`
- today: writes newest `(caller FuncId, CallSiteId)` at index 0, shifts prior entries, drops the oldest when length would pass `k`. Clamps `k` to 1..4. `RunInterTU.handleCall` calls `Extend(caller.fid, site, opts.K)`.
- decision: reuse. Keep k-limit behavior unless a later test shows it is wrong (DD4).

- path: `span/pkg/analysis/callstrings.go` `CallString.String`
- today: prints `CS(k=%d funcs=%v sites=%v)`. IPA dump uses this text. Lit case `waveA_inter.analyze.c` checks `CS(` on livevars inter.
- decision: reuse.

- path: `span/pkg/analysis/callstrings.go` `CreateCallString`
- today: builds a string from `EntityStack.Peek4`. `Peek4` puts the newest ids at the end of the array (`span/pkg/spir/entitystack.go`). `Extend` puts the newest id at index 0. `RunInterTU` does not call `CreateCallString`.
- decision: leave alone. Spec call-string work uses `EmptyCallString` and `Extend`.

- path: `span/pkg/analysis/callstrings.go` `CallStringsInfo`
- today: leftover holder (`callSiteStack`, `funcCallStack`, `boundaryInfo`). No caller in `span/pkg`.
- decision: leave alone (CONV8). Do not delete.

- path: `span/pkg/analysis/callstrings.go` comments on `klimit`
- today: comments say max 3. Array length and CLI `--k` allow 4.
- decision: leave alone. Comments are not the reuse target.

## RunInterTU
- path: `span/pkg/analysis/run_ipa.go` `IPAOptions` / `DefaultIPAOptions`
- today: `Entry` default `main`, `K` default 2, range 1..4. `RunInterTU` rejects `K` outside that range.
- decision: reuse.

- path: `span/pkg/analysis/run_ipa.go` `RunInterTU`
- today: takes legacy `Analysis`, not `Spec[F]`. Resolves entry with `tu.ResolveEntryFunc`. Seeds root `(entry, EmptyCallString(K))`. Worklist of `ipaKey{fid, cs}`. Runs `IntraPAN` once per context. Caps iterations at 100000.
- decision: reuse the k-limit worklist and entry rules. Gap to fill later: same context scheme on the Spec runner (DC01). Keep `RunInterTU` green until that runner exists (CONV9).

- path: `span/pkg/analysis/run_ipa.go` `ipaEngine.analyzeContext`
- today: `IntraPAN` plus `ipaBoundClient`. Forward summary is exit-block fact. Backward summary is entry-block fact. When the summary changes, requeues callers.
- decision: leave alone as the current inter engine. Gap to fill later: Spec `runFuncWithHandler` per context, not `IntraPAN` (OD25, quirks D1).

- path: `span/pkg/analysis/run_ipa.go` `handleCall`
- today: direct callee with a body extends the call string, Meets the callee boundary with the call-site fact, and applies the callee summary when present. Missing summary, no body, or non-call uses `inner.AnalyzeCallStub`. Indirect targets that are not a function with a body also use the stub.
- decision: reuse the k-limit entry rule and the sound-stub fallback. Gap to fill later: bind, overlay, and intended call exit on the Spec runner instead of copying a whole `lattice.Pair`.

- path: `span/pkg/analysis/run_ipa.go` `makeCalleeBoundary`
- today: clones the call-site IN (forward) or OUT (backward) as the callee seed. Does not bind formals.
- decision: gap to fill later. Spec protocol binds formals with `LowerCall` and `BindSynthetics`.

- path: `span/pkg/analysis/run_ipa.go` `applySummary`
- today: copies the callee summary lattice onto the caller call fact. No shared/private split, no overlay, no drop of callee locals.
- decision: gap to fill later. Spec path uses `ProtocolForward` / `ProtocolBackward` after the intended call exit.

- path: `span/pkg/analysis/run_ipa.go` `IPAResult` / dump keys
- today: one dump entry per analyzed `(function, call string)`, sorted by function name then `CallString.String`.
- decision: reuse the dump key shape for call-string dumps.

- path: `span/pkg/analysis/fact_dump.go` `IntraTUResultFromIPA` / `WriteFactDump`
- today: any non-empty `CallString` sets dump `mode: inter` and prints `## function <name> CS(...)`.
- decision: reuse for the current inter CLI dump.

- path: `span/pkg/analysis/ipa.go` `InterPA` / `InterPACtx`
- today: unused interface beside `RunInterTU`.
- decision: leave alone (CONV8).

- path: `span/pkg/analysis/run_ipa_test.go` `TestRunInterTU_LiveVarsAndPointsTo`
- today: runs `RunInterTU` on `spir.NewSmokeAnalyzeTU` for `livevars` and `pointsto`. Checks non-empty contexts, dump `mode: inter`, and `## function f:main`. Does not check call-string contents or k-drop.
- decision: reuse as a smoke unit. Gap to fill later: unit tests of `Extend` k-drop and Spec-runner inter facts (CONV2).

## Inter path of span analyze
- path: `span/pkg/cmdline/analyze.go` flags
- today: `--mode` is `intra` or `inter`. `--k` is 1..4, default 2. `--entry` default `main`. No `--context` flag.
- decision: reuse `--mode=inter`, `--k`, and `--entry`. Gap to fill later: `--context=callstring|value`, default `callstring` (DC02).

- path: `span/pkg/cmdline/analyze.go` `AnalyzeConfig.Run` intra branch
- today: `--mode=intra` tries `clients.NewRunner` first and dumps with `WriteRunnerFactDump`.
- decision: leave alone.

- path: `span/pkg/cmdline/analyze.go` `AnalyzeConfig.Run` inter branch
- today: skips `NewRunner`. Calls `clients.NewAnalysis`, then `RunInterTU`, then `IntraTUResultFromIPA` and `WriteFactDump`.
- decision: reuse as the current inter command. Gap to fill later: Spec runner inter path for the four analyses, still selected by `--mode=inter` (DC01, DC02).

- path: `span/pkg/clients/registry.go` `NewAnalysis`
- today: builds legacy adapters for `botbot`, `botbot-bwd`, `livevars`, `pointsto`. `reachingdefs` and `interval` return `analysis %q is not implemented yet`.
- decision: reuse the current names and errors. Gap to fill later: inter for `reachingdefs` and `interval` through Spec, not a new legacy adapter (L3).

- path: `span/pkg/cmdline/analyze_test.go`
- today: defaults pin `Mode=intra`, `KLimit=2`. Flag parse accepts `--mode=inter --k=3`. SPIR smoke runs `botbot --mode=inter --k=1` and checks `mode: inter`. Invalid `--k` is 0 or 5. `--entry=f:nope` is an error. No `--context` test. No `reachingdefs` or `interval` inter case.
- decision: reuse existing flag and botbot inter checks. Gap to fill later: `--context`, Spec inter dumps, and inter for reaching definitions and interval.

- path: `span/test/analyze/waveA_inter.analyze.c`
- today: lit case runs `livevars` and `pointsto` with `--mode=inter --entry=main --k=2`. FileCheck prefixes `LV` and `PT` expect `analysis:`, `mode: inter`, `## function f:main`. Livevars also expects `CS(`. This job did not run the case.
- decision: reuse as the current inter smoke. Smoke result is recorded by the baseline job in `artifacts/context-baseline.md`. This review does not claim that smoke passed.

- path: `docs/analysis-engine.md` driver table
- today: intra is Spec Runner; inter is legacy Analysis for `botbot`, `botbot-bwd`, `livevars`, `pointsto`; `reachingdefs` and `interval` inter is "not wired (error)".
- decision: leave alone until the driver milestone updates the table.

- path: `docs/analysis-quirks.md` N1, L3, D2
- today: records Spec vs legacy split, inter failure for Spec-only clients, and `--k` 1..4 with `--entry`.
- decision: leave alone until later milestones change the path.

- path: `span/pkg/analysis/runner_dump.go` `WriteRunnerFactDump`
- today: always writes `mode: intra`. Function headers have no call-string text. `RunnerFuncResult` has no context key.
- decision: gap to fill later. Spec inter dumps need `mode: inter` and a context key.

## Spec call protocol
- path: `span/pkg/analysis/runner.go` `RunSpecTU` / `runFunc`
- today: installs `SoundStub` as the only production call handler. Does not call `ProtocolForward`, `ProtocolBackward`, `BuildCalleeEntryForward`, or `BuildCalleeExitBackward`.
- decision: reuse the intra stub. Gap to fill later: a Spec inter runner that enters a callee on a direct call with a body (DC01).

- path: `span/pkg/analysis/call_protocol.go` `SoundStub` / `HavocShared` / `UnknownCallResult`
- today: havocs shared entities through an optional `HavocSharedEntities` hook, then marks the call result unknown through `UnknownResult`. Without a Toolkit, falls back to `spec.Transfer`.
- decision: reuse. Indirect calls and callees with no body stay on this stub (slice Current Design).

- path: `span/pkg/analysis/toolkit.go` `BuildToolkit` / `LowerCall` / `LowerReturn` / `ReturnCell`
- today: computes escaped, shared, and recursion summary locals. `LowerCall` builds `formal := actual` binds and `result := ret(callee)` when the call has a result. `LowerReturn` rewrites `return o` to `ret(F) := o`. `ReturnCell` is the function entity id.
- decision: reuse `BuildToolkit`, arg lowering, and the sound-stub sets. Gap to fill later: intended call exit keeps each return-site fact and Meets `result := operand` without `ret(F)` (DC01). Keep `LowerReturn` until that exit lands.

- path: `span/pkg/analysis/call_protocol.go` `BindSynthetics` / `BuildCalleeEntryForward` / `ProtocolForward` / `BuildCalleeExitBackward` / `ProtocolBackward`
- today: split shared and private, bind with `Transfer`, overlay callee shared state, carry `ret(F)`, drop the return cell. Protocol without `FrameOps` falls back to `SoundStub`.
- decision: reuse split, bind, overlay, and drop helpers. Gap to fill later: replace the `ret(F)` handoff with the intended call exit (DC01). Do not ship the return-cell epilogue as the context handoff.

- path: `span/pkg/analysis/spec.go` `FrameOps`
- today: `SplitShared` and `Overlay` only. Protocol uses extra type assertions for `DropEntity`, `InjectEntity`, and `KeepSharedAnd`.
- decision: reuse the current lookup pattern.

- path: `span/pkg/clients/livevars.go`, `reachingdefs.go`, `interval.go`, `pointsto.go` FrameOps hooks
- today: all four Spec types implement `SplitShared`, `Overlay`, `DropEntity`, `InjectEntity`, `KeepSharedAnd`, `HavocSharedEntities`, `UnknownResult`.
- decision: reuse. Extend these clients; do not add a parallel fact type (CONV6).

- path: `span/pkg/clients/botbot.go` Spec
- today: `ForwardBotBotSpec` has no `FrameOps`. Protocol on that Spec would take the `SoundStub` fallback.
- decision: leave alone for the four-analysis scope. Botbot inter stays on the legacy adapter until a later choice.

- path: `span/pkg/analysis/call_protocol.go` `ContextInsensitiveRun`
- today: test-only driver. One entry and one exit fact per function. Meets callee boundaries. Uses the protocol handler. Recursion iterates to a fixed point (max 64 rounds). Not called by `span analyze`.
- decision: leave alone as a protocol test driver. Gap to fill later: production Spec inter runner with call-string or value-context keys. Do not treat this driver as call-string IPA.

- path: `span/pkg/analysis/call_protocol_test.go`
- today: covers forward overlay and return-cell bind, backward live binds, recursion safety, and `ContextInsensitiveRun` on hand SPIR.
- decision: reuse as protocol coverage. Gap to fill later: tests of the intended call exit and of context keys.

- path: `span/pkg/analysis/runner.go` `transferBlock` / `FactAt`
- today: lowers every `return o` through `LowerReturn` before `Transfer`, including intra. `FactAt` replays `Transfer` and skips the call handler.
- decision: leave alone for intra dumps. Gap to fill later: inter exit must keep return-site facts instead of a return cell (DC01).

- path: `span/pkg/clients/reachingdefs.go` `ReachDefsSpec.Transfer`
- today: simple assigns skip a LHS that is not `IsVariable()`. `ret(F)` is a function id, so `return o` does not install a def on the return cell. A later `r := ret(F)` copies the default empty def set.
- decision: gap to fill later as part of the intended call exit. While `ret(F)` remains, a Transfer that requires `IsVariable()` will not carry the return.

- path: `span/pkg/clients/interval.go` `IntervalSpec.Transfer` / `isIntVar`
- today: `isIntVar` requires `IsVariable()` and an integer kind. `ret(F) := o` is a no-op. `r := ret(F)` reads unknown.
- decision: gap to fill later with the intended call exit. Interval inter cannot reuse the return cell as a handoff.

- path: `span/pkg/clients/livevars.go` Spec Boundary and Transfer
- today: includes `ReturnCell(fn)`, marks it live at exit, and `useEntity` accepts function ids. Ready for return-cell binds. Intra CLI still uses `SoundStub` for calls.
- decision: reuse the client. Gap to fill later: livevars inter on the Spec runner with the intended exit, not the legacy adapter.

- path: `span/pkg/clients/pointsto.go` Spec vs `pointsto_legacy.go`
- today: intra uses `PointsToSpec` and `NewPointsToRunner`. Inter uses `NewPointsToAn`. Legacy `AnalyzeCallStub` copies IN to OUT and sets an empty pointee set on the call result. It does not apply Spec overlay.
- decision: reuse `PointsToSpec` FrameOps for the later Spec inter path. Leave the legacy adapter in place until the user approves retirement (CONV8, CONV9).

## What call strings already do
- Key: recent sequence of `(caller FuncId, CallSiteId)`, cut at `k` (`EmptyCallString`, `Extend`).
- Entry context: empty string of length `k`. Default `k` is 2. CLI and `RunInterTU` accept `k` in 1..4.
- Contexts: one legacy `IntraPAN` run per `(function, call string)` reachable from the entry through direct calls with bodies.
- Merge: same call string Meets callee boundaries. When the string is already length `k`, `Extend` drops the oldest site, so later sites of that length share a key.
- Recursion: the string grows until `k`, then contexts collapse. Toolkit `InRecursionCycle` and `IsSummaryLocal` exist for Spec clients; `RunInterTU` does not read them.
- Indirect call, unknown callee, or callee with no body: client `AnalyzeCallStub`. Livevars adapter uses `SoundStub`. Points-to legacy stub does not havoc the shared map.
- Dump: `CS(...)` text and `mode: inter` on the legacy fact dump.
- CLI: `span analyze --mode=inter --k --entry` drives this path for adapters that `NewAnalysis` can build.
- Tests on disk: unit smoke in `run_ipa_test.go`; CLI botbot inter smoke in `analyze_test.go`; lit smoke in `waveA_inter.analyze.c`. This job did not execute them.

## What call strings do not do
- Spec runner: `RunSpecTU` analyzes each function alone with `SoundStub`. Facts are not keyed by call string. No Spec inter worklist. `WriteRunnerFactDump` cannot print inter mode or a context key.
- Reaching definitions: Spec Runner and FrameOps exist. `NewAnalysis("reachingdefs")` fails, so `--mode=inter` fails (L3). Call-string IPA never runs this client. Return-cell Transfer skips `ret(F)`.
- Interval: same inter wiring gap as reaching definitions. `isIntVar` skips the return cell. Widening stays intra-only.
- Value contexts: no value-context type, no entry-fact key, no reuse of equal value contexts across call sites, no value-context call stack, no recursion-summary cutover when the callee is already on that stack, no `--context=value`.
- Intended call exit: not used by `RunInterTU` or `RunSpecTU`. Shipped protocol still uses `ret(F)`.
- Production Spec inter: `ContextInsensitiveRun` is test-only and context-insensitive.

## Gaps to fill later (not this job)
- Spec inter runner for call strings, then value contexts, on livevars, reachingdefs, interval, and pointsto.
- Intended call exit without `ret(F)`.
- `--context` on the existing inter command.
- Spec inter dumps.
- Reaching-definitions and interval inter paths.
- Unit and lit tests of k-drop, Spec inter facts, and the intended exit.
- Do not implement those gaps in this audit.

## Decisions by required area
- CallString: reuse `CallString`, `EmptyCallString`, `Extend`, `String`. Leave `CreateCallString`, `CallStringsInfo`, and stale k-limit comments.
- RunInterTU: reuse k-limit IPA, entry rules, stub fallback, and current dump keys. Gap to fill later: Spec runner inter with protocol and intended exit. Leave unused `InterPA` and `IPA` engine internals that Spec work will not extend.
- Inter path of `span analyze`: reuse `--mode=inter`, `--k`, `--entry`, and the current `NewAnalysis` + `RunInterTU` command. Gap to fill later: `--context`, Spec inter, and inter for reachingdefs and interval. Leave intra `NewRunner` path and current docs until a later milestone.
- Spec call protocol: reuse `SoundStub`, Toolkit, FrameOps on the four Spec clients, and split/bind/overlay helpers. Gap to fill later: wire a Spec inter handler and replace the `ret(F)` handoff. Leave `ContextInsensitiveRun` as test-only.

## Smoke
- Inter smoke files exist: `span/test/analyze/waveA_inter.analyze.c` and the botbot inter case in `span/pkg/cmdline/analyze_test.go`.
- This job did not run those cases and did not read `artifacts/context-baseline.md`.
- The baseline job records whether the current inter smoke still runs, or the failure, in `artifacts/context-baseline.md`.
- This review does not claim that smoke passed.
