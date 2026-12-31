# Plan

Keep checked M1–M4 as historical evidence. M5 covers parent metadata and activity routing; M6 replaces project sync with machine-config and opt-in user-asset modes; M7 verifies the integrated workflows. M8 moves parent/child management ownership and repair routing fully into `dev-parent`, leaving `dev-workon` responsible only for activity-home selection. Codex is the full user-level validation target; other tool destinations remain placeholders.

## Final check

Run the M5/M6 shell checks, then M7 regression checks. In a disposable repository and home, use Codex to initialize/check an exclusive parent, add its project, create/check an aggregate parent, install and invoke user-level Codex skills/agents, verify parent routing, and cherry-pick shared changes without `playbook/parent/` or module state. For M8, inspect the skill boundary and confirm parent/child management commands and repair guidance are owned by `dev-parent` only.

## Milestones

- M1: Vanilla layout and previous sync path checks (checked; new sync behavior is superseded by M6).
- M2: Parent lifecycle and activity routing (checked; marker location is superseded by M5).
- M3: Codex-first shared asset authoring and discovery (checked).
- M4: Shared-only change promotion (checked; rerun the parent path check in M7).
- M5: Store parent metadata in `playbook/parent/` and route parent work through that marker.
- M6: Reduce sync to machine config plus explicit user asset install, with named machine profiles and safe optional pruning.
- M7: Verify parent lifecycle, user-level Codex discovery, shared promotion, and all unaffected regression checks.
- M8: Move all parent/child management command ownership and repair guidance into `dev-parent`; keep only activity-home selection in `dev-workon` (checked; RU2.1).
