# RD5: Smoke-test Docker through the box

## Requirement
Provide a simple opt-in Docker Desktop smoke test for projects that use containers.

## Acceptance
- Use an already cached image and temporary fixture files so the test needs no network pull or project data.
- Mount the fixture input read-only and a temporary output location read-write; verify the container can read input and write output.
- Start with a simple, somewhat permissive Docker policy that supports common project workflows; document it as a baseline for iterative tightening.
- Clean up temporary files and container artifacts, and document that Docker daemon access can expose any host path mounted into a container.

DD: DD4
TC: TC5 (M5)
Revision: replan
