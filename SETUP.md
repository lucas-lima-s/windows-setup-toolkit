# Setup

This repo has no build step and no package to install — it is PowerShell scripts, `.reg`/`.bat`
files, and JSON manifests, read and run in place. This file covers the environment you need to
run the tooling and the tweak scripts, and the handful of settings you can override.

## Requirements

- **Windows 11** (Home or Pro — see the GPO caveat in `docs/safety.md` for Home). The optimization
  scripts and driver manifests target Windows 11 specifically; running them on Windows 10 is
  untested.
- **PowerShell 7+** (`pwsh`), not Windows PowerShell 5.1. Every script starts with
  `#Requires -Version 7.0`. Windows 11 does not ship `pwsh` by default —
  `winget install --id Microsoft.PowerShell` or https://github.com/PowerShell/PowerShell/releases.
- **git**, to clone the repo and for the tools that call `git ls-files` (`Test-NoPrivateData.ps1`,
  the CI residue checks).
- **PSScriptAnalyzer**, only if you want to run the same lint CI runs:
  `Install-Module PSScriptAnalyzer -Scope CurrentUser -Force`.

Nothing else is required to read the manifests or run any script in `-DryRun`/`-ListOnly` mode.

## Environment variables

Everything here is optional; unset means "skip the step that needs it," never a hard failure.

| Variable | Used by | Purpose |
|---|---|---|
| `GIT_USER_NAME` | `optimizations/99-optional/setup-wsl.sh` | Sets `git config --global user.name` inside the WSL distro the script provisions. Skipped silently if unset. |
| `GIT_USER_EMAIL` | `optimizations/99-optional/setup-wsl.sh` | Same, for `user.email`. |

`optimizations/99-optional/.env.example` documents both keys; copy it to a gitignored `.env` next
to `setup-wsl.sh` and source it before running the script, or export the variables directly in
your shell.

## Configuration files

- **`optimizations/99-optional/hosts.csv`** (gitignored): input for `New-PuttySessions.ps1`. Copy
  `hosts.example.csv`, fill in your own hosts, and it is never committed.
- **`PSScriptAnalyzerSettings.psd1`**: lint rule set used by CI and by running
  `Invoke-ScriptAnalyzer -Path . -Recurse -Settings ./PSScriptAnalyzerSettings.psd1` locally. Two
  rules are intentionally excluded, with the reason documented inline in the file.
- **`.gitleaks.toml`**: allowlist for known-benign high-entropy/pattern matches this repo is full
  of by nature (registry value names, SHA-256 checksums the manifests are built around, Windows
  component identifiers). See the comments in that file for what each entry is and why it is
  there.

## Running the tooling locally

No network access is required for the manifest/validation tools except
`tools/Test-ManifestLinks.ps1` (checks every manifest URL over HTTP) and
`tools/Get-Programs.ps1` without `-ListOnly` (actually downloads).

```powershell
# Validate every manifest against the schema and the cross-field rules
pwsh -NoProfile -File tools/Test-Manifest.ps1

# Regenerate docs/*.md from the manifests (or -Check to verify they already match)
pwsh -NoProfile -File tools/New-ManifestReport.ps1
pwsh -NoProfile -File tools/New-ManifestReport.ps1 -Check

# List what Get-Programs.ps1 would download, with no network calls
pwsh -NoProfile -File tools/Get-Programs.ps1 -ListOnly

# Scan every tracked file for the private-data denylist
pwsh -NoProfile -File tools/Test-NoPrivateData.ps1

# Preview every optimization step apply-all.ps1 would run, without touching the system
pwsh -NoProfile -File optimizations/apply-all.ps1 -DryRun
```

## Refreshing checksums against a private source folder

`tools/Get-SourceHashes.ps1 -SourceRoot <path>` is the one tool meant to be run against a local,
untracked folder of downloaded installers — it patches `sha256`/`sha256CapturedOn` for `pinned`
entries and nothing else. `<path>` is a parameter you supply at the command line; it is never
read from an environment variable or committed anywhere.

## CI

`.github/workflows/ci.yml` runs on `windows-2022` and `windows-2025` GitHub-hosted runners (both
ship PowerShell 7 out of the box — nothing to install beyond `PSScriptAnalyzer`). It needs no
secrets and no external service access for the required job; the weekly `link-check` job needs
outbound HTTPS to every vendor URL in the manifests and is allowed to fail without blocking a PR.
