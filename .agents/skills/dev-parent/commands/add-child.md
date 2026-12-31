# `add-child`

1. Pass the parent version gate and read `kind`.
2. Resolve the child URL and one-component name from the request. The destination is `modules/<name>`; refuse an absolute path, `..`, nested path, existing path, or existing `.gitmodules` entry.
3. Detect the remote default branch with `git ls-remote --symref <url> HEAD`. Ask the user to confirm the detected `refs/heads/<branch>` value. If it cannot be detected, ask the user to provide the branch. Do not guess or add the child before the branch is confirmed.
4. For an aggregate parent, verify before adding that the requested remote is an exclusive parent: use a temporary no-checkout clone and read `HEAD:playbook/parent/PARENT.md` with `git show`, and require current `dev-parent` version `1` plus `kind=exclusive`. Remove the temporary clone afterward. If the remote cannot be verified, stop before `git submodule add`.
5. Run `git submodule add --name <name> --branch <confirmed-branch> <url> modules/<name>`. Do not commit. Report the new `.gitmodules` entry, including its branch declaration, and gitlink for the parent to review.
6. Run `check-parent` to confirm the resulting layout.

An exclusive parent accepts the project repository as its child. An aggregate accepts only exclusive-parent repositories; never add a project repository directly to an aggregate.
