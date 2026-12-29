# Job m3-values-worker
- result: done
- changed: `span/pkg/analysis/lattice/entity_map.go`, `entity_map_test.go`, `small_set.go`, `small_set_test.go`, `bitset.go`, `bitset_test.go`, `value_bench_test.go`; `.dev-notes/activities/span-v1-engine/artifacts/engine-baseline.md`
- tests: `scripts/run_in_docker.sh bash -lc 'cd span && go test ./pkg/analysis/lattice/...'`: ok
- case: entity-map-default: pass
- case: entity-map-cow: pass
- case: small-set-spill: pass
- case: entity-map-restrict-overlay: pass
- case: value-benchmarks: pass
- notes: EntityMap stays generic with concrete V + EqFn/MeetFn (DC12); SmallSet inline 3 + spill; BitSet dense words. MeetEntityMap allocates a key scratch set (18 allocs/op on the microbench). Did not reinvent Pair/KV; old boxed path untouched.
