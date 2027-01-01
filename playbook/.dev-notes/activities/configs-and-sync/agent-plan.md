# Plan

Implement the boundaries in `spec-design.md` in five milestones. Use isolated homes and fake CLIs for repeatable checks, followed by available real-tool checks.

- M1: Organize tool configs and reconcile the selected machine profile; areas: configs, profiles, sync, docs; checks: unit and integration.
- M2: Vendor and load vim-gitgutter; areas: Vim configs and sync; checks: isolated Vim integration.
- M3: Support provider selection in Vim and zsh; areas: helpers and configs; checks: fake-provider integration and available real CLI end-to-end checks.
- M4: Correct host source block updates found during M3; areas: sync and tests; checks: failure and preservation regression, actual startup checks.

- M5: Apply RU1 by adding blamer.nvim; areas: Vim configs, vendor guidance, tests; checks: plugin startup, toggle, blame behavior, and existing end-to-end regression.

Final check: `bash playbook/tests/test-configs-and-sync-e2e.sh` exercises an isolated install and agent workflows; run relevant sync and agent checks and document results; request user-run checks with expected observations if access blocks real checks.
