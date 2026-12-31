# DD1: Parent and shared asset topology

The vanilla playbook keeps common instructions and skill/rule sources at root and all other playbook content under `playbook/`. The sync scaffold stays under `playbook/templates/dev-notes-structure/`. Root `.codex/agents/` is the active Codex-specific authoring path; other tool trees reserve space for native assets.

A module-enabled parent adds root `.dev-notes/` and `modules/`, plus `playbook/parent/PARENT.md` for its versioned marker and metadata. Vanilla playbook repositories do not have `playbook/parent/`. `.gitmodules` owns child membership. `dev-parent` provides init, child lifecycle, check, and explicit `fix-parent`; parent repair does not write inside children.

`dev-dev` maintains shared rules and skills once under `.agents/` and Codex agents under `.codex/agents/`. User directories are install targets only. Shared asset changes remain separate from parent-specific state and are cherry-picked onto the playbook branch.

Each activity belongs to the repository where it was opened. Cross-project replanning creates a separate aggregate activity recommendation and leaves the source activity intact until the replacement exists; then deletion is recommended.

- cites: DC01, DC02, DC03, DC04, DC05, DC06
