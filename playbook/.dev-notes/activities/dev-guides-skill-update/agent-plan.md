# Plan

Implement the lookup and check its path and output contract, then align authoring, reading, and existing playbook guidance with the new layout. Keep the workflow usable in installed skill locations and parent/submodule workspaces.

- M1: Portable nearest-guide lookup and agent-facing output; skill script and focused tests; unit and integration cases.
- M2: Guide authoring and short always-on reading guidance, relevant templates and guide migration; consistency review and end-to-end installed lookup.
- M3: Apply RU1 lookup defaults, error handling and output formatting; update usage and focused tests.

Final check: `bash playbook/tests/test-dev-guides.sh` runs focused tests and an end-to-end lookup against a temporary nested parent/module fixture using the installed skill copy; inspect updated instructions and migration for content preservation.
