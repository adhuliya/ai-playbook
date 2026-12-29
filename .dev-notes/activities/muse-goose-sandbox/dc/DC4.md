# DC4: Docker support

- choice: Explicit Docker mode and smoke test with temporary fixtures; begin with a useful permissive baseline and improve over time.
- alternatives: Exclude Docker; attempt strict daemon isolation immediately.
- rationale: User projects need containers; a small baseline test is useful, while Docker daemon/bind mounts can cross the host box boundary.
- replaces: none
