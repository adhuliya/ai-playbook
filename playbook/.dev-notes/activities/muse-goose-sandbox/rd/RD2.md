# RD2: Manage the local llama-server

## Requirement
Provide a local script to start, inspect, configure, restart, and stop the Muse llama-server without managing unrelated processes.

## Acceptance
- Support a one-slot 64K mode and the tested two-slot 128K mode.
- Report readiness from the configured local health endpoint.
- Stop or restart only a server process started by this manager; keep PID, log, and configuration state outside tracked files.

DD: none
TC: TC2 (M4)
Revision: none
