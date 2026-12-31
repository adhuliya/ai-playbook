# SandVault removal notes

SandVault remains installed until you remove its profiles. The host uninstaller refuses to continue while any profile exists because removing profiles permanently deletes their sandbox accounts and homes.

1. Review the profiles first with `sv2 profile list`. This Mac currently lists `default`, `muserepo`, and `museworkspace`.
2. Remove only profiles you no longer need: `sv2 profile remove NAME`. This deletes that profile's sandbox account/home. Preserve or copy out any data you want before running it.
3. Once no profiles remain, run `sv2 host uninstall` and enter your Mac password when prompted. Do not use `--all-profiles` unless you have reviewed and intend to delete every profile at once.
4. Remove the Homebrew package with `brew uninstall sandvault`.
5. Verify with `command -v sv2` and `brew list --versions sandvault`; both should report that SandVault is absent.

The old SandVault recipes under `playbook/configs/sandvault2/` and `playbook/scripts/sandvault2/` are historical and are not needed by agent-box, Goose, Codex, or Docker.
