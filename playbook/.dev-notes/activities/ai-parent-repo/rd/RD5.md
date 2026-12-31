# RD5: Shared changes can flow back without project state

kind: internal-behavior
- Keep shared asset edits in shared-only commits and cherry-pick those commits onto playbook `main`. Split any mixed commit before promotion; never bring per-project notes/guides, `playbook/parent/PARENT.md`, `modules/`, or project submodule pointers into `main`.
DD: DD1
TC: TC1 (M1), TC3 (M3), TC5 (M4), TC9 (M7)
Revision: Parent metadata path updated per RU1.2.
