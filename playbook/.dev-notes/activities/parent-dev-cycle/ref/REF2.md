# REF2: Git submodule branch and gitlink behavior

- Source: [Git gitsubmodules documentation](https://git-scm.com/docs/gitsubmodules) and [Git gitmodules documentation](https://git-scm.com/docs/gitmodules)
- Establishes: each superproject records a submodule path/URL in its `.gitmodules`; the parent tree's gitlink records the child commit expected at that path. Each nested superproject has its own `.gitmodules`.
- The optional `submodule.<name>.branch` config selects the remote branch used by `git submodule update --remote`; it is not a record of the child worktree's currently checked-out feature branch.
