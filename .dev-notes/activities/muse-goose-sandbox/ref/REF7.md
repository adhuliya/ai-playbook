# REF7: Docker Desktop and bind-mount behavior

- source: https://docs.docker.com/engine/storage/bind-mounts/
- source: https://docs.docker.com/desktop/setup/install/mac-permission-requirements/
- establishes: `--mount type=bind` supports explicit read-only/read-write mounts; Docker Desktop shares selected host paths with its VM. Access to the daemon socket lets a client request host bind mounts, so Docker mode is an explicit exception to the host box.
- verified locally: Docker context points to `~/.docker/run/docker.sock`, `alpine:3.16.3` is cached, and no containers were running.
