# Vendored Vim plugins

`vim-gitgutter` comes from https://github.com/airblade/vim-gitgutter, revision `90b75207bd9b55d8ac4af15f72b4e935462014d0`. Its upstream licence and README are in the plugin directory.

To refresh, clone the upstream repository into a temporary directory, select a reviewed revision, and replace the vendored `autoload`, `doc`, `plugin`, `README.mkd`, and `LICENCE` with that revision's copies. Update the revision above. Check Vim loads the plugin after an isolated sync and verify the Git gutter signs on a modified tracked file. Sync reconciles removed files in the installed tree.

`blamer.nvim` comes from https://github.com/z4p5a9/blamer.nvim, revision `e0d43c11697300eb68f00d69df8b87deb0bf52dc`. Its upstream license and README are in the plugin directory.

To refresh it, clone that repository into a temporary directory, select a reviewed revision, and replace its vendored `autoload`, `plugin`, `README.md`, and `LICENSE`. Update the revision above, then run `bash playbook/tests/test-vim-package.sh` from the repository root. Check blame display in a tracked file and use `:BlamerToggle` to hide or show it.
