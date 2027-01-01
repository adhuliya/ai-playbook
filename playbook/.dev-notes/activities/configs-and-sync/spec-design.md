# Design

The machine profile defines the desired installed tree and host pointers. Sync builds and validates that desired state before reconciling `~/.playbook`, then updates host source blocks. Directory and file mappings can overlap when they agree; conflicting mappings must fail before cleanup. Profile switching reconciles to the newly selected profile. Other destinations retain existing conflict behavior.

Tool folders contain entry configs and companions. Vim uses vendored packages and its own loader path. Blamer starts enabled and retains its upstream toggle. A shared agent runner selects a provider and adapts requests and output for Vim and zsh; both retain review before applying results.
