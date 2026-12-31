# Aggregate feature workset v1

Store one Markdown file under the aggregate root's `.dev-notes/branches/` for each aggregate feature branch. The filename is a normalized readable branch slug plus the first 12 hex characters of SHA-256 over the exact UTF-8 branch name. The JSON block is the machine-readable source; keep one fenced `json` block per file.

The exact aggregate branch, worktree path, common Git directory, and starting commit identify the checkout. Participant paths are relative to the aggregate root; `.` is the aggregate. Roles are `aggregate`, `exclusive-parent`, and `project`. `changes` contains `content`, `gitlink`, or both. Keep purposes short and optional. Git-derived observations are refreshed with `workset.py refresh`; do not hand-edit them as facts.

````markdown
# Feature workset: <feature name>

<short description>

```json
{
  "schema_version": 1,
  "feature": {
    "name": "<name>",
    "description": "<short description>"
  },
  "aggregate": {
    "branch": "work/42/topic",
    "base_branch": "main",
    "worktree_root": "/absolute/path/to/aggregate",
    "git_common_dir": "/absolute/path/to/aggregate/.git",
    "head": "<starting commit>"
  },
  "participants": [
    {
      "path": ".",
      "role": "aggregate",
      "purpose": "",
      "branch": "work/42/topic",
      "base_branch": "main",
      "changes": ["gitlink"]
    }
  ],
  "membership_changes": [],
  "observed": {}
}
```
````
Each participant object requires `path`, `role`, `branch`, `base_branch`, and a nonempty `changes` array. It may include a `purpose`. A membership change has `owner_path`, `child_path`, `action` (`add` or `remove`), `timestamp` (UTC ISO 8601), and `state` (`proposed`, `verified`, `applied`, or `rejected`). An add also has `url` and `default_branch`. `applied` describes the worktree/index state; the parent commit may still need review and commit.
