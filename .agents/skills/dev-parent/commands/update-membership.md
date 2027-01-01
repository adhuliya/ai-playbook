# `update-membership`

Reads: `policies/git-safety.md`, `scripts/workset.sh`, `shapes/workset-v1.md`

Verify or apply workspace membership changes recorded in an aggregate feature workset. Feature participation changes alone do not alter `.gitmodules` or gitlinks.

1. Pass the aggregate version/kind gate and validate the selected workset.
2. For each requested membership change, record `owner_path`, direct `child_path`, `action` (`add`/`remove`), UTC timestamp, and state `proposed`. An add also records URL and confirmed default branch.
3. Run `bash <skill-dir>/scripts/workset.sh membership-status <file> --root <aggregate-root>`. Report `.gitmodules`, `HEAD` gitlink, index gitlink, and URL state for each entry. Stop if the proposal precondition is not satisfied.
4. Preview all parent repositories and paths. For an add, detect the remote default with `git ls-remote --symref <url> HEAD`, ask to confirm it, and show the `git submodule add --name <name> --branch <branch> <url> <path>` operation. If the remote default is unavailable, ask for a branch. For a removal, require a clean initialized child and show that `git rm -- <path>` will remove its `.gitmodules` entry and staged gitlink while leaving the repository’s branch and Git object data alone.
5. Ask the user to confirm the full preview. On confirmation, apply only those operations. Stop at the first error and report each completed and blocked path; do not clean up child branches or local repository data.
6. Update entries to `applied` with a fresh UTC timestamp only when their working `.gitmodules` and index gitlink match the requested result. Run `membership-status` again and report mismatches. Leave commits to the parent’s normal review step.
