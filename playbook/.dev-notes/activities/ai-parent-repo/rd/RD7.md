# RD7: Playbook and module activities have distinct homes

kind: software-interface
- Playbook-only activities live under `playbook/.dev-notes/activities/`. Every activity opened in a parent belongs under that parent's root `.dev-notes/`; child-specific work starts in the project's exclusive parent, and aggregate work starts in an aggregate parent. An aggregate may recommend opening child-specific work in the appropriate exclusive parent. If an activity broadens across projects during replanning, leave its original record in place and recommend creating an aggregate activity; once the new activity is up, recommend deleting the original. Do not move or rewrite the original automatically.
DD: DD1
TC: TC4 (M2), TC8 (M7)
