# STATUS

## What This Is

A PowerShell profile management system: a core profile (`PSProfile.ps1`) that loads two utility modules (ActiveDirectoryUtils, PersonalUtils), and a `Setup.ps1` installer that wires the profile into `$PROFILE` on a new machine. Installs update themselves from tagged GitHub releases, checked file by file against a SHA-256 manifest, through J-MaFf/release-kit's shared updater.

## Current State — 2026-12-24

Working profile system; Windows CI validates every change on the self-hosted runner. Installs update from tagged releases instead of `git pull` on every start ([#13](https://github.com/J-MaFf/powershell-profile-system/issues/13), [#14](https://github.com/J-MaFf/powershell-profile-system/pull/14)); `v1.0.0` is the first release; `v1.0.1` moved the `Use-ServiceAccount` token reference into `PSPROFILE_OP_SERVICE_TOKEN_REF`; `v1.1.0` retires the 1Password mode-switching functions; `v1.1.1` stops the update check leaving a hidden `psEditor` error in `$Error`; `v1.1.2` keeps the profile silent when sshd runs a command, so SFTP and SCP work. Existing git-based installs keep pulling `main` until they are reinstalled with `Setup.ps1 -Force`.

### Components

| File | Description |
| --- | --- |
| `PSProfile.ps1` | Core profile: module auto-loading, VS Code-aware output, no output when sshd runs a command (SFTP, SCP) |
| `Update-ProfileSystem.ps1` | Run by `$PROFILE` before `PSProfile.ps1`: at most once a day (not in VS Code, not when sshd runs a command, not in a git clone, not with `PSPROFILE_NO_UPDATE`) updates the install from the newest release; never stops the profile loading; `-Force` checks now |
| `tools/Update-FromGitHubRelease.ps1` | The updater, copied unchanged from [J-MaFf/release-kit](https://github.com/J-MaFf/release-kit): manifest, hash compare, checked downloads, swap with rollback |
| `Setup.ps1` | New-machine installer: installs the latest release (default; checks the updater against the manifest first) or clones with `-Git`, and overwrites `$PROFILE` (never run in CI) |
| `modules/ActiveDirectoryUtils/` | AD helper module (`Get-ADUserInfo`, `Get-ADGroupMembers`, `Test-ADConnection`) |
| `modules/PersonalUtils/` | Personal utility module (`Get-SystemInfo`, `Start-ElevatedProcess`, `Test-Port`) |
| `docs/ps-cheat-sheet.md` | PowerShell quick reference (docs only; not part of a release install) |
| `tests/PSProfile.Tests.ps1` | Pester tests of what the profile prints, in a new `pwsh` with a stand-in module |
| `tests/Update-ProfileSystem.Tests.ps1` | Pester tests of the update check with a stand-in updater (no network) |
| `.github/workflows/release.yml` | On a `vX.Y.Z` tag, publishes the install's files, `release-manifest.json` and attestations through `J-MaFf/release-kit/.github/workflows/release.yml@v1` |
| `.github/workflows/windows-tests.yml` | CI: a `lint` job calling the shared reusable `ps-lint.yml` in [J-MaFf/.github](https://github.com/J-MaFf/.github), a `pester` job on ubuntu, and a local `validate` job on the self-hosted runner (manifest validation + import, profile smoke test) |

### Resolved Issues

| Issue | Description | PR |
| --- | --- | --- |
| [#8](https://github.com/J-MaFf/powershell-profile-system/issues/8) | Add Windows CI (validate modules + profile smoke test) on the self-hosted runner | [#9](https://github.com/J-MaFf/powershell-profile-system/pull/9) |
| [#10](https://github.com/J-MaFf/powershell-profile-system/issues/10) | Adopt shared reusable workflows (`claude.yml`, `ps-lint.yml`) from J-MaFf/.github | [#11](https://github.com/J-MaFf/powershell-profile-system/pull/11) |
| [#13](https://github.com/J-MaFf/powershell-profile-system/issues/13) | Update from attested releases instead of git pull on every start | [#14](https://github.com/J-MaFf/powershell-profile-system/pull/14) |
| [#16](https://github.com/J-MaFf/powershell-profile-system/issues/16) | Remove the hard-coded 1Password item ID from `PSProfile.ps1` (now `PSPROFILE_OP_SERVICE_TOKEN_REF`) | [#21](https://github.com/J-MaFf/powershell-profile-system/pull/21) |
| [#24](https://github.com/J-MaFf/powershell-profile-system/issues/24) | Retire `Use-ServiceAccount`, `Use-RegularAccount`, `Get-1PasswordMode` and `PSPROFILE_OP_SERVICE_TOKEN_REF` (replaced by `op-secret`) | [#25](https://github.com/J-MaFf/powershell-profile-system/pull/25) |
| [#29](https://github.com/J-MaFf/powershell-profile-system/issues/29) | Update check left a hidden `psEditor` error on every shell start | [#30](https://github.com/J-MaFf/powershell-profile-system/pull/30) |
| [#33](https://github.com/J-MaFf/powershell-profile-system/issues/33) | Profile output broke SFTP and SCP when PowerShell is the SSH default shell | [#34](https://github.com/J-MaFf/powershell-profile-system/pull/34) |

### Open Issues

None.

## Natural Next Steps

- Reinstall each machine with `Setup.ps1 -Force` (README "Moving an existing git-based install to releases") to move it off `git pull` onto releases.
- When J-MaFf/release-kit releases a newer updater, copy its `Update-FromGitHubRelease.ps1` asset over `tools/Update-FromGitHubRelease.ps1` and release.
- Add Pester tests for the module functions (CI tests only the update check and the profile output today)
- Fix the `$IsVSCode` referenced-before-assignment warning in `PSProfile.ps1` flagged by PSScriptAnalyzer
- Add a `required_status_checks` rule for the Windows Tests workflow once it has a track record

## Prerequisites to Run

- Windows with PowerShell 7+ (`pwsh`) or Windows PowerShell 5.1
- Run `Setup.ps1` to install the profile (overwrites `$PROFILE` — see README)
- Optional at runtime: 1Password CLI (`op`) and RSAT for the AD module — both guarded at call time
