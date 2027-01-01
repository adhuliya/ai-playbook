# Conventions

## CONV1: Preserve repository boundaries

- Make branch and commit changes in the repository that owns them.
- Read and update child membership in the owning `.gitmodules`; keep child paths under `modules/<name>`.
- Point a parent gitlink only to the intended, reachable child commit.

## Setup, build, test and install notes

- Run commands from the ai-playbook repository root. Use Git and Bash for parent helpers; Python 3 remains available for the test runner.
- Parent layout check: `bash .agents/skills/dev-parent/scripts/check_parent.sh --root <parent-root>`.
- Final planned end-to-end test: `python3 -m unittest discover -s .agents/skills/dev-parent/tests -p 'test_e2e.py'`.
- User asset sync: `bash playbook/scripts/sync-playbook.sh --user-assets`. End-to-end tests use temporary repositories and install destinations.
