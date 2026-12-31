# Conventions

## Setup, build, test and install notes

- Work from the repository root on branch `marshal`.
- The project runtime uses Bash and Git; Python 3 is used by existing tools. A working Codex CLI/session is needed for the requested end-to-end checks.
- Playbook-owned scripts and tests live under `playbook/`; shared agent sources live at root under `.agents/` and `.codex/`.
- After the layout move, run the relevant shell checks from root:
  - `bash playbook/tests/test-parent-layout.sh`
  - `bash playbook/tests/test-workon-parent-routing.sh`
  - `bash playbook/tests/test-sync-machine-config.sh`
  - `bash playbook/tests/test-sync-user-assets.sh`
  - `bash playbook/tests/test-contribution-path.sh`
  - `bash playbook/tests/smoke-test-vim-agent.sh`
  - `bash playbook/tests/test-install-goose-muse-agent.sh`
  - `bash playbook/tests/test-agent-box.sh`
  - `bash playbook/tests/test-muse-goose-delegate.sh`
  - `bash playbook/tests/test-muse-server.sh`
- Run Codex end-to-end checks in a disposable local fixture so parent/submodule setup does not change the live playbook or unrelated repositories.
