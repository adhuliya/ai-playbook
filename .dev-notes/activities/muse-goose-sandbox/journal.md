# Journal

## Created: Muse and Goose local setup (→ Planning)
- goal: configure Muse Glimmer 1.5 for Goose and create SandVault 2 recipes
- refs: `configs/ollama.sh`, `configs/goose-ollama-gemma4.sh`, `configs/Modelfile.gemma4-agent`
- next: `start-building`

## Building: llama.cpp and sandbox profiles (Planning → Active)
- approved: activity conventions and thin design
- direction: llama.cpp first; Goose auto mode inside SandVault; two workspace write-boundary settings
- next: M1

## M1 complete: llama.cpp + Goose baseline
- evidence: llama-server loaded Muse Glimmer 1.5 Q4_K and DFlash2 with no vision projector, one 64K slot, q8_0 KV, and Metal; Goose `auto` shell smoke inside `muserepo` printed `READY`
- next: validate SandVault boundary recipes and measure concurrent 64K sessions (M2)

## Pause: Baseline setup is ready (Active → Paused)
- done: llama.cpp server is running; Goose and SandVault profiles are installed; launch and boundary recipes are in `configs/sandvault2-goose.md`
- next: resume with M2 write-boundary smoke checks, then measure 2–3 concurrent 64K slots
- watch: broader read restrictions and multi-session memory behavior remain unverified

## Resume: Continue M2 validation (Paused → Active)
- restored: Active, as requested; `continue` is set to `auto`
- next: validate SandVault write boundaries, then measure concurrent 64K sessions

## Milestone: SandVault and two-slot validation
- evidence: `sv2 doctor` passed; project-only and broader `--write-dir` fixtures passed and were removed; Goose reached llama.cpp and two simultaneous 64K requests completed
- direction: two slots are sufficient for now; three-slot validation is deferred
- next: `fix-activity`; the M3 plan entry has no corresponding `milestones/M3.md`

## Replan: Server lifecycle and Codex delegation (Active → Planning)
- scope: add a llama-server manager, temporary project staging for Goose in SandVault, and Codex delegation through a custom agent and helper; preserve the runtime comparison and checked M1/M2 evidence
- direction: keep the bridge simple; clean staged copies after each task
- next: `requirements-ok`

## Replan: Replace SandVault with configurable agent-box (Planning → Planning)
- scope: adapt the existing agent-box sample for direct project-folder use, configurable read-only/read-write paths, Goose/Codex command permissions, and a Docker Desktop smoke test; retain the llama-server manager and runtime comparison
- direction: remove SandVault from the intended setup; avoid project staging; keep Docker use explicit and test with temporary mounts
- next: settle read scope, then `requirements-ok`

## Requirements settled: Configurable agent-box and Docker baseline
- decisions: broad reads with sensitive-path exclusions; writes limited to project plus explicit paths; command-line scope adjustments; Docker starts with a practical permissive baseline and iterative tightening
- result: requirements approved; entered design stage
- next: `approve-plan`

## Approved: Muse, Goose, and Codex local orchestration (Planning → Approved)
- approved: design and seven-milestone plan; conventions already accepted
- next: `start-building`

## Building: Configurable agent-box (Approved → Active)
- scope: M3 direct project-folder use and configurable read/write scopes
- M3 complete: config/tests/test-agent-box.sh passed; common read commands, project and added write scopes, read-only override, read denial, Goose routing and Codex flags verified; Goose help passed with explicit local state write access
- M4 complete: fake-server lifecycle/PID tests passed; live one-slot start/status/restart/stop passed and server was stopped
- M5 complete: Docker box smoke passed with cached Alpine and temporary read-only/read-write mounts
- M6 complete: real Codex custom agent delegated through Goose/Muse and returned the marker; helper and agent installed globally
- next: M7

## Milestone: llama.cpp retained for Muse
- decision: user confirmed llama.cpp; do not use Ollama for Muse, and leave SandVault removal to the user
- evidence: `configs/muse-runtime-comparison.md` records one completed llama.cpp request and upstream alternatives; M7 checked
- next: `mark-completed`
