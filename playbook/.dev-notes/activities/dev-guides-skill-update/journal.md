# Journal

## Created: Guide storage and lookup activity

- Captured the agreed storage, Bash lookup, parent search, output, and concise reading guidance in RD1–RD3 and DD1–DD3.
- Next: approve-plan.

## Approved: Plan approved (Planning → Approved)

- User approved two milestones and their evidence.

## Building: Execution started (Approved → Active)

- Conventions accepted; begin M1.

## Milestone: Lookup implemented

- M1 checked with `bash playbook/tests/test-dev-guides.sh` on macOS Bash 3.2; Linux remains unverified.
- Next: continue to M2.

## Milestone: Guide instructions and storage aligned

- M2 checked; updated shared guidance and migrated playbook guides and templates; tests and content comparisons passed on macOS.
- Linux execution unavailable; next: mark-completed.

## Complete: Centralized guide lookup (Active → Complete)

The dev-guides skill now stores guides in mirrored `.dev-notes/dev-guides/` homes and includes a portable Bash lookup that groups paths by nearest guide across parent and module homes. The shared reading rule, affected instructions, existing guides and templates were updated. The work was committed as `c58926a`.

Both milestones passed `bash playbook/tests/test-dev-guides.sh` on macOS Bash 3.2; guide-content comparisons and `git diff --check` also passed. Linux execution remains unverified because Docker was unavailable. No activity temporaries were found.

## Resume: Apply review (Complete → Planning)
- RU1 adds M3 for lookup defaults, output, and handled errors; prior checked evidence is retained.
- next: `approve-plan`

## Approved: Review update (Planning → Approved)
- Approved the three-milestone plan, including M3 and its focused and installed-copy checks.
- next: `start-building`

## Building: Review update (Approved → Active)
- Started M3 for the approved lookup changes.

## Milestone: Lookup review changes
- M3 checked; installed-copy lookup tests and `git diff --check` passed on macOS. Linux remains unverified.
- next: `mark-completed`

## Complete: Lookup review changes (Active → Complete)

The guide lookup now defaults to the current directory, reports guide locations relative to their homes, and offers verbose, trace, and help options. Recoverable access issues stay quiet in normal output. The skill guidance and focused tests were updated.

`bash playbook/tests/test-dev-guides.sh` and `git diff --check` passed on macOS. Linux execution remains unverified.
