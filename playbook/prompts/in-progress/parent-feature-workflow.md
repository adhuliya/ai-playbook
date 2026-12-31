# Parent Feature Development Workflow

**Status:** In progress; seed for a later activity.

## Purpose

Define how to branch, commit, merge, and update submodule pointers while
implementing a feature from an exclusive or aggregate parent. Keep each
repository's work in that repository's own history, and keep parent-specific
state out of the vanilla playbook's `marshal` and `main` branches.

## The key Git model

Each repository has its own branches and commits. A parent commit records each
submodule as a gitlink: a path and a specific child commit SHA. It does not
record the child branch name, create a matching branch, or merge the child's
files.

The parent merge handles a gitlink as a path-level merge. Git can choose the
newer pointer when one child commit descends from the other. When the pointers
are divergent, Git reports a submodule conflict and may suggest a child merge
commit if one already contains both sides. Resolve divergent child history in
the child repository, then stage the selected child commit in the parent.
[Git merge strategies](https://git-scm.com/docs/merge-strategies) describe this
submodule behavior.

## Where to create feature branches

Create a feature branch in every repository whose own files or gitlinks need to
change. The branch names can match for convenience, but they are independent.

| Feature work | Branches normally needed |
|---|---|
| Edit project files in an exclusive parent | Project branch; exclusive-parent branch for its project gitlink and parent-owned notes/configuration |
| Edit project files while working through an aggregate | Project branch; exclusive-parent branch for its project gitlink; aggregate branch for its exclusive-parent gitlink |
| Edit only exclusive-parent notes/configuration in an aggregate | Exclusive-parent branch; aggregate branch to record the new exclusive-parent commit |
| Edit only aggregate-owned files or notes | Aggregate branch |

A child that is an exclusive parent needs its own branch when its files or its
project gitlink are part of the feature. If the aggregate must track a
feature-specific exclusive-parent commit, use an exclusive-parent feature
branch and an aggregate feature branch. No child branch is needed for a child
that the feature does not change.

## Exclusive-parent workflow

1. Start at the exclusive-parent root. Create a feature branch in the parent.
2. In `modules/<project>`, switch to the project's feature branch or create it
   from the intended project base. Submodule checkouts are often detached; check
   `git -C modules/<project> status --short --branch` before editing.
3. Commit project changes in the project repository and push the project branch
   so the commit is available to other clones.
4. Update the exclusive parent's submodule checkout to the intended project
   commit. Commit the gitlink change in the exclusive-parent feature branch.
5. Commit any parent-owned notes or configuration in that same parent branch.
6. Merge the project feature into the project's main branch when that is the
   project's integration policy. If the parent should track an unmerged project
   feature commit, keep that branch published and update the parent pointer to
   it instead.
7. Update the exclusive parent's gitlink if the project merge changed the
   intended commit. Merge the exclusive-parent feature into the exclusive
   parent's main branch.

## Aggregate workflow

An aggregate has exclusive-parent repositories under `modules/`; the project
repository remains nested inside its exclusive parent.

1. Create an aggregate feature branch for aggregate-owned changes or for a
   change that must record a new exclusive-parent commit.
2. In the relevant `modules/<exclusive-parent>`, create or switch to the
   exclusive-parent feature branch. Work on the project in that exclusive
   parent's `modules/<project>` checkout, using a branch in the project
   repository for project changes.
3. Commit and publish project changes first. Commit the updated project gitlink
   in the exclusive-parent branch, plus any exclusive-parent-owned changes.
4. Merge the project branch into project main when appropriate, then update the
   exclusive-parent gitlink to the integrated commit. Merge the exclusive-parent
   feature into that exclusive parent's main branch.
5. In the aggregate, update the exclusive-parent submodule to the resulting
   exclusive-parent commit and commit the aggregate gitlink on the aggregate
   feature branch.
6. Merge the aggregate feature into aggregate main.

If the feature changes more than one project, repeat the project and exclusive
parent steps for each one. The aggregate records each resulting
exclusive-parent commit. Merge each layer only after the commit it points to is
published and available to other clones.

## Gitlink conflict resolution

First inspect the parent merge and the child commits; do not resolve a gitlink
conflict by blindly choosing `ours` or `theirs`.

```bash
git status --short
git diff --submodule
# For a conflicted path:
git ls-files -u -- modules/<name>
git -C modules/<name> log --oneline --graph --decorate --all
```

Then:

1. Fetch the child repository's branches and commits if either side is missing.
2. If one child commit descends from the other, use the descendant after
   verifying it is the intended feature state.
3. If the child commits diverge and both changes are required, create or switch
   to an integration branch in that child, merge the two child commits there,
   resolve any ordinary file conflicts, test, and commit the merge.
4. Push the chosen child commit or merge commit to the child remote.
5. Check out that commit in the parent’s submodule path and stage the gitlink:

   ```bash
   git -C modules/<name> switch --detach <child-commit>
   git add modules/<name>
   git status --short
   git commit
   ```

6. Repeat at the next parent layer. In an aggregate, stage the exclusive-parent
   gitlink after the exclusive-parent commit is available.

Git's submodule update modes can check out or merge commits inside a submodule;
resolve any resulting child conflicts inside that child repository. See the
[git-submodule documentation](https://git-scm.com/docs/git-submodule.html).

After a child rebase or cherry-pick changes its commit SHA, update the parent
gitlink to the new SHA. A parent does not follow a child branch automatically.

## Relationship to `marshal`

`marshal` is the vanilla playbook implementation branch. A parent feature branch
should merge into that parent's own main branch, on the parent repository or its
own remote. Do not merge parent-specific commits into vanilla `marshal` or
playbook `main`: that would bring `playbook/parent/`, `.gitmodules`, `modules/`,
or parent `.dev-notes/` into the shared playbook history.

When bringing shared playbook changes into a parent, merge the shared branch
into the parent branch and resolve normal conflicts in shared files if both
sides edited them. The vanilla branch has no parent marker or child gitlinks,
so the children themselves do not conflict with `marshal`. To contribute shared
changes from a parent back to the playbook, keep them in shared-only commits and
cherry-pick only those commits, following
[`shared-change-promotion.md`](../../docs/shared-change-promotion.md).

## Review checklist

- [ ] Feature branches exist in each repository whose tree or gitlink changes.
- [ ] Child commits are committed and published before a parent points to them.
- [ ] Each parent gitlink points to the intended child commit.
- [ ] Aggregate pointers target published exclusive-parent commits.
- [ ] Parent feature branches merge only into their parent-owned main branch.
- [ ] Parent-specific paths and submodule gitlinks stay out of vanilla `marshal`
      and playbook `main`.
- [ ] Any shared contribution is isolated and promoted as a shared-only commit.
