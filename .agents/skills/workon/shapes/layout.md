# Directory layout

Activity records live in `.dev-notes/activities/<slug>/` and follow `shapes/activity-v2.md`. The catalog is `.dev-notes/activities/activities.md`.

A whole copy sits at the artifacts root as `<basename>`; an excerpt is
`<stem>-excerpt.md` with a header that names the source and what was kept.
The reserved directories are `verify-plan/`, `bg/`, `review/`, `comments/`,
and `fix/`, and the reserved files are `inflight.md`, `sub-agents-log.txt`,
`guide-for-users.md`, `detailed-design.md`, and `agent-notes.md`; never use a reserved name
for a cited copy. File
roles: **Paths and readiness**. `inflight.md` is parent scratch
(**Inflight pipelines**).

Standard `artifacts/.gitignore` seed (append activity-specific lines later;
do not ignore reserved pipeline dirs by default):

```gitignore
# workon scratch (not for resume handoff)
inflight.md
sub-agents-log.txt

# regenerable / local junk
.DS_Store
__pycache__/
*.py[cod]
.venv/
venv/
node_modules/
dist/
build/
target/
*.egg-info/
```

`inflight.md` shape:

```markdown
# Inflight

- pipeline: agent-review | fix-cycle review | verify-plan | comments | drift | milestone
- unit: RU<n> | M<n> | <command>
- launched: <steps launched so far>
- final: <path of the final file>
- notes: <short working notes; on pause, where the agent stopped and what remains>
```
