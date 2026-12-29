# IR review (M1 audit)

Scope: `span/pkg/spir`, `span/pkg/idgen`, `span/pkg/cmdline` (dump.go, load.go, link.go, app.go), `slang/src` (read only, for what it emits). Product code unchanged. Line refs are to the tree at audit time.
Marks: `check` = read from code, not run; M2/M3 must pin it with a test before relying on it. `additive: yes` = no wire change (comment, new optional field, `reserved`, new enum); `no` = needs a user decision (DC03).

## Proto findings

Format: location, finding, proposed decision, `additive`.

- P1. `BitTU` (spir.proto:386-397) and line 1 comment `// Version = 0.0.1`.
  - Finding: version exists only as a comment; no field; no loader check.
  - Decision: add `optional string proto_version = 8;` ("MAJOR.MINOR.PATCH"). Go writer sets it (serialize.go:20); loader rejects a higher major with a clear message; absent means `0.0.1` (DD2). `slang` is not changed to set it (CONV9); it regenerates only via `make gen-proto`.
  - additive: yes.
- P2. `BitTU.origin` (spir.proto:389) and id-space ambiguity.
  - Finding: `origin` is free text used as a discriminator by exact match (`origin == "SPAN IR"`, spir.io.go:81). Comment says `"SPAN IR (MEM)"`; the constant is `OriginSpanIR = "SPAN IR"` (consts.go:12). `slang` writes `"Clang AST " + clang version` (main.cpp:474). Any other string is treated as a slang id space.
  - Finding: two id spaces share `uint64` fields: slang ids are Clang AST pointer values (`(uint64_t)decl`, genir.cpp:709..) or a counter `nextUniqueId()` (main.h:622: labels, tmps, types); packed ids are 30-bit `EntityId` values. Slang ids differ between runs.
  - Decision: fix the comment. Add `enum IdSpace { ID_SPACE_UNSPECIFIED = 0; ID_SPACE_SOURCE = 1; ID_SPACE_PACKED = 2; }` and `optional IdSpace id_space = 9;`. Loader uses it when present, else falls back to `origin`. Document special wire ids: 0 (nil, and type INT32), 1 (global init, source space only).
  - additive: yes.
- P3. `BitEntity` (spir.proto:329-333) and `BitSrcLoc` (320-326).
  - Finding: neither is a field of any message. `BitEntity` is a C++ helper type used widely by `slang` (main.h:499..926); no Go use. `BitSrcLoc` is only named in a macro (util.h:32); no Go use.
  - Decision: keep both; mark `// front-end helper, never on the wire`. Removing `BitEntity` breaks `slang` (non-additive).
  - additive: yes (comment). Removal: no.
- P4. `BitFunc.is_variadic` (spir.proto:374) vs `BitDataType.variadic` (264).
  - Finding: same fact twice. `slang` sets both (main.cpp:765, one `set_variadic`). Loader: `is_variadic` can only turn `varArgs` on (spir.io.go:783-785), never off. `is_variadic` is a plain `bool` (cannot tell absent from false). Serializer writes both (serialize.go:282-296, 452). Nothing checks they agree.
  - Decision: keep both (wire frozen); comment: `BitDataType.variadic` of the function type is authoritative, `is_variadic` is a copy. Verifier rule F-variadic.
  - additive: yes (comment).
- P5. `BitDataType.fopIds` comment (spir.proto:266-270): "Use hyphen '-' for anonymous fields or parameters".
  - Finding: the field is `repeated uint64`; a hyphen cannot be encoded. Go uses id 0 implicitly (`FopTypeEids` 0 = INT32 too).
  - Decision: comment says "id 0 means anonymous". Printer/assembler treat 0 as anonymous.
  - additive: yes.
- P6. `BitDataType.typeId` comment (spir.proto:238): "present in BitTU.entityInfo map".
  - Finding: types live in `dataTypes`, not `entityInfo`. Field number 3 is unused in `BitDataType` (fields 1,2,4..15).
  - Decision: fix comment; add `reserved 3;`.
  - additive: yes.
- P7. Id 0 has two meanings.
  - Finding: `K_EK.ENIL` = "entity id not present" (spir.proto:39) and `BitDataType` typeId 0 = reserved INT32 (spir.proto:236). Go also maps an absent or 0 `subTypeEid`, an absent `FopTypeEids[i]`, and an absent function return type to INT32 (spir.io.go:342-345, 396-399, 484-486). In memory: `qualTypes[NIL_ID] = Int32QT`.
  - Decision: document; verifier rule T-nil. Do not change wire (a new reserved id is non-additive).
  - additive: yes (comment). Change of meaning: no.
- P8. Field presence in proto3.
  - Finding: non-`optional` scalars cannot tell absent from zero: `BitEntityInfo.eid/ekind/vkind`, `BitDataType.vkind/typeId`, `BitFunc.fid/fname/typeEid/is_variadic`. `vkind = 0` is TNIL = TVOID. `BitFunc.typeEid = 0` is read as "INT32 type" by the loader but validated as an error (validate_load.go:255-262) except for global init.
  - Decision: comment each zero meaning; rely on verifier rules; do not change types.
  - additive: yes (comment).
- P9. Map and list order.
  - Finding: `namesToIds`, `dataTypes`, `entityInfo` are proto3 maps; `WriteSpirProto` uses `proto.Marshal` without `Deterministic` (spir.io.go:51-70), so equal TUs can give different bytes. Load iterates the maps in Go random order and allocates internal ids in that order for slang input (spir.io.go:264-286): internal ids differ between loads of one file. `functions` order is kept on load but the serializer re-sorts by fid, global init first (serialize.go:108-121).
  - Decision: use `proto.MarshalOptions{Deterministic: true}`; sort wire ids before allocation in the loader (M2). Comment: map order is not significant; `functions` order is not significant except the last duplicate wins.
  - additive: yes (no wire change).
- P10. Duplicate `BitFunc` entries.
  - Finding: `slang` may emit a function twice (declaration pass, then body). Loader is last-wins by fid (validate_load.go:231-244 comment).
  - Decision: document "last wins" in the proto; verifier warning, not error. Forbidding it is non-additive.
  - additive: yes (comment).
- P11. Units of `BitDataType.len` and `align` (spir.proto:246-249).
  - Finding: comment says `align` is "number of bytes". `slang` writes Clang `getTypeInfo().Width` and `.Align`, both in bits (main.cpp:5375-5376), and casts `Align` to `uint8_t`, so 256 wraps to 0. Go reads `align` into `VTAlign uint8` (spir.io.go:460: silent truncation). `types.go:11` says `VTSize` is bits, but `NewBasicVT` stores bytes (`SizeInBytes`, types.go:130-136). Slang-loaded types and Go-built types use different units.
  - Decision: document `len` and `align` as bits; M2 decides whether Go constructors switch to bits (no wire change). Widen `VTAlign` in Go (no wire change). Slang truncation stays (CONV9), recorded.
  - additive: yes (comment, Go-side).
- P12. `BitEntityInfo.parentEid` for globals (spir.proto:299-306).
  - Finding: comment says "global-init function id (1)". `slang` sets 1 (main.cpp:913). Go keeps the wire 1 as raw `EntityId(1)` (TU.go:427-429), which is not the packed id of the global-init function. `TU.GlobalVars()` and `VarsInFunc` test `parentId == NIL_ID` (TU.go:371-373, tu_query.go:209), so they find no globals in a slang-loaded TU `check`. Livevars uses `GlobalVars()` (clients/livevars.go:121,200).
  - Decision: document that source-space id 1 means global init; map it to `tu.globalInit` on load (M2), and fix the `GlobalVars` filter. Wire unchanged.
  - additive: yes.
- P13. Instruction operand shapes are undocumented.
  - Finding: the assembler needs these rules; they live only in Go and `slang`: `IRETURN` expr1 = XVAL(value) or none; `ILABEL`/`IGOTO` expr1 = XVAL(label); `ICOND` expr1 = XVAL(cond), expr2 = XVAL(oprnd1 = true label, oprnd2 = false label) (main.cpp:6137); `ICALL` expr1 = XCALL; `IASGN_*` expr1 = lhs, expr2 = rhs for all four assignment kinds. The wire `ikind` among the four assignment kinds is ignored and recomputed from operand shape (spir.io.go:826-835). `XCALL`: oprnd1 = callee, `oprnds` = arguments. `BitExpr.oprnds` comment mentions "array subscript" (spir.proto:351), which is `XARR_INDX` oprnd2.
  - Decision: add a shape table to the proto comments.
  - additive: yes (comment).
- P14. Unsupported or dropped instruction kinds.
  - Finding: `IUSE_KILL`, `IUSE`, `IASGN_SELF`, `INIL` load as `NopI()` (spir.io.go:808-845, fall-through); `ISELECT` and `IASGN_PHI` panic. The serializer writes `IUSE`/`IASGN_SELF` through a default branch (serialize.go:495-505). `slang` never emits any of them. `EINSN1`, `EINSN2`, `ESCOPE`, `EOTHER` are unused in Go and `slang`; `EVAR_LOCL_SSA`/`EVAR_LOCL_OTHER`/`ELIT_NUM_IMM` come only from Go.
  - Decision: comment each as "reserved, not produced by slang"; loader returns an error for them (M2). `deprecated` markers on enum values are additive; removal is not.
  - additive: yes (comment/deprecation).
- P15. Source locations.
  - Finding: `loc_line`/`loc_col` exist on entity, type, expr, operands, insn; there is no file field. Go reads none of them (no `LocLine`/`GetLoc*` use outside generated code); `TU.srcLocations`, `srcFilesInfo`, `insnInfo` are never filled on load. In a linked or `-xtu` TU a line without a file is ambiguous.
  - Decision: keep ignored in v1. Candidate additive field `optional uint32 loc_file` (index into a new `repeated string src_files = 10` on `BitTU`); defer; ask the user only if text form must show locations.
  - additive: yes.
- P16. `BitEntityInfo.anonymous`, `member_access`; `BitDataType.attributes`, `anonymous`, `loc_*`.
  - Finding: Go never reads them (no references). `member_access` marks dot-chain variables (spir.proto:283-296); slang sets it once. They are lost on the first serialize.
  - Decision: keep on the wire; M2 carries `member_access` and `anonymous` in `ValueInfo`/types (lossless round trip for the text form) or documents the loss.
  - additive: yes.
- P17. `lowVal`/`highVal`/`strVal` (spir.proto:311-313).
  - Finding: float literals are stored as a 64-bit pattern (`double_to_u64`, main.cpp:4103); signed ints as the unsigned 64-bit bit pattern; `highVal` is never emitted by `slang`; `strVal` means entity name for entities and value for `ELIT_STR`. None of this is in the comment. Literals have no name on the wire except via `strVal`.
  - Decision: document encoding per vkind.
  - additive: yes (comment).
- P18. Qualifiers.
  - Finding: `K_QK` says "must fit in 16 bits" but `BitEntityInfo.qtype` is `uint32`; Go does not mask or check (spir.io.go:352, 781). Literals' qualifiers are not written by the serializer (serialize.go:347-378) `check`. `BitFunc` has no qualifiers; function `qtype` (QNO_DEF, QGLBL_STATIC) lives only in the function's `EntityInfo` (serialize.go:437-441).
  - Decision: comment: `qtype < 65536`; verifier rule T-qbits; note that every `BitFunc` needs an `EntityInfo`.
  - additive: yes.
- P19. Global-init function identification.
  - Finding: no field names it. Source space: `fid == 1`. Packed space: the name `"f:00_glbl_init:optional,comma,separated,flags"` (consts.go:5).
  - Decision: add `optional uint64 global_init_fid = 10;` (writer sets; loader prefers it). Keep the name rule as fallback.
  - additive: yes.
- P20. Typos and small comment errors.
  - `varibles` (spir.proto:44); `K_EK` header "4 bit values" means "kinds below 16, fit a 29-bit operand" (say so); `EINSN0/1/2` all say "An instruction" (only `EINSN0` is used); `K_IK.IASGN_SELF` "x = TOP" text; `BitFunc` comment "id 1" only holds for slang.
  - additive: yes.
- P21. Non-additive candidates (user decision needed; recommended answer: no change in v1).
  - Make `BitDataType.vkind` and `BitFunc.is_variadic` `optional`. Wire-compatible in practice for proto3 `optional` but changes generated code in Go, C++, and Python; skip.
  - Remove `BitEntity`/`BitSrcLoc`: breaks `slang` (BitEntity). Skip.
  - Give INT32 a real id instead of 0: changes every file. Skip.
  - Forbid duplicate `BitFunc.fid`: changes `slang` output. Skip.
  - non-additive: all four.

## Packed layout and limits

Common facts: all ids are allocated by `IDGenerator.AllocateID(prefix16, seqBits)` (idgen.go:144) from one per-TU `idGen` (TU.go:169). The id is `prefix << seqBits | seq`. Sequence 0 is never allocated (pool starts at 1). On exhaustion `AllocateID` returns 0 (idgen.go:154-157, 172-174); `seqBits` outside 17..31 or a prefix that does not fit panics (idgen.go:114-126).

| Field | Width | Max | Packed at | Overflow today |
|---|---|---|---|---|
| `EntityId` whole | 30 bits (bits 30-31 zero) | `0x3FFFFFFF` | entityid.go:47-48 (`EIdMask32`) | no check at build; `TrueId()` masks; span-origin load rejects only values above `MaxUint32` (spir.io.go:171) and does not check bits 30-31 |
| entity kind | 5 bits (25-29) | 31 | entityid.go:204-211 `GenKindPrefix16`, then shifted in idgen.go:80 | wire kind 32..127: silent corruption (spills into bits 30-31); 128 or negative: panic idgen.go:116-121 |
| sub-kind (vkind) | 5 bits (20-24) | 31 | entityid.go:204-211 (`uint16(eSubKind)` ORed); callers cast `uint8(vkind)` (TU.go:267, spir.io.go:299) | wire vkind above 31: silent corruption of the kind bits |
| sequence, kinds with sub-kind | 20 bits | 1,048,575 per (kind, sub-kind) | idgen.go:144-178 | returns 0; callers ignore it (list below) |
| sequence, kinds without sub-kind (`ELABEL`, `EBB`, `ECFG`, `ESCOPE`, `ETU`, `ESRC_FILE`) | 25 bits | 33,554,431 per kind | idgen.go:144-178 (`SeqIdBitLen` entityid.go:241) | returns 0; callers ignore it |
| `ELIT_NUM_IMM` value | 20 bits (the "sequence" is the value) | unsigned 1,048,575; signed -524,288..524,287 | TU.go:279-286 `NewConst` (via `GenImmediate20`, entityid.go:196); spir.io.go:670-674 load | no wrap: a value that does not fit becomes `ELIT_NUM` (allocated). Policy differs: `NewConst` = unsigned integers only (no negatives, no floats); load = signed range for `TINT8..TINT64`, unsigned for every other basic kind including bool, floats, `TN_BITS` |
| `Expr` operand 1 | 29 bits (0-28) | `0x1FFFFFFF` | expressions.go:58-62 `placeExprOpr1` | silent mask: an operand of kind 16 or higher (`EINSN*`, `EBB`, `ECFG`, `ESCOPE`, `ETU`, `ESRC_FILE`) loses bit 29 and decodes as kind minus 16 |
| `Expr` kind | 5 bits (29-33) | 31 | expressions.go:69 `placeXK` | no mask; a wire xkind above 31 or negative ORs into other fields (checked only by `--check`, validate_load.go:320) |
| `Expr` operand 2 | 29 bits (34-62) | `0x1FFFFFFF` | expressions.go:63-66 `placeExprOpr2` | silent mask, as operand 1 |
| `Expr` top bit | 1 bit (63) | 1 | expressions.go:199-205 `SetTopBit` | none; no caller in the repo |
| `CallSiteId` | 29-bit operand field; values from `AllocateID(1, 25)` (TU.go:232): 33,554,433..67,108,863 | 33,554,431 sites per TU | expressions.go:73 `placeCallSiteId`; spir.io.go:853 | exhaustion gives 0: every later call shares site 0 and its arguments append to `callSites[0]` silently |
| `Insn` first-half operand | 29 bits (0-28) | `0x1FFFFFFF` | instructions.go:152,202..,326,329 (`& FirstHalfExprMask64`) | silent mask (same loss as `Expr`) |
| `Insn` 2-bit field | 2 bits (30-31); bit 29 unused | 3 | instructions.go:299-310 | masked; comment says "bits 30..29" (wrong); no caller |
| `Insn` id | 30 bits (32-61): sequence 20 (32-51), `IK` 5 (52-56), `EK` 5 (57-61, always `EINSN0`) | 1,048,575 per instruction kind per TU | util.go:453-473 `AllocateInsnId` via tu_query.go:151 `finalizeCFG` | exhaustion returns 0 and `SetInsnId(0)` clears the whole first half, so the instruction becomes `INIL` (instructions.go:119-121) |
| `InsnKind` | 5 bits | 31 (defined up to 16) | instructions.go:20-27 | wire ikind unknown: loader falls to `NopI()` |
| `BasicBlockId`, `CFGId`, `LabelId`, `FileId`, `ScopeId` | 25-bit sequence | 33,554,431 | graph.go:244 / 223, TU.go:228, 244, 386 | returns 0 silently (`ScopeId` never allocated) |
| basic block size | count | `MaxBBInsnCount` = 64 | graph.go:40, 70; util.go:130-135 | `NewBasicBlock` panics above 64; `ConstructCFG` splits; `insnBitMap uint64` (graph.go:51) unused |
| `K_QK` qualifiers | 16 bits by comment | 65,535 | not packed; wire `uint32` | no check; high bits kept as is |
| `VTAlign` | `uint8` | 255 | types.go:12; spir.io.go:460 | silent truncation (also `slang` casts to `uint8_t`) |
| `VTSize`, `len`, `line`, `col` | `uint32` | 4,294,967,295 | types.go:11 | wire is `uint32`; no overflow |
| `lowVal` + `highVal` | 128 bits | 2^128-1 | TU.go:19-21 | `NewConst` takes `uint64` only |
| idgen pool id | prefix 16 bits + 5-bit length | length 17..31 | idgen.go:55-125 | panic on bad length or prefix |
| idgen globals `GetNextIdA/B/C` | `uint32` | `MaxUint32 - 1` | idgen.go:11-34 | panic; package globals, not thread safe; no product caller |

Allocation of one prefix is sparse-unfriendly: `ReserveIDs` on a span-origin load walks the free list from the pool head for each id (idgen.go:279-314), so many scattered reservations in one prefix cost O(n^2) `check` (immediate literals share one prefix per vkind). The M1 baseline should show it.

Places that must return an error in M2 (today: silent value, zero id, or panic):
- `idgen.AllocateID` (return 0) and `validateAndEncodePoolId` (panic); `FreeID`/`ReserveID` already return bool.
- `TU.NewVar` (TU.go:264), `NewConst` (277), `NewFunction` (304), `GetUniqueLabelId` (227), `NewCallSiteId` (231), `GetUniqueBBId` (243), `GetUniqueCFGId` (graph.go:222), `AddSrcFile` (381), `GenerateEntityId` (417; also passes `uint16(eKind)` without the sub-kind shift), `AddInsn` (236; derefs a nil `srcLoc`, and never stores the id into the insn).
- `AllocateInsnId`, `AllocateInsnIdsForGraph` (util.go:453, 481), `Insn.SetInsnId` (instructions.go:119).
- `placeExprOpr1`, `placeExprOpr2`, `placeXK`, `placeCallSiteId`, `placeCallee` and the public builders `ValX`, `ValX2`, `UnaryX`, `BinX`, `CallX`; `ReplaceWithPointee` (panics).
- Insn builders `ReturnI`, `AssignI`, `LabelI`, `GotoI`, `IfI`, `CallI`, `UseI`, `SelfAssignI`, `PhiI`, `SetFirstHalfOprnd`, `SetFirstHalfExpr`: assertions are no-ops in a `release` build (`internal/util/errs`), then silent mask.
- `GenKindPrefix16`, `GenKindPrefix32` (kind and sub-kind range).
- `NewConst` immediate policy (one policy for load and `NewConst`; signed and float handling).
- Loader: `CreateInternalEntityIdFromBitEntityInfo` / `FromBitDataType` (spir.io.go:290-310), `CreateExprFromBitExpr` (call-site allocation, operand range), `CreateLiteralFromBitEntityInfo` (imm id), `populateSpanOriginEntityIds` (bits 30-31, kind, sub-kind, sequence range, imm shape), `GetInternalEntityId` (panics on unknown eid, TU.go:430), `CreateInsnFromBitInsn` (panics on `ISELECT`/`IASGN_PHI`, drops others), `NewBasicVT` (panics for `TN_BITS`, `TN_UBITS`, `TFLOAT80`; reachable from `CreateQualTypeFromVkindOnly`, spir.io.go:597-602), `NewBasicBlock`.
- Serializer already errors on `AllocateID == 0` in `ensureTypeEid` and `findMemberEntity` (serialize.go:205-209, 332-334); other paths do not.

## API gaps

TU fields reachable only through unexported access (no exported accessor, or only a panicking or partial one): `tuId`, `tuName`, `tuAbspath`, `origin` (no getters or setters), `mergedTUs`, `parentTU`, `qualTypes`, `variables`, `literals`, `labels`, `callSites` (only `CallSiteArgs(site)`), `namesToId` (only `GetEntityId`, which panics), `idsToName` (only `NameOfEntityId`), `entityInfo`, `insnInfo`, `srcFilesInfo`, `srcLocations`, `entityIdMap` (only `GetInternalEntityId`, which panics), `idGen`, `globalVars`. `Function.insns`, `originTU`, `owningTU`; `ValueInfo` (all fields, no getters); `LiteralInfo` (all fields; only `ValueString`, `IsImmediateInt20`); `PointerVT.pointee`, `ArrayVT.elemVT`, `RecordVT.members/name`, `FunctionVT.*`; `BasicBlock.labels`, `ControlFlowGraph.basicBlocks`.

Verifier (M3):
- Read access to every map above, in sorted-key order (`sortedEntityIds` in equal_tu.go:391 is the only helper and is unexported). `FunctionsSorted` exists (by name).
- Exported accessors: `Function.Insns()`, `ValueInfo` (name, eid, parent, type), `LiteralInfo` (values, type), VT accessors (`Pointee`, `Elem`, `Members`, `ReturnType`, `ParamIds/Types`, `VarArgs`, `CallingConvention`, `RecordName`), TU header getters, label and call-site listings, record-field entities (not stored in any TU map: serializer re-allocates field ids on every call, serialize.go:322-345).
- CFG: `ControlFlowGraph.BasicBlocks()` (only `BBCount` and `BasicBlock(id)`, which scans linearly, graph.go:286-293); `BasicBlock.Insns()`, `Labels()`; label-to-block map.
- Two sources of truth for a body: `Function.insns` (linear) and `Function.body` (CFG). Comment at TU.go:98 ("only populated for debugging") is wrong: `insns` is the source and the serializer reads only it. `EnsureFuncCFG` does not rebuild an existing `*ControlFlowGraph` (tu_query.go:94-107), so an edited body keeps a stale CFG.
- Insn ids and BB ids are not stable: assigned lazily in `finalizeCFG`, not serialized.
- Error-returning constructors (see the M2 list above) so the verifier can also check built, not only loaded, TUs.

Printer and assembler (M4/M5):
- Name rules: variables/functions have names (`namesToId` is a map, so a duplicate name overwrites); literals have no unique name (`ValueString`, so `10:int` and `10:long` collide); types have a name only for records and function types (`idsToName`); anonymous types need synthetic names; labels are per-function names with TU-unique ids (`slang` clears its name map per function, main.h:508).
- Record member declaration order is lost: `RecordVT.members` is a `map[string]QualType` (types.go:70-73; loader spir.io.go:543-552); serializer sorts by name. Anonymous members (name `""` or `-`) collide in the map. A lossless text form needs an ordered member list `check`.
- Alias enum names: `K_VK` uses `allow_alias` (TUCHAR=TUINT8, TCHAR16=TUINT16, TWCHAR/TCHAR32=TUINT32, TFLOAT=TFLOAT32, TDOUBLE=TFLOAT64, TLONG_DOUBLE=TFLOAT80, TVOID=TNIL); `String()` prints one canonical name; the parser must accept all (`K_VK_value`).
- `K_XK.OperatorString` is not injective: `XOR` and `XXOR` both print `^` (expressions.go:253-256; `XOR` is bit OR); `XARR_INDX_ADDROF`, `XSHRA` and others have partial symbols; `Expr.String()` returns `""` for calls. The text form must use kind mnemonics, not symbols.
- `Insn.String()` prints `IGOTO` from the second half (instructions.go:106) while `GotoI` stores the label in the first half (instructions.go:240): wrong output `check`.
- No constructors for: string literals (`ELIT_STR`), non-integer or negative or 128-bit constants, labels with a name (the `labels` map is set only by hand in tests), type entities and `qualTypes` registration, `NewPointerVT/NewArrayVT/NewRecordVT`, call expressions with arguments (`CallX` takes a site id; `callSites` has no writer), record-field entities, function bodies (`fun.insns` is set by hand), global-init instructions, `tu` name/path/origin, member-access and anonymous flags.
- Explicit-id creation (`ReserveID` wrappers) is not exposed; `NewTU()` always makes a global-init function, `NewEmptyTU()` does not.
- `EqualTU` needs identical packed ids (it is not alpha-equivalence): assembler output differs in ids from `slang` input, so M5 needs the planned `equivalent.go`.
- Default log level is `info` and the loader logs per expression and per label at `Info` (spir.io.go:849, 569, 575): a text-form load of a large file is slow unless `--log-level=error`.

Editor (M6):
- Missing: insert/replace/delete instruction, add/remove function, variable, label, type; rename; replace entity everywhere (`rewriteTUEntityRefs` is private in linker.go:756); free ids through `TU` (only raw `idGen.FreeID`); deep copy (`cloneTUViaSerialize` is private); call-site cleanup (remap leaks old `callSites` entries, linker.go:677-731); cache invalidation (`globalVars`, `fun.body`); an operation log or undo.
- `idsToName`/`namesToId` updates are done by hand in `NewVar`/`NewFunction`; no rename path.

Passes (M7):
- Needs: stable function order (have `FunctionsSorted`); use/def helper (`insnEntityOperands` is private and omits call arguments and labels); `TypeOf(eid)` (the variable map is private); rebuild-CFG-after-edit; `GlobalVars()` that works (P12); a TU clone for before/after comparison.
- `Context`, `EntityStack`, `SrcFilesInfo`, `SrcLocEnc` are 0% covered in `span/pkg/spir` (analysis uses `Context`/`EntityStack`).

Viz (M8):
- DOT writer exists: `GenerateDotGraphForCFG(tu, cfg)` (util.go:226) names nodes `n<index>` and labels `BB<index>`, not by id; label list needs `BasicBlock.labels` (same package only); `T`/`F` edge labels come from successor index; "back edge" is `to < from` by array position, not from the CFG (`BackEdge` label constant unused).
- `FormatCallGraph` (callgraph.go:10) mixes graph building and DOT/Markdown writing: split into a `CallEdges(tu)` function and a writer.
- `maybeRenderDot` shells out to `dot` (verify_dump.go:118); keep the soft-fail rule.
- `ConstructCFG` is called again per dump; the dump never uses `EnsureFuncCFG` (no BB ids, no insn ids).

## Verifier rule candidates

Guess column: `yes` = real `slang` output (or `span` output) obeys it per code; `check` = unsure; `no` = known to fail.

Entity (E):
- E1. Every id has bits 30-31 zero. yes.
- E2. Every id has a defined kind (below 24) and sub-kind at most 31. yes.
- E3. `variables` keys have a variable kind; `literals` keys a literal kind; `functions` keys `EFUNC`; `labels` keys `ELABEL`; type-map keys (`qualTypes`, only `isTypeMapKey`) are `EDATA_TYPE`, `EFUNC`, or 0. yes (load also caches types under variable and literal ids, equal_tu.go:99).
- E4. Entity sub-kind equals the vkind of its `QualType`. check (slang temps carry `TNIL` with a separate type, so the id sub-kind is 0).
- E5. `HasProperPrefix` (kind not 0; sub-kind not 0 where a sub-kind exists). check (same temps).
- E6. Sequence is non-zero and at most the kind maximum, except `ELIT_NUM_IMM` (sequence is the value). yes.
- E7. An id appears in one entity map only, except a function id shared with its function type, and id 0 as INT32. check.
- E8. `namesToId[name]` is a known entity and `idsToName` agrees (`nameConsistentWithIdsToName`, linker.go:441). yes after link pruning.
- E9. No two variables share a name. check (slang suffixes duplicates, main.cpp:903).
- E10. `parentId` of a local is a function in `functions`; of a field is a record type; of a member-access chain variable is its chain parent. check.
- E11. `parentId` of a global is the global-init function. no (raw wire 1 today; P12).
- E12. `ELIT_NUM_IMM` id value equals the low 20 bits of `lowVal` and `IsImmediateInt20` holds. yes.
- E13. `ELIT_STR` has `strVal`; numeric literals have none. check.
- E14. Every label name is non-empty. yes (loader substitutes `label_<eid>`).

Type (T):
- T1. Pointer and array types have a non-nil pointee or element. yes (validate_load.go:160-169).
- T2. Record members: names unique, types non-nil. check (anonymous members).
- T3. Function type: return type non-nil, `len(paramIds) == len(paramTypes)`. check (K&R `int f()`).
- T4. Type-map id sub-kind equals `GetKind()` of the VT, except function prototypes (sub-kind is the return kind). check.
- T5. VT class matches vkind (`PointerVT` for pointer kinds, `ArrayVT` for array kinds, `RecordVT` for record kinds, `FunctionVT` for prototypes, `BasicVT` for basic kinds). check (vkind-only fallback builds `BasicVT`/`PointerVT` only).
- T6. Type graph cycles pass through a pointer or a record only. check.
- T7. `qtype` fits 16 bits (P18). yes.
- T8. `DataTypes[0]`, when present, is `TINT32`. yes.
- T9. Basic type size and align use one unit (P11). no (bits from slang, bytes from Go constructors).
- T10. `TN_BITS`, `TN_UBITS`, `TFLOAT80` need a `len`. check.

Instruction (I):
- I1. Instruction kind is one of `INOP`, `IBARRIER`, `ICALL`, `IASGN_SIMPLE/RHS_OP/LHS_OP/CALL`, `ILABEL`, `IGOTO`, `ICOND`, `IRETURN` (load drops or panics on the rest). yes for slang.
- I2. Every operand entity is below `0x20000000` (kind below 16). yes for slang (labels, vars, literals, functions, types).
- I3. `IRETURN` operand is a single `XVAL` (or none). yes.
- I4. Assignments are three-address: at least one side is `XVAL`; `RHS_OP` has a non-call operator on the right; `CALL` has `XCALL` on the right; `LHS_OP` has `XDEREF`, `XARR_INDX`, or `XMEMBER_ACCESS` on the left. check.
- I5. Left side of `SIMPLE`/`RHS_OP`/`CALL` is a variable (not a literal, label, or function). check.
- I6. `ICALL` and the right side of `IASGN_CALL` are `XCALL`. yes.
- I7. `ICOND`: first operand is a variable or literal; second half holds two distinct non-nil labels. check (same true and false label is possible).
- I8. `ILABEL`/`IGOTO` operand has kind `ELABEL`. yes.
- I9. `XCAST` operand 2 is a type id. check.
- I10. `XMEMBER_ACCESS` and `XMEMBER_ADDROF` operand 2 is a field or chain variable. check (proto allows both).
- I11. Binary kinds have both operands; unary kinds have operand 2 nil; `XVAL` has operand 1. check (`XVAL` with two labels is legal in `ICOND`).
- I12. The wire assignment kind equals the kind recomputed from shape. check (loader ignores it).
- I13. After `finalizeCFG`, instruction ids are unique and non-zero. yes unless exhaustion (limits table).

Label (L):
- L1. Every `IGOTO`/`ICOND` target has a name in `labels` and an `ILABEL` in the same function. check.
- L2. Each label is defined by exactly one `ILABEL` (`ConstructCFG` overwrites a repeat silently, util.go:79-86). yes for slang.
- L3. A label is used only inside the function that defines it. yes (`slang` per-function map).
- L4. Every defined label is used. check (warning only).

CFG (G), derived with `ConstructCFG`:
- G1. First block is entry; one exit block (single `nop`, no successors). yes.
- G2. A call or call assignment is the last instruction of its block. yes. Note: the comment says "own block with no other instructions" (util.go:44-45); code only ends the block after the call, so earlier instructions stay in the same block.
- G3. A block ending in `ICOND` has exactly two successors, true first. check: `ConstructCFG` skips the false edge when it targets the same block (util.go:190), and shifts the false successor to index 0 when the true label is missing (mislabels it true).
- G4. A block ending in `IGOTO` has one successor; an unresolved target silently falls to exit (util.go:181-184, 205-209). check.
- G5. Every block is reachable from entry. no (code after `return`; `IsValid` then fails, graph.go:303-312).
- G6. Exit is reachable from every block. no (`while (1)` without break).
- G7. Predecessor and successor lists agree. check (preds rebuilt only if no block has any, tu_query.go:131-149).
- G8. At most 64 instructions per block. yes.
- G9. Labels of a block precede its instructions. yes.

Call (C):
- C1. Call-site id is unique per call expression and non-zero. yes; no after exhaustion or after `remapInsn` (new site, old entry orphaned).
- C2. `callSites` has no unused entry. check (linker leaves orphans).
- C3. A call with no arguments has no `callSites` entry (loader creates one only when `oprnds` is non-nil, spir.io.go:859). yes (so "entry exists" is not a rule).
- C4. Callee is `EFUNC` or a pointer-typed variable. check.
- C5. Argument entities are variables, literals, or function ids (kind below 16). yes.
- C6. Argument count equals parameter count unless variadic or unprototyped. check.
- C7. `IASGN_CALL` left-side vkind matches the callee return kind. check.

Function (F):
- F1. `globalInit` names an existing function with name `K_00_GLBL_INIT_FUNC_NAME`. yes.
- F2. Function id sub-kind equals the return vkind of its type. check.
- F3. `namesToId[fName] == fid`, or the `static::<tu>::` form. yes after link.
- F4. A function with `QNO_DEF` has no instructions; one with instructions has no `QNO_DEF`. check.
- F5. `paramIds` are `EVAR_LOCL_ARG` variables with the function as parent, count equal to `paramTypes`. check (declarations have anonymous or absent parameters).
- F6. Variadic flag: `BitFunc.is_variadic` equals `FunctionVT.variadic`. check (P4).
- F7. Every function has an `EntityInfo` (global init excepted). yes (validate_load.go:211-218).
- F8. Function names are unique and start with `f:`. check.
- F9. Body ends in a return or leads to exit. check.
- F10. `originTU`/`owningTU` are set. yes for load; check for link.

## Old dump inventory

CLI flags (registered in `span/pkg/cmdline/dump.go:68-91`; `addFlags` is called by `load.go:31` for `load` and `link.go:35` for `link`):
- `--verify-report`, `--verify-report-dir`, `--cfg-all`, `--verify-report-inputs` (link only).
- `--dump-funcs`, `--dump-globals`, `--dump-externals`, `--dump-records`, `--dump-locals` (needs `--dump-func`), `--dump-uses` (needs `--dump-func`), `--dump-calls`, `--dump-cfg`, `--dump-global-init`, `--dump-func=<a,b>`, `--dump-dir` (default `.`), `--render`.
- `--dump-txt`: persistent root flag (app.go:96-97, `Common.DumpTUTxt`); used by `load.go:68-70` and `link.go:71-73` (`TU.Dump()`).
- Not old dumps, keep: `analyze --dump-facts`, `--report-dir` (`facts.dump.md`, analysis/fact_dump.go:53-61); `--check` (`ValidateLoadedTU`; load.go:60, link.go:84).
- Naming drift: `prompts/human-verif.md:91` says `--cfg=all`; code is `--cfg-all`.

Go symbols:
- `spir/verify_dump.go`: `DumpOptions` (fields at :15-32), `dumpDirOrDot`, `anyFlatDump`, `TuBasename`, `sanitizeFileStem`, `normalizeFuncFilter`, `funcMatchesFilter`, `writeFile`, `maybeRenderDot`, `WriteFlatDumps`, `WriteFlatDumpsNamed`, `sortedFunctions`, `funcHasBody`, `funcLinkage`, `formatQualTypeShort`, `escapeMD`, `FormatSummaryMarkdown`, `FormatFuncsMarkdown`, `FormatExternalsMarkdown`, `FormatGlobalsMarkdown`, `FormatRecordsMarkdown`, `FormatLocalsMarkdown`, `FormatUsesMarkdown`, `insnEntityOperands`, `FormatFuncCFGDot`, `FormatGlobalInit`.
- `spir/verify_report.go`: `DefaultVerifyReportDir`, `WriteTUStageReport`, `WriteVerifyReportRoot`.
- `spir/callgraph.go`: `FormatCallGraph` (uses `sortedFunctions`, `funcHasBody`).
- `spir/TU.go:575-636`: `TU.Dump`, `dumpDataTypes`, `dumpLiterals`, `dumpVariables`, `dumpFunctions`, `dumpLabels` (unordered map iteration; prints a DOT per function).
- Shared helpers to keep or move for viz: `GenerateDotGraphForCFG`, `wrapCFGDotLine`, `escapeDotLabel`, `cfgDotMaxLineLen` (util.go:226-428), `TU.InsnStringCFG`/`insnString` (TU.go:444-510), `ConstructCFG`.
- `cmdline`: `DumpConfig`, `DefaultDumpConfig`, `DumpConfig.Options`, `anyFlat`, `addFlags` (dump.go); `LoadConfig.Dump`; `LinkConfig.Dump`, `writeVerifyReport`, `linkedBaseName` (link.go:127-164); `Common.DumpTUTxt`.

Users:
- Tests: `span/test/ir/dump/dump_txt.test` (checks `Dumping TU:  simple_call.c STARTED`, `TU Name:     simple_call.c`, `Variable:` lines for `v:add:a`, `v:add:b`); `span/pkg/spir/verify_dump_test.go` (`TestVerifyDump_FuncsAndCFG`, `TestCallGraph_DirectEdge`); `span/pkg/spir/cfg_test.go:82` (`FormatFuncCFGDot` inside `TestGenerateDotGraph_CallAndIfFormatting`; the `GenerateDotGraphForCFG` tests must survive); `span/pkg/cmdline/loadlink_test.go` (`TestLoad_Defaults`, `TestLoad_CheckAndDump`, `TestLoad_VerifyReport`, `TestLoad_Errors` case "bad dump dir", `TestDumpConfig_OptionsAndFilter`, `TestLink_SingleFileWriteCheck`, `TestLink_DumpsAndVerifyReport`); `span/pkg/cmdline/app_test.go:87` (default of root flag `dump-txt`). No e2e test and no other lit test uses an old dump flag (their `--dump-facts` is `analyze`).
- Docs and prompts: `docs/test-inventory.md:84` (row for `span/test/ir/dump`), `:114` (prompt list); `README.md:110` (index entry for `prompts/human-verif.md`); `prompts/human-verif.md` (whole file: flags 88-108, tree 154-173, examples 132-145, file map 294-297); `prompts/span-linker.md:58,154,220` (`--dump-txt`); `prompts/span-ir.md:69` (`--dump-txt` plus `LOAD-CHECK`); `prompts/spir-serializer.md:161`; `prompts/spec-test.md:444`; `prompts/analyze-test.md:10`.
- Not users: `docs/dev-usage.md`, `scripts/`, `Makefile`, `.agents/` dev-guides contain no old dump flag.

What each Markdown section shows (M4/M9 must cover it in the text form):
- summary (`FormatSummaryMarkdown`, in the verify-report stage only): name, path, origin, function count, variable count (all, temporaries, others), type count (type-map keys), instruction count, merged TU names.
- funcs: per function sorted by name: name, short signature, has body, linkage (`static`, `extern-decl`, `extern`), instruction count, basic block count (a fresh `ConstructCFG`), origin TU name.
- externals: functions with `QNO_DEF` or no instructions (global init excluded): name, signature, reason (`QNO_DEF` or `empty-body`).
- globals: `EVAR_GLBL` variables only: name, short type, kind, notes (`no-def`, `tentative` = `QNO_INIT`, `static`).
- records: struct and union types deduplicated by kind and name: size and align (raw numbers, header says bits), members sorted by name with short type. Declaration order not shown.
- locals (needs `--dump-func`): variables whose parent is the function (parameters included): function, name, short type.
- uses (needs `--dump-func`; "best effort"): variables seen as operand of an instruction, once per function: name, scope (`local`/`global`), type. Covers first-half operand, second-half operands, callee. Does not cover call arguments, literals, labels.
- calls: DOT of direct edges (declaration-only nodes dashed, label ` (decl)`) plus Markdown: node count, direct edge count, indirect call count, caller/callee table.
- cfg: one DOT per function with a body (and filter): block header `BB<index>: <labels>`, instruction text without labels, `T`/`F` edge colors, entry and exit bold, back edge by index, 36-column wrapped text.
- global-init: Markdown with fid, name, instruction count, full instruction text; DOT CFG when instructions exist.
- Verify-report tree (`WriteTUStageReport`): `INDEX.md`, summary, funcs, globals, externals, records, calls (DOT and Markdown), global-init (Markdown and DOT), `cfg/<func>.cfg.dump.dot`; root `INDEX.md` with timestamp (nondeterministic) and command line.
- `TU.Dump` (`--dump-txt`): TU id, name, path, origin; the whole `entityIdMap` (wire id to internal id); every data type; every literal (id, kind, value, type); every label; every variable (id, `ValueInfo`, type); every function (`Function.String` with params, origin, instructions) plus its DOT CFG. Unsorted, so the order changes between runs.
- Not in any old dump (so the text form adds them): literal values as a table, label names, call arguments, qualifier bits other than three, parameter lists, record member order, source locations, `namesToId`.

## Loader and serializer notes

Loader paths (`ConvertBitTUToInternalTU`, spir.io.go:76-111):
- Source space (any `origin` other than `"SPAN IR"`): `NewTU()` (creates a global-init function), then every wire id is remapped by a fresh `AllocateID` (random order, P9). Wire 0 and 1 are special (TU.go:421-431): 0 is nil or INT32 type, 1 is global init and maps to a raw `EntityId(1)` outside function maps.
- Packed space (`origin == "SPAN IR"`): `NewEmptyTU()`; ids are kept; all wire ids are collected, sorted, reserved in `idGen`, and an identity `entityIdMap` is built (spir.io.go:115-190). Global init found by name (spir.io.go:216-227).
- Call-site ids are never on the wire. Each `XCALL` gets a new site id in instruction order (spir.io.go:852-864).
- Literals: a small value gets an immediate id and `entityIdMap` is overwritten, leaking the id that `PopulateInternalEntityIds` allocated for it (spir.io.go:670-674); equal immediates from distinct wire literals merge into one literal.
- Unreachable branch: `vkind.IsFunction()` in `CreateQualTypeFromBitDataType` (spir.io.go:431) after `IsPointer()` includes `TPTR_TO_FUNC`.
- Loader panics on malformed wire input instead of returning an error (limits section).

Serializer (`ConvertInternalTUToBitTU`, serialize.go:20-157):
- Always writes `origin = "SPAN IR"`; ignores `tu.origin`. A slang TU compared with its reload differs in `origin` (`EqualTU` compares it; tests set it by hand, serialize_test.go:336).
- Iterates `functions` and `variables` via sorted lists only where noted; `literals`, `labels`, `variables` go straight into proto maps. `NamesToIds` keeps only entries where `idsToName` agrees.
- Record field ids and type ids not already in `qualTypes` are allocated during serialize (`findMemberEntity`, `ensureTypeEid`): two serializations of one TU can differ and `idGen` changes.
- `ICOND`: the second-half expression is `XVAL` with two labels, but `exprToBitExpr` writes operand 2 only for `IsTwoOprnd` kinds, and `XVAL` is single-operand (expressions.go:41-49, serialize.go:531-537), so the false label is dropped `check`. No test round-trips an `ICOND` (`TestSerializeRoundTrip_RealSlangFile` compares only reload against reload and skips when no sample file exists). The linker's `remapInsn` goes through the same function (linker.go:677-731), so linked output has the same loss `check`.
- `IUSE`, `IASGN_SELF` are serialized by the default branch; the loader turns them into `nop`.

What `EqualTU` compares (equal_tu.go:12-52):
- Name, path, origin, `globalInit`, `namesToId` (exact ids), `idsToName` only for names in `namesToId`, type-map entries (structural, with qualifiers, cycle-safe), variables (name, id, parent, type), literals (values and type), labels, functions (id, name, type, `paramIds`, instruction kind, first-half entity, second-half bits; calls by callee and argument list).
- Exact packed ids: it is not alpha-equivalence.
- Not compared: the 2-bit field, instruction ids and BB ids, `callSites` keys and orphans, `entityInfo`, `insnInfo`, `srcLocations`, `srcFilesInfo`, `mergedTUs`, `parentTU`, `tuId`, `entityIdMap`, `idGen` state, `Function.originTU/owningTU`, `FunctionVT` basic shell, extra type-map entries in `b`, record-field entities.

Round-trip caveats for the assembler (what the text must carry or regenerate):
- Call-site ids: regenerate; compare by callee and arguments.
- Label names and ids: names are kept (`labels`, `idsToName`); ids are allocated; `namesToId` does not contain labels.
- Global init function: must exist; found by name; its instructions hold global initializers.
- Lost on first serialize: `loc_*`, `anonymous`, `member_access`, `attributes`, literal qualifiers `check`, record member declaration order, `highVal` zero, field entity ids.
- Not serialized (in memory only): `tuId`, `mergedTUs`, `parentTU`, `entityInfo` (scratch; holds `*Function` and `*InsnInfo`), `insnInfo` (never written), `srcLocations`, `srcFilesInfo`, `entityIdMap`, `globalVars` cache, `Function.body`, BB/CFG/instruction ids.
- `LiteralInfo` for numbers keeps `lowVal` only for 64-bit; `strVal` for strings; no unit or sign flag (comes from vkind).
- Function type shares an id with its function when it has no own type id (serialize.go:416-424); `BitFunc.typeEid` then equals `fid`.
- Names: `NewConst` writes the literal value into `idsToName`; the loader rebuilds that on load, so `idsToName` is not independent state.

## Linker and slang notes

Observations only (CONV9: nothing here is changed).

Linker API surface (`linker.go`): `LinkTUs(tuList, ctx, modifyFirstTU)`, `LinkTUsWithOptions` with `LinkOptions{NoUndefined}`, `LinkResult{TU, Warnings}`, `LinkWarning`. Internals the review touches: `cloneTUViaSerialize`, `linkTwo` (pairwise fold; remap table), `remapInsn` (bit round trip), `rewriteTUEntityRefs`, `checkUndefined`, `nameConsistentWithIdsToName` (also used by the serializer, serialize.go:43). It reads or writes unexported TU fields: `entityIdMap`, `callSites`, `idGen`, `mergedTUs`, `parentTU`, `namesToId`, `idsToName`, `qualTypes`, `variables`, `literals`, `labels`, `functions`.
- `span link` of several files drops function bodies today (`test/e2e/multi_file_cross_call.test` is XFAIL). Candidate contributors `check`: the `ICOND` false-label loss through `insnToBitInsn`; `remapInsn` allocating a new call-site id per remapped instruction and leaving the old entry; `tuId` never set on load, so `mergedTUs` uses a synthetic `ESRC_FILE` id (linker.go:121-124).
- The linker reuses the loader (`CreateInsnFromBitInsn`), so it inherits every M2 limit and panic.

`slang` (what it emits, from `slang/src/main.cpp`):
- Entity kinds used: `EVAR_GLBL`, `EVAR_LOCL`, `EVAR_LOCL_ARG`, `EVAR_LOCL_STATIC`, `EVAR_LOCL_TMP`, `ELIT_NUM`, `ELIT_STR`, `EFUNC`, `EDATA_TYPE`, `ERECORD_FIELD`, `ELABEL`. Never: `ELIT_NUM_IMM`, `EVAR_LOCL_SSA`, `EVAR_LOCL_OTHER`, `EOTHER`, `EINSN*`, `EBB`, `ECFG`, `ESCOPE`, `ETU`, `ESRC_FILE`.
- Instruction kinds used: `ILABEL`, `IRETURN`, `INOP`, `IGOTO`, `ICOND`, `ICALL`, `IASGN_SIMPLE/RHS_OP/LHS_OP/CALL`. Never the others (P14).
- Ids are Clang pointers or a counter (P2); labels are per function; temporaries use vkind `TNIL` with a separate data type in several paths (main.cpp:1567, 4661-4725): this affects rules E4 and E5.
- Globals use parent id 1 (main.cpp:913); parameters and locals use the function id (896, 901).
- `align` in bits cast to `uint8_t` (5376); `len` in bits (5375).
- Not emitted: `highVal`, `attributes`, `calling_convention`, `loc_*` on types in most paths, `BitTU.absPath` is set (473, 489).
- Function `BitFunc` may appear twice (declaration then definition) (P10).

## Existing tests

Go tests in `span/pkg/spir` (baseline coverage of the whole package, including generated and linker code: 56.2%, re-measured at audit):
- `baseline_test.go`: `TestIRBaseline`, written by the parallel M1 job; not audited.
- `cfg_test.go`: `ConstructCFG` split at 64 and single exit; DOT output for call and `if`; DOT line wrap.
- `entitysets_test.go`: `EidSet` constructors, set algebra, randomized large set.
- `getbbworklist_test.go`: worklist order and coverage; nil entry.
- `graph_test.go`: `BBWorklist` re-queue, `PushFeasible`, `ControlFlowGraph.IsValid`.
- `linker_test.go`: single TU, disjoint functions, duplicate definition, static privacy, global-init concat, declaration resolves to definition, incompatible types warn, builtin type collapse, n-way fold, no-undefined, real slang files (skips without sample files).
- `serialize_test.go`: round trip with `EqualTU`; file write and read; double round trip; oversize id rejected; slang origin remap; id reservation without collision; origin overwrite; call; real slang file (skip); labels and goto; `EqualTU` nil and mismatch; many constants.
- `tu_query_test.go`: `EnsureFuncCFG`, `VarsInFunc`, `PrettyName`, `DefinedFunctions`.
- `validate_load_test.go`: minimal `BitTU` validation, nil arguments, reserved type 0 as INT32.
- `verify_dump_test.go`: flat dumps, stage report, call graph edge.
- `span/pkg/idgen/idgen_test.go` (outside the coverage gate paths): 24 tests: allocate, exhaustion, free, merge, reserve, pool id helpers, bit-length boundaries.

Go tests in `span/pkg/cmdline` (86.1% per package): `analyze_test.go` (config defaults and validation, SPIR file, report dir, errors, C file with slang, temp dir removal, slang failure), `app_test.go` (subcommand table, dispatch, unknown subcommand, command line record, root flags, log flags), `helpers_test.go` (helpers only), `loadlink_test.go` (see old dump users; plus link write/check and errors), `slang_test.go` (resolve order, cwd, errors, flag split, argument pass-through, `-xtu` flags, compile database).

Coverage holes (`span/pkg/spir`, excluding `spir.pb.go` and `linker.go`; functions at 0.0%, by file): `graph.go` 29, `instructions.go` 23, `TU.go` 21 (`AddInsn`, `GlobalVars`, `AddSrcFile`, `GenerateEntityId`, `MainFuncId`, `Dump` and its helpers, `String` methods), `types.go` 11, `tu_query.go` 9, `entitystack.go` 9, `entityid.go` 9 (`TrueId`, `Top2Bits`, `GenKindPrefix32`, group identifiers), `context.go` 9, `expressions.go` 8 (`HasDeref`, `HasAddrof`, `ReplaceWithPointee` paths), `spir.io.go` 6, `entitysets.go` 5, `verify_dump.go` 3, `util.go` 3, `srclocation.go` 3, `serialize.go` 3, `example_tus.go` 3 (each would panic on `AddInsn(.., nil)`), `verify_report.go` 2, `equal_tu.go` 2.
Lowest non-zero: `OperatorString` 6.5%, `CreateQualTypeFromVkindOnly` 20%, `validateLoadedInsnMatches` 25%, `maybeRenderDot` 25%, `finalizeSpanOriginGlobalInit` 28.6%, `FormatGlobalsMarkdown` 30%, `validateDataTypes` 33%, `qualTypeToBitDataType` 33.8%, `FormatRecordsMarkdown` 37.5%, `GetInternalEntityId` 40%, `insnToBitInsn` 41.7% (no `ICOND`, `IUSE`, `IASGN_LHS_OP` case), `validateNames` 43.5%, `valueTypesEqualRec` 45.7%, `IsImmediateInt20` 50%, `CreateInsnFromBitInsn` 60%, `EqualTU` 60%.
Hole classes the gates need filled: packed-field bounds (none tested), `Insn` accessors and builders, `SetInsnId`/`AllocateInsnId` (no test; see the clobber note below), exhaustion paths, loader error paths, `ICOND` round trip, record member order, 128-bit and negative literals.

Defect candidates found while reading (all `check`; each needs a failing test before a fix):
- D1. `Insn.SetInsnId` assigns the whole first half (instructions.go:119-121). `finalizeCFG` calls it for every instruction (tu_query.go:151), so the first-half operand (left side of assignments, returned value, label of goto/label, condition of `if`) is zeroed in the CFG copy that analyses use. The weak analyze lit tests (`Live{` only) would not notice.
- D2. `ICOND` false label lost on serialize and link (see Serializer notes).
- D3. Global variables have parent raw 1; `GlobalVars()` returns none for slang-loaded TUs (P12).
- D4. `NewCallSiteId` / id exhaustion collapses call sites (limits).
- D5. `AddInsn` dereferences a nil `srcLoc` and does not set the instruction id (TU.go:236-241); `example_tus.go` passes nil.
- D6. `Insn.String()` for `IGOTO` reads the wrong half (instructions.go:106).
- D7. `OperatorString` prints `^` for `XOR` (expressions.go:253-256).
- D8. Constants `FalseLabelPosMask64 = 0x8FFF_FFFC_0000_0000` (instructions.go:44) is wrong (operand 2 is `0x7FFF_FFFC_0000_0000`); unused.
