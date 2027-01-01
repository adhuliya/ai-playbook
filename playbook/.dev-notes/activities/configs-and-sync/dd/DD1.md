# DD1: Profile reconciliation

The selected profile determines the desired contents of `~/.playbook`. Validate all inputs and overlapping mappings before deletion; identical overlaps are allowed and conflicting ones fail. Reconcile new, changed, and removed files, skipping identical files. Keep source-block handling outside the owned tree and existing behavior for other destinations. Profile switches remove no-longer-selected owned files. (DC01)
