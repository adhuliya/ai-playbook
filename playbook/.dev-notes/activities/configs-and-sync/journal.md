# Journal

## Created: Configs and sync

- Started planning config organization, sync, Vim plugin, and agent provider support.
- Requirements: RD1–RD5; next: requirements-ok.

## Requirements: Accepted

- User accepted RD1–RD5; design planning started.
- next: approve-plan.

## Approved: Plan (Planning → Approved)

- Approved three milestones and final end-to-end check.

## Building: Start M1 (Approved → Active)

- Conventions accepted; automatic continuation enabled.
- next: M1.

## Milestone: Config sync (Active)

- M1 checked; isolated sync and user-assets checks passed.
- next: M2.

## Milestone: Vim package (Active)

- M2 checked; isolated Vim loaded vendored gitgutter.
- next: M3.

## Blocked: Real provider verification (Active → Blocked)

- Real provider checks need the user environment; M3 remains pending.
- next: collect results and `resume-work`.

## Resume: Continue provider checks (Blocked → Active)

- User confirmed Codex and Cursor responses, deferred Claude real check, and confirmed resumption.
- next: complete M3.

## Blocked: Real interface verification (Active → Blocked)

- Isolated Vim and zsh checks passed; real interactive checks need the user environment.
- next: collect results and `resume-work`.

## Resume: Investigate host config loading (Blocked → Active)

- User reports Vim and zsh shortcuts fail after sync; host files are empty.
- next: reproduce and fix source block handling.

## Milestone: Repair host source block updates (Active)

- M4 checked: corrected macOS awk handling and guarded failed updates; isolated and real startup checks passed.
- Earlier failed sync emptied three host files; no adjacent backups or local snapshots found. User retest pending for M3.

## Milestone: Agent provider workflows (Active)

- M3 checked: isolated end-to-end checks passed; user confirmed real Ctrl-G and Space aa after M4. Claude real check deferred by user.
- next: mark-completed.

## Review: Plan blame plugin

- RU1.1 planned in M5, with RD6 and DD4.

## Replan: Add Vim blame plugin (Active → Planning)

- Preserve checked M1–M4; add M5 and return to the design approval gate.
- next: approve-plan.

## Approved: Blame plugin plan (Planning → Approved)

- Approved the five-milestone plan including M5.
- next: start-building.

## Building: Add blame plugin (Approved → Active)

- Started M5.

## Milestone: Add Vim blame plugin (Active)

- M5 checked: vendored blamer.nvim and passed plugin, Git blame popup and prior end-to-end checks.
- next: mark-completed.

## Complete: Configs and sync (Active → Complete)

- Organized Vim, zsh and tmux configs, reconciled the sync-owned directory, and repaired host source block updates; see M1 and M4.
- Vendored vim-gitgutter and blamer.nvim and added a shared Codex, Claude and Cursor runner; see M2, M3 and M5. Isolated sync, Vim and end-to-end checks passed; user confirmed Codex, Cursor and the Vim and zsh shortcuts.
- Real Claude verification is deferred at the user's request. The earlier failed sync emptied three host files; see M4 for the recovery limitation.
