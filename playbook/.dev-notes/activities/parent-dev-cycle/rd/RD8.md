# RD8: Aggregate activity ownership

When a user starts work from an aggregate parent, the activity record belongs to that aggregate's `.dev-notes/`, whether the work affects one child or several. `dev-workon` routes accordingly and may suggest opening the relevant exclusive parent when that is more convenient, without redirecting the activity. Nested exclusive parents and projects remain the repositories for their own code and branches.

## Acceptance checks

- Starting or selecting work from an aggregate keeps the activity in the aggregate activity home for single-child and multi-child scope.
- The activity-home rule is enforced by `dev-workon`, not only described in `dev-parent` guidance.
- Workon may mention the relevant exclusive parent as an option, but does not require switching activity home.
- Repository selection and branch coordination can point into descendants without relocating the aggregate activity.
- Work started directly from an exclusive parent continues to use that exclusive parent's activity home.
- Workon guidance may refer to a matching branch workset file if one exists, but workon remains usable without a workset and does not add a workset pointer to activity records.

DD: DD1
TC: TC8 (M4)
