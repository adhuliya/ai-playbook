# RU1: Narrow sync responsibilities

status: closed
scope: checked M1–M4 | parent metadata and playbook sync

state: M1–M4 remain checked. RU1.1 is planned in M6/M7: current/named machine config sync, explicit one-way Codex user-asset install, and opt-in pruning. RU1.2 is planned in M5/M7: parent-only metadata under `playbook/parent/` and updated parent path checks.

- RU1.1 (user): Simplify sync to its remaining functions: remove project-specific sync, including project guides and `.dev-notes`; default to configuration sync for the current machine/user profile and allow `--machine <name>` to select another profile; include global `AGENTS.md`; provide a separate explicit, disabled-by-default option for one-way playbook-to-user-directory sync that hard-overwrites all `dev-` prefixed rules, skills, and agents sourced from the playbook's `.agents/`, `.codex/`, `.claude/`, and `.cursor/` trees; preserve and report unmatched destination assets by default, and prune them only with an explicit option — planned → M6, M7
- RU1.2 (user): Store parent metadata, including `PARENT.md`, in `playbook/parent/`. Create this directory only in parent repos; vanilla playbook repos have no such directory — planned → M5, M7
