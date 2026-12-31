# Conventions

## CONV1: Shared asset ownership

- Maintain the shared skill and rule at repository root under `.agents/`.
- Keep playbook-owned scripts, templates and tests under `playbook/`.

## Setup, build, test and install notes

- Work from the repository root; Bash must work with macOS's system Bash and Linux Bash.
- Test in temporary directories, including a temporary user-asset installation; do not install into the user's home.
- Inspect `playbook/scripts/sync-playbook.sh --help` and existing focused tests before choosing exact verification commands.
