# windows-setup-toolkit

A binary-free Windows 11 setup and optimization toolkit: numbered, reversible tweak scripts for
debloat/gaming/privacy/power/developer settings, plus a manifest of every program and driver
this kit installs — official vendor URL, version, and SHA-256 where the URL is version-pinned —
so the repo ships zero installers and still tells `tools/Get-Programs.ps1` exactly what to fetch
and verify.

> ⚠️ **At your own risk, no warranty.** These scripts modify the registry, disable Windows
> services, and can permanently delete Windows component-store data (`DISM /ResetBase`). Run
> them on a machine you're prepared to reinstall if something goes wrong, read the README in
> each folder before applying it, and keep the automatic `_backup\` folder around until you're
> sure you don't need to revert. There is no warranty of any kind — see `LICENSE`.

## What is NOT in this repo

No `.exe`, `.msi`, `.msix`, `.zip`, `.7z`, `.iso`, `.pdf`, `.icm`, or `.pdb` file is tracked here
— ever. The source this kit was built from carried about 22 GB of installers and drivers; all of
that becomes a manifest entry instead (`manifests/*.json`): a vendor URL, a version, and a
SHA-256 hash for anything with a version-pinned URL. `tools/Get-Programs.ps1` reads those
manifests and does the actual downloading, verifying each checksum as it goes. This keeps the
repo under 3 MB and means every binary you end up running came straight from the vendor, not
from a fork of this repo.

## Quick start

This toolkit has two independent halves — the program/driver manifests, and the Windows tweak
scripts — and each has its own dry-run entry point:

```powershell
# See every program/driver/Store-app entry this kit knows about, with no downloads
pwsh -NoProfile -File tools/Get-Programs.ps1 -ListOnly

# See every registry/script step apply-all.ps1 would run, with nothing actually applied
pwsh -NoProfile -File optimizations/apply-all.ps1 -DryRun
```

Once you've read the relevant README and are ready to apply something for real, drop `-DryRun`
(and `-ListOnly`) and run it from an elevated shell.

## Repo map

```
windows-setup-toolkit/
  manifests/          Program, driver, and Store-app manifests (JSON) + their schema
  docs/                Generated tables (programs.md, drivers.md, store-apps.md) + safety.md, update-routine.md
  tools/               Manifest tooling: render docs, validate, download, check links, scan for private data
  optimizations/       The numbered tweak scripts (01-windows-install through 99-optional)
  bin/                 term.cmd - open Windows Terminal in the current Explorer folder
```

## Programs (excerpt)

Full tables, with every URL and checksum, live in `docs/programs.md`, `docs/drivers.md`, and
`docs/store-apps.md` — generated straight from the JSON manifests, so they can't drift out of
sync. A short excerpt of the core list:

| Name | Version | urlKind |
|---|---|---|
| 7-Zip | 26.01 | evergreen |
| Visual Studio Code | 1.121.0 | evergreen |
| VLC media player | 3.0.23 | pinned |
| Git for Windows | 2.54.0 | evergreen |

`urlKind` meaning: `pinned` = a versioned URL with a captured SHA-256; `evergreen` = a stable
URL that always serves the vendor's current build (no hash recorded, since it would go stale);
`manual` = no direct download exists (login wall, JavaScript-generated mirror, etc.).

## The optimization scripts

`optimizations/apply-all.ps1` runs the numbered folders (`02` through `10`) in order, with an
automatic registry backup first and a validation checklist at the end. `08-hardware-tuning`,
`11-terminal`, and `99-optional` are opt-in and never run automatically — see
`optimizations/README.md` for the full flow and `docs/safety.md` for exactly what each folder
writes, whether it needs admin, and how to revert it.

## Reversal

Every folder is reversible. `apply-all.ps1` backs up the registry keys it's about to touch into
`optimizations/_backup\` before changing anything, and each folder's own README documents its
specific revert commands. The short version:

```powershell
Get-ChildItem optimizations\_backup\*.reg | ForEach-Object { reg.exe import $_.FullName }
powercfg -restoredefaultschemes
```

See `docs/safety.md` for the full per-folder reversal table.

## License

MIT — see `LICENSE`.
