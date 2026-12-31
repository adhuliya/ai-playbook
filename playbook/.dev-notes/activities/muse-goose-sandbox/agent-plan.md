# Plan

Approach: preserve the checked local model/server and SandVault evidence; adapt `artifacts/agent-box` for direct project use, then add owned-process server management, an explicit Docker fixture test, and the Codex-to-Goose helper. Remove SandVault integration/package only after replacement checks pass, preserving workspace data. Finish with comparable runtime measurements.

Final check: run syntax and policy-generation checks, Goose relative-instruction smoke, read/write-scope integration checks, Docker fixture smoke, Codex delegation smoke, and one/two-slot readiness. Review cleanup and ensure no generated state or credentials are tracked.

- M1: Start Muse through llama.cpp and Goose — areas: `configs/`; checks: config, local request and Goose tool smoke. **Complete:** checked evidence preserved.
- M2: Validate SandVault boundary recipes and two slots — areas: `configs/`, local Mac; checks: boundary and concurrency smoke. **Complete, superseded by M3 for future project runs:** historical evidence remains.
- M3: Use configurable agent-box from project folders — areas: `configs/`, `.codex/agents/`; checks: unit policy/argument tests and integration for CWD prompt resolution, allowed and blocked writes, and configured paths.
- M4: Manage llama-server lifecycle — areas: `configs/`; checks: owned PID/config unit tests and live start/status/restart/stop integration.
- M5: Exercise Docker Desktop — areas: `configs/`; checks: cached-image read-only input/write output smoke and cleanup.
- M6: Delegate bounded work from Codex — areas: `.codex/agents/`, `configs/`; checks: helper integration and Codex-to-Goose e2e task.
- M7: Recommend the Muse runtime — areas: `configs/`; checks: measure the same short task on llama.cpp and document alternatives and local limits without installing them.
