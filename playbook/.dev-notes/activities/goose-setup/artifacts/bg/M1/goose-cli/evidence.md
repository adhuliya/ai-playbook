# Evidence m1-goose-cli

## Collision check before install
- `command -v goose`: empty. Exit 1
- PATH dirs had no `goose` file. Checked `/opt/homebrew/bin`, `/usr/local/bin`, `~/.local/bin`, `~/.cargo/bin`
- `brew list --formula block-goose-cli`: no keg
- `brew list --formula goose`: no keg
- `brew list --formula goose-lang`: no keg
- `brew info --formula block-goose-cli`: not installed. Conflicts with `goose` and `goose-lang`
- `brew list --cask` before install: `basictex`, `ngrok`

## Install
- Command: `brew install block-goose-cli`
- Exit: 0
- Poured bottle `block-goose-cli` 1.63.0
- Cellar: `/opt/homebrew/Cellar/block-goose-cli/1.63.0` (14 files, 186.1MB)

## After install
- `command -v goose`: `/opt/homebrew/bin/goose`
- `goose --version`: `1.63.0`
- `/opt/homebrew/bin/goose` -> `../Cellar/block-goose-cli/1.63.0/bin/goose`
- `brew list --versions block-goose-cli`: `block-goose-cli 1.63.0`
- Desktop: not installed. `brew list --cask` still `basictex`, `ngrok`. No `Goose.app` or `goose.app` in `/Applications` or `~/Applications`
