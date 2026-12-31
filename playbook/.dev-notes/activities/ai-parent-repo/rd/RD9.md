# RD9: Parent metadata and lifecycle use `dev-parent`

kind: software-interface
- Every module-enabled parent has `playbook/parent/PARENT.md` with the current `dev-parent` layout version and a `kind` value of `exclusive` or `aggregate`; vanilla playbook repositories do not have `playbook/parent/`. This file is the authoritative parent-mode marker; `.gitmodules` remains the source of truth for child membership. The `dev-parent` skill initializes and manages the parent and its child submodules, checks and migrates layout versions through explicit `fix-parent`, repairs only the current parent, and inspects child repositories read-only before offering child-scoped repair.
DD: DD1
TC: TC2 (M2), TC6 (M5), TC8 (M7)
Revision: Moved the parent marker and metadata directory per RU1.2.
