# RU1: Default guide lookup path

status: closed
scope: milestones M1–M2

state: Activity complete; reviewing the requested default lookup behavior.

- RU1.1 (user): Allow the find-guide script to be invoked without arguments, assuming `.` when none are supplied. — planned → M3
- RU1.2 (user): Handle errors, including permission issues, silently; return a zero exit code and output a short explanation of the outcome, such as when no guide is found. — planned → M3
- RU1.3 (user): Rename `Paths:` to `For Paths:` and show the path inside the guide home as `Guide location:` (for example, `module/dev-guide.md`); add `-v` to include the absolute guide path for tracing. — planned → M3
