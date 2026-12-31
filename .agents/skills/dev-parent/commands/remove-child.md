# `remove-child`

Pass the parent version gate and resolve the path from `.gitmodules`. Before removal, inspect the child worktree with `git -C <path> status --porcelain`; stop if it contains changes. Then run `git submodule deinit -- <path>` and `git rm -- <path>`. This stages removal of the child entry and gitlink in the parent. Do not delete `.git/modules/<path>`; retained Git data may contain commits the parent does not own. Report the staged paths and do not commit.
