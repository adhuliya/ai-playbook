# Collate M2
- result: pass
- evidence: `scripts/run_in_docker.sh bash -lc "cd span && go test ./pkg/analysis/..."`: exit 0; `pkg/analysis` and `pkg/analysis/lattice` ok
- cases: `intended-call-exit-forward` via `TestIntendedCallExitForward` PASS; `intended-call-exit-backward` via `TestIntendedCallExitBackward` PASS; `spec-inter-direct-call` via `TestSpecInterDirectCall/spec-inter-direct-call` PASS
- joins: none; exit job owns `span/pkg/analysis/call_protocol.go` and `span/pkg/analysis/call_protocol_test.go`; runner job owns `span/pkg/analysis/spec_inter.go` and `span/pkg/analysis/spec_inter_test.go`; `scripts/go-cov-new.txt` lists `spec_inter.go`; `RunSpecInterTU` calls `ProtocolForward` and `ProtocolBackward`; handoff copies return operands and does not read `ret(F)`; a direct call with a body enters the callee; an indirect call and a callee with no body use `SoundStub`
- next: none
