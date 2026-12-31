Read and follow `.dev-notes/dev-guides/.agents/dev-guide.md` before starting any task. For work on
playbook-owned files under `playbook/`, also read `playbook/AGENTS.md`.

In a parent workspace, resolve child references from `.gitmodules` to one canonical full path and repository role before acting. For nested children, include each `modules/<name>` layer from the parent root. Show the resolved target; ask when a phrase matches more than one child. Read `playbook/parent/AGENTS.md` when present for owner-maintained parent context.
