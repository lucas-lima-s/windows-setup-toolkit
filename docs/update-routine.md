# Update routine

## Programs (quarterly)

Check versions every 3 months. **Always start with the `manual` entries** — open each one in a
browser before running anything else, since those are the ones a script cannot fetch for you.

Run `tools/Get-Programs.ps1 -ListOnly` first to see every entry and its `urlKind`, then:

- **`evergreen` entries** (the URL always serves the vendor's current build — nothing to check):
  most of `programs.core.json` and `programs.dev.json` fall in this bucket. Just re-download
  when you want the latest build; there's no version to compare first.
- **`pinned` entries** (a specific version + a captured SHA-256 — check before re-downloading):
  DDU, HWMonitor, Adobe Reader, VLC, Stremio (core); .NET SDK, Python 3.14, Python 3.8.10,
  TortoiseGit, PyCharm, Notepad Replacer, IIS Express, VirtualBox, WinSCP, PuTTY, Slack, KeePass
  (dev). Open the vendor page, compare the version against the manifest, and if it's newer:
  download the new file, run `tools/Get-SourceHashes.ps1 -SourceRoot <path-to-your-local-copies>`
  to recompute the SHA-256, and update `version`/`url` by hand if the version-specific URL
  segment changed.
- **`manual` entries** (no automatable URL at all): Microsoft 365, Kaspersky, GPU-Z, and the
  Windows 11 ISO (not tracked as a manifest entry — see the note in `programs.core.json`'s
  `11-office` and `23-kaspersky` entries, and `programs.dev.json`'s `30-gpu-z` entry). These need
  a browser every time, by design — the vendor doesn't offer anything a script could hit
  reliably (a login wall, or a JavaScript-generated time-signed mirror URL).
- **Python 2.7.18 and 3.8.10** get no further updates from upstream — 2.7 reached end-of-life in
  2020, and 3.8 only ships source-only security releases past 3.8.10 (see the `notes` field on
  the `04-python-3.8.10` entry for the source-tarball path if you ever need one of those).

After updating any entry, run the full validation pass:

```powershell
pwsh -NoProfile -File tools/Test-Manifest.ps1
pwsh -NoProfile -File tools/New-ManifestReport.ps1
```

`New-ManifestReport.ps1` (without `-Check`) regenerates `docs/*.md` from the updated JSON, so the
docs never drift out of sync with the manifests.

## Drivers (Dell laptops, quarterly or after a Windows reinstall)

For each entry in `drivers.dell-g15-5525.json` and `drivers.dell-g15-5530.json`:

1. Open the entry's `url` (a Dell `driversdetails?driverid=...` page, or the product driver list
   for BIOS since its `driverid` changes every release).
2. Compare the version shown there against the manifest's `version` field.
3. If it's newer, download it, update the `version` field, and re-run
   `tools/New-ManifestReport.ps1` to regenerate `docs/drivers.md`.
4. **Update the BIOS first** — some chipset/Management Engine updates require a newer BIOS to
   install at all.

Components Dell tends to lag behind the component vendor on — check the vendor's own page if
the Dell package looks stale (both driver manifests' appendix in `docs/drivers.md` names the
specific vendor URL for each platform).

For the desktop AM4 build (`drivers.desktop-am4.json`), every entry is `evergreen` (a vendor
page, not a versioned asset) — there's no version to compare, just re-download from the linked
page when you want the current build.
