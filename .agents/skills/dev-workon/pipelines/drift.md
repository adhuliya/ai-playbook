# Drift (`fix-activity`)

One drift scanner collects and does not judge. Input (pasted by the
parent): the drift scope (paths or areas, or `all`), `base-branch`, each
milestone with its paths and evidence commands, paths cited in
`spec-design.md` and the referenced `REF<n>` units, and the Setup
build and test commands.

1. Delete the old `fix/drift.md` and `fix/drift/` (keep `fix/review/`).
   Launch the scanner.
2. If `status` is `Paused`, prompt `resume-work` and stop (**Inflight
   pipelines**). Ready → the parent Reads only `fix/drift.md`
   (`fix-activity` step B).
