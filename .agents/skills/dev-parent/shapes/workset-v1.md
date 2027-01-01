# Aggregate feature workset v1

Store one Markdown file under the aggregate root's `.dev-notes/branches/` for each aggregate feature branch. Its filename is the normalized readable branch slug plus the first 12 hexadecimal characters of SHA-256 over the exact UTF-8 branch name. Use `bash <skill-dir>/scripts/workset.sh path` to obtain it.

The single fenced `workset` block below is the source of truth for feature intent. Its text uses Git's config syntax, including quoted values and escapes; Git parses it, so neither Python nor jq is required. Values must fit on one line and contain no tabs. Use unique numeric IDs for participants and membership entries. Preserve membership entry order: a later entry for the same owner and child supersedes an earlier one.

````markdown
# Feature workset: Selector

```workset
[workset]
    version = 1
[feature]
    name = Selector
    description = Coordinate the selector feature
[aggregate]
    branch = work/42/selector
    baseBranch = main
    worktree = /absolute/path/to/aggregate
    gitCommonDir = /absolute/path/to/aggregate/.git
    head = starting-commit-id
[participant "1"]
    path = .
    role = aggregate
    branch = work/42/selector
    baseBranch = main
    changes = gitlink
    purpose = Coordinate child changes
[participant "2"]
    path = modules/service
    role = exclusive-parent
    branch = work/42/selector
    baseBranch = main
    changes = content,gitlink
[membership "1"]
    owner = .
    child = modules/service
    action = add
    timestamp = 2027-01-01T00:00:00Z
    state = proposed
    url = https://example.invalid/service.git
    defaultBranch = main
```
````

The aggregate identity records its exact branch, base branch, worktree, common Git directory, and starting commit. Each participant requires `path`, `role`, `branch`, `baseBranch`, and `changes`; `purpose` is optional. Paths are aggregate-relative, with `.` for the aggregate and nested `modules/<name>` layers for children. Roles are `aggregate`, `exclusive-parent`, or `project`. Changes are `content`, `gitlink`, or `content,gitlink`.

Membership entries are optional. Each requires `owner`, `child`, `action` (`add` or `remove`), UTC `timestamp` in `YYYY-MM-DDTHH:MM:SSZ` format, and `state` (`proposed`, `verified`, `applied`, or `rejected`). An add also requires `url` and `defaultBranch`. `applied` describes the worktree/index state; the parent commit may still need review and commit.

`workset.sh refresh` records current Git facts in a separate fenced `observed` block. Its tab-separated rows identify participants, branch and upstream comparisons, remote checks, declared bases, and parent-pinned commits. An unknown remote state is not a negative result. Re-run refresh before decisions; do not hand-edit observations as facts.
