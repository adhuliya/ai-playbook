# Muse llama-server manager

`muse-server.sh` controls the local `llama-server` process it starts. It binds to `127.0.0.1`; the manager stores config, PID identity, and logs under `${XDG_STATE_HOME:-$HOME/.local/state}/muse-server`.

```sh
playbook/scripts/fetch-muse-glimmer-1.5.sh
playbook/scripts/local-agents/muse-server.sh configure --slots 1 --port 8080 --model-dir "$HOME/.local/share/models/muse-glimmer-1.5"
playbook/scripts/local-agents/muse-server.sh start
playbook/scripts/local-agents/muse-server.sh status
playbook/scripts/local-agents/muse-server.sh restart
tail -f "$HOME/.local/state/muse-server/server.log"
playbook/scripts/local-agents/muse-server.sh stop
```

One slot uses 64K context; two slots configure 128K total context:

```sh
playbook/scripts/local-agents/muse-server.sh configure --slots 2 --port 8080 --model-dir "$HOME/.local/share/models/muse-glimmer-1.5"
```

`start` checks the model and DFlash2 files, launches with the existing text-only Muse settings, and waits up to two minutes for `/health` and the expected listening PID. `stop` sends `TERM` only if both the saved PID and process start time still match; it leaves a mismatched process untouched. `restart` uses the same ownership check. State files stay outside the repository and are created with owner-only access.

Set `LLAMA_SERVER_BIN` to use a non-PATH server binary. `XDG_STATE_HOME` can relocate state. The test suite uses a temporary fake server rather than loading the large model; it checks process ownership, health, start, restart, and stop behavior.
