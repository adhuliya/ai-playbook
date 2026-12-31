# RD7: Nested branch setup and integration

The skill coordinates feature branch setup and merge order when work spans an aggregate, one or more exclusive-parent children, and their project children. A completion workflow preflights and previews the bottom-up merges and gitlink updates, then applies the reviewed safe set in one explicit step and stops on conflicts with per-repo outcomes.

## Acceptance checks

- The workflow identifies every repository whose files or gitlink changes and the correct branch in each.
- A nested project change automatically includes its ancestor exclusive parents and aggregate as gitlink-only participants where their pointers must change.
- Repositories outside the workset participant list stay at their existing baseline checkout and gitlink.
- It handles exclusive-parent and project branches independently, without assuming matching branch names or automatic branch propagation.
- It reports the required child-to-parent integration order and exposes missing, divergent, or unpublished commits before parent integration.
- Before a parent gitlink advances to a child commit, that commit is available to other clones through a published ref or has completed the child's integration workflow.
- It previews all merge and gitlink changes across the workset before applying them.
- It records the last successful repo step and the failure when a merge conflict interrupts the set.

DD: DD1
TC: TC7 (M3)
