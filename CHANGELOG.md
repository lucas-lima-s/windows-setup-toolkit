# Changelog

All notable changes to this project are documented in this file. Format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/); this project does not yet follow
semantic versioning tags — entries are grouped by date until the first tagged release.

## [Unreleased]

### Added

- Initial public release: numbered, reversible Windows 11 optimization scripts
  (`optimizations/01-windows-install` through `99-optional`).
- Binary-free program, driver, and Microsoft Store app manifests (`manifests/*.json`) with a
  JSON Schema and cross-field validation (`tools/Test-Manifest.ps1`).
- Manifest tooling: `New-ManifestReport.ps1` (renders `docs/*.md` from the JSON, `-Check` mode
  for CI drift detection), `Get-Programs.ps1` (download + checksum verification, `-ListOnly`
  dry-run), `Get-SourceHashes.ps1` (local checksum capture against a private source folder),
  `Test-ManifestLinks.ps1` (best-effort link health, scheduled and non-blocking),
  `Test-NoPrivateData.ps1` (denylist scan over every tracked file).
- `optimizations/apply-all.ps1`: auto-elevating orchestrator with `-DryRun`, `-Unattended`,
  `-MachineType`, `-HeavyCleanup`, and `-RebootWhenDone`, a pre-flight that fails fast on any
  missing referenced file, and a post-apply validation checklist.
- CI (`.github/workflows/ci.yml`): manifest validation, docs-drift check, PSScriptAnalyzer,
  dry-run proof for both machine types, and a Portuguese-residue check, matrixed across
  `windows-2022` and `windows-2025`; a separate scheduled, non-blocking manifest-link-check job.
- `docs/safety.md`, `docs/update-routine.md`: per-folder blast-radius reference and the
  quarterly manifest/driver refresh routine.
- `SETUP.md`, `CONTRIBUTING.md` (this repo's own contributor docs).

[Unreleased]: https://github.com/lucas-lima-s/windows-setup-toolkit/commits/main
