# Promote shared changes from a parent checkout

Keep shared playbook changes separate from parent-specific state. A parent
checkout can contain `playbook/parent/PARENT.md`, `.gitmodules`, `modules/`, and root
`.dev-notes/`; those records belong to that parent and must not reach the
vanilla playbook branch.

## While making the change

Review the paths before staging:

```bash
git status --short
git diff --name-only
```

Stage and commit shared files on their own. For example:

```bash
git add AGENTS.md .agents/ .codex/agents/ playbook/docs/
git diff --cached --stat
git commit -m "Update shared agent guidance"
```

Adjust the paths to the actual shared change. Do not include parent-specific
files or project submodule pointers in this commit. Commit parent records
separately.

## Bring the shared commit to playbook `main`

On the playbook checkout, review the source commit and cherry-pick only that
shared commit:

```bash
git show --stat --oneline <shared-commit>
git switch main
git cherry-pick <shared-commit>
```

Review the resulting commit and working tree:

```bash
git show --stat --oneline HEAD
git status --short
```

If a commit mixes shared and parent-specific files, split it on the source
branch first. Do not cherry-pick the mixed commit and do not use an automatic
path filter. Keep the resulting shared commit as the unit promoted to `main`.

`bash playbook/tests/test-contribution-path.sh` checks this boundary with
temporary local repositories, including a real submodule gitlink.
