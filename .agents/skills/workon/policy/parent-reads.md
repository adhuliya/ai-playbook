# Parent reads

For readiness, read metadata only (`test -f`, size, mtime); when the file
is missing, say so. Never read a result body to judge readiness. Size
alone is not Ready. Ready also needs the marker in **Paths and readiness**,
or a completion notice.

When the user asks how an in-flight sub-agent is going, check only the
assigned path, whether the file exists, size, mtime, the ready marker,
whether that process is alive, its CPU and memory, and its command line.
Do not read the transcript, the report body, the command log, or
`sub-agents-log.txt` for that check. Never read a sub-agent transcript.

Read a body only to consume a result: the final file the pipeline step
names, explore reports while you draft, `env.md` only when it says
`blocked`, and `bg/M<n>/slice.md` before splitting that milestone's jobs.
Do not read `sub-agents-log.txt`, job reports, test reports, critic
files, comment job reports, snapshots, or slice directories otherwise.
