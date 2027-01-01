# RD2: Reconcile installed configs

Sync changed and new config files on an ordinary run, skip unchanged copies, and remove obsolete installed files as needed. The user authorizes treating `~/.playbook` and its contents as owned by sync. Repeated runs reach the same state. Preserve local content in machine files outside that directory while maintaining their source blocks. Define how selected profiles and profile changes determine the desired installed state.

DD: DD1
TC: TC1 (M1), TC2 (M1)
