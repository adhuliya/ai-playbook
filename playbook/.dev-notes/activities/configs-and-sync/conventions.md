# Conventions

## CONV1: Playbook boundaries

- Run playbook commands from the repository root with the `playbook/` prefix.
- Keep machine profile paths local; shared user-asset installation remains an explicit mode.

## Setup, build, test and install notes

- Use temporary homes and profiles for sync checks; do not install into the user's home during isolated verification.
- Existing checks: `bash playbook/tests/test-sync-machine-config.sh` and `bash playbook/tests/test-sync-user-assets.sh`.
- Vim, zsh, and the relevant provider CLIs are needed for real integration checks.
