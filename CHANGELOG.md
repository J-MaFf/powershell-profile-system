# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Changed

- The beads sync remote in `.beads/config.yaml` now uses HTTPS instead of SSH, so new clones sync without an SSH key ([#37](https://github.com/J-MaFf/powershell-profile-system/issues/37)).

## [1.1.2] - 2026-12-24

### Fixed

- Stopped the profile breaking SFTP and SCP when PowerShell is the OpenSSH default shell: when sshd runs a command, `PSProfile.ps1` loads the modules without printing to stdout, and the daily update check is skipped. Interactive SSH sessions and local shells keep their messages ([#33](https://github.com/J-MaFf/powershell-profile-system/issues/33)).
- The warning for a module that fails to load now names the module ([#33](https://github.com/J-MaFf/powershell-profile-system/issues/33)).

## [1.1.1] - 2026-12-24

### Fixed

- Stopped the update check adding a hidden "Cannot find a variable with the name 'psEditor'" error to `$Error` on every shell start outside VS Code ([#29](https://github.com/J-MaFf/powershell-profile-system/issues/29)).

### Added
- Adopted beads (bd) for AI task tracking: Dolt-only sync, CLAUDE.md/AGENTS.md guidance, `bd prime` hooks ([#28](https://github.com/J-MaFf/powershell-profile-system/pull/28))

## [1.1.0] - 2026-11-12

### Removed

- The 1Password mode-switching functions `Use-ServiceAccount`, `Use-RegularAccount` and `Get-1PasswordMode`, the `PSPROFILE_OP_SERVICE_TOKEN_REF` variable they used, and their README sections and `Setup.ps1` hint ([#24](https://github.com/J-MaFf/powershell-profile-system/issues/24)). `op-secret` (the `1password-secrets` skill) resolves credentials from both the personal and work service accounts and replaces them.

## [1.0.1] - 2026-11-11

### Changed

- `Use-ServiceAccount` now reads the 1Password reference for the service account token from the `PSPROFILE_OP_SERVICE_TOKEN_REF` environment variable instead of a hard-coded `op://` path, and stops with a clear message when it is unset. Machines that call `Use-ServiceAccount` without `-Token` must set the variable ([#16](https://github.com/J-MaFf/powershell-profile-system/issues/16)).

### Added

- `docs/ps-cheat-sheet.md`: an everyday PowerShell quick reference, moved here from a loose local folder and linked from the README's new Reference section ([#19](https://github.com/J-MaFf/powershell-profile-system/issues/19)).

- merge-gate caller (`.github/workflows/merge-gate.yml`): the required check that keeps the claude-sandbox App from merging its own PRs; logic in the reusable J-MaFf/.github merge-gate.yml.

## [1.0.0] - 2026-10-10

### Changed

- Installs now update from tagged GitHub releases instead of running `git fetch` + `git pull origin main` on every shell start ([#13](https://github.com/J-MaFf/powershell-profile-system/issues/13)): `$PROFILE` runs the new `Update-ProfileSystem.ps1`, which at most once a day (never in VS Code, never in a git clone, off with `PSPROFILE_NO_UPDATE`) runs J-MaFf/release-kit's `Update-FromGitHubRelease` to replace only the files whose SHA-256 differs from the release manifest, each checked before any is replaced. A failed check keeps the installed files and prints one line.
- `Setup.ps1` installs the latest release by default, with no git needed: it checks the release's updater against the manifest before running it, and with `-Force` it downloads and checks before removing the old installation. `-Git` keeps the clone-based install for a development machine ([#13](https://github.com/J-MaFf/powershell-profile-system/issues/13)).
- The README one-liner installs from `releases/latest/download/Setup.ps1` (saved to a file first, since GitHub serves release files as binary) instead of raw `main` ([#13](https://github.com/J-MaFf/powershell-profile-system/issues/13)).
- `claude.yml` and the Windows lint steps in `windows-tests.yml` now call the shared reusable workflows in [J-MaFf/.github](https://github.com/J-MaFf/.github) instead of carrying their own copies; `windows-tests.yml` now has a `lint` job (shared ps-lint caller) plus a local `validate` job keeping the module-manifest validation and `PSProfile.ps1` smoke test ([#11](https://github.com/J-MaFf/powershell-profile-system/pull/11))

### Added

- Added releases: a `vX.Y.Z` tag publishes the install's files, a SHA-256 `release-manifest.json` and an attestation for each through `J-MaFf/release-kit/.github/workflows/release.yml@v1` ([#14](https://github.com/J-MaFf/powershell-profile-system/pull/14))
- Added Pester tests for the update check (`tests/Update-ProfileSystem.Tests.ps1`) and a `pester` CI job ([#14](https://github.com/J-MaFf/powershell-profile-system/pull/14))
- Added Windows CI workflow (`windows-tests.yml`) on the self-hosted runner: parse check for all `.ps1`/`.psm1` files, PSScriptAnalyzer (fails on Error severity only), `Test-ModuleManifest` + `Import-Module` for both module manifests, and a `PSProfile.ps1` dot-source smoke test in a fresh `pwsh -NoProfile` process ([#9](https://github.com/J-MaFf/powershell-profile-system/pull/9))
- Added `STATUS.md` and `CHANGELOG.md` project documentation ([#9](https://github.com/J-MaFf/powershell-profile-system/pull/9))
