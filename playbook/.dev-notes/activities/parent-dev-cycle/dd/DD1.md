# DD1: Separate parent coordination from activity lifecycle

`dev-parent` owns parent topology and every branch/workset operation. Its entrypoint stays thin and dispatches to focused command cards; cards name the helper and policy files needed for that operation. Reusable Git and marker logic belongs in skill-local scripts so command prose does not duplicate state checks.

The aggregate root owns the coordinated workset because it is the only layer that can describe all nested participant paths and parent gitlinks. A workset is intent and history; preflight refreshes actual state from each repository. Apply changes only reviewed participants and stops on dirty, divergent, conflicting, or unexpectedly missing prior-branch state. Existing branch reuse on activity resume is the default; branch replacement requires confirmed merge and deletion.

`dev-workon` keeps activity ownership and lifecycle independent. It uses the validated parent kind only to select activity home and to provide optional aggregate-specific context. It does not require `dev-parent`, create branch state, find the workset by filename, or add fields to activity records.

This boundary supports the requirements while keeping natural target resolution available through root guidance and keeping ordinary repositories portable.

Workset intent uses a fenced Git-config text block; refreshed Git observations use a separate readable text block. Bash helpers parse the intent through Git and use portable utility fallbacks (DC02).

DC: DC01, DC02
