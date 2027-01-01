# AI Playbook

The repository is the canonical source for shared agent instructions and the
configuration files selected by machine profiles. Shared rules and skills live
under root `.agents/`; Codex agents live under `.codex/agents/`. Tool-specific
paths that do not have a verified user destination remain placeholders.

## Sync machine configuration

A bare invocation selects the profile named by `hostname`:

```bash
./playbook/scripts/sync-playbook.sh
```

Select another machine or user path profile explicitly with `--machine <name>`:

```bash
./playbook/scripts/sync-playbook.sh --machine secondary-host
```

The name selects `playbook/machines/<name>/syncmap.txt`. It only selects local
source and destination paths; it does not connect to another machine. Each row
maps a playbook path to an absolute destination, with an optional third path for
a local config file that should source the destination:

```text
configs/zsh:/Users/me/.playbook/zsh
configs/zsh/zshrc:/Users/me/.playbook/zsh/zshrc:/Users/me/.zshrc
configs/AGENTS.md:/Users/me/.playbook/AGENTS.md:/Users/me/.codex/AGENTS.md
```

The selected profile owns `~/.playbook`: changed files are updated and files no longer selected are removed. Profile inputs are validated before cleanup. Changed destinations outside that directory are kept unless `--force` is supplied. `--yes` skips
conflicts without prompting. Source blocks in shell, Vim, tmux, and plain text
host files are appended once and updated in place. The global `AGENTS.md` is a
normal mapped config file.

## Install shared user assets

User asset installation is opt-in and one-way:

```bash
./playbook/scripts/sync-playbook.sh --user-assets
```

This overwrites source-backed `dev-` rules and skills in `~/.agents/` and
Codex agents in `$CODEX_HOME/agents/` (`~/.codex/agents/` when `CODEX_HOME` is
unset). Destination-only `dev-` files and skills
are reported and preserved. Add `--prune` to remove those unmatched assets.
Non-`dev-` files are never pruned. Claude and Cursor source assets remain
uninstalled until their user destinations are validated.

## Parent checkouts

Exclusive and aggregate parent checkouts store their versioned parent marker at
`playbook/parent/PARENT.md`. The vanilla playbook has no `playbook/parent/`
directory. Parent activities and Git submodules remain at the repository root
under `.dev-notes/` and `modules/`; `.gitmodules` is the child list.

## Layout

| Path | Role |
|------|------|
| `playbook/configs/` | Shared machine configuration sources, including global `AGENTS.md` |
| `playbook/machines/<name>/syncmap.txt` | Named source-to-destination path map |
| root `.agents/rules/`, `.agents/skills/` | Canonical shared rules and skills |
| root `.codex/agents/` | Codex agent sources; user installation is explicit |
| root `.claude/`, `.cursor/` | Tool-specific sources and placeholders pending user-path validation |
| `playbook/templates/dev-notes-structure/` | Scaffold for parent and project notes |
| `playbook/tests/` | Focused sync and workspace checks |
