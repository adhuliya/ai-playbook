# RD9: Workspace membership changes

The feature workset records proposed and applied additions or removals of submodules in the parent workspace separately from feature-participant additions/removals. Each workspace change is tied to the parent repo whose `.gitmodules` and gitlink are affected, a full path, a UTC timestamp, and a state such as proposed, verified, applied, or rejected. Applied means the working `.gitmodules` and index gitlink reflect the change; the parent commit remains for review. A repo can stop participating in a feature without being removed from the workspace.

## Acceptance checks

- The record can express add/remove operations at top-level and nested parent layers, with timestamped history.
- Feature participation changes and workspace membership changes are separate record types; only the latter apply to `.gitmodules` and gitlinks.
- Removing a repo from feature participation does not clean up its feature branch, checkout, or gitlink.
- Verification inspects the relevant `.gitmodules` file and gitlink at each layer and reports mismatches before applying changes.
- Applying additions or removals previews all affected repos and paths, and preserves existing safety checks for child state and user-owned work.
- Membership status compares current `.gitmodules` and index gitlinks with each proposal; later changes supersede earlier applied entries without erasing history.
- One explicit apply step may execute the full reviewed set of safe changes across repos; on failure it stops and records/reports the outcome for each repo rather than claiming all changes succeeded.
- `.gitmodules` and gitlinks remain the actual repository state; the workset records intent and change history rather than silently replacing that state.

DD: DD1
TC: TC6 (M3)
