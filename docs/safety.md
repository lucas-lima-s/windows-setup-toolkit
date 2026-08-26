# Safety

What each folder actually touches, so you can decide what to run before you run it. Every
folder is reversible; see each folder's own README for exact revert commands.

## Per-folder blast radius

| Folder | What it writes | Needs admin | Needs reboot | How to revert |
|---|---|---|---|---|
| `01-windows-install` | Nothing at runtime — it's a Windows Setup answer file, used before Windows even exists | N/A (runs during setup) | N/A | Don't use it on the next install |
| `02-system-debloat` | HKLM/HKCU registry (telemetry, ads, Copilot/Widgets) + disables 3 services + ~10 scheduled tasks | Yes (HKLM keys, services, tasks) | No | Re-import from `_backup\`; flip `/Disable` to `/Enable` in the task script |
| `03-gaming-performance` | HKLM `GraphicsDrivers` (GPU Scheduling) + HKCU/HKLM Game DVR keys | Yes (HKLM key) | Yes, for GPU Scheduling | Re-import from `_backup\` |
| `04-security` | HKLM DeviceGuard policy + control keys (turns HVCI/VBS off) | Yes | Yes | Turn Memory Integrity back on in Windows Security, or re-import from `_backup\` |
| `05-privacy` | HKLM/HKCU CapabilityAccessManager (per-category Deny) + DNS settings on every active network interface | Yes (HKLM keys, DNS) | No | Reset each category to Allow; `netsh interface ipv4 set dnsservers ... source=dhcp` |
| `06-ui-tweaks` | HKCU Explorer/Shell/Accessibility keys | No (all HKCU) | No (Explorer restart is enough) | Re-import from `_backup\`, restart Explorer |
| `07-power` | Power plans (`powercfg`) | Yes (creating/activating a plan) | No | `powercfg -restoredefaultschemes` |
| `08-hardware-tuning` | Nothing automatically — BIOS/GPU-vendor-tool changes you make by hand, following its guides | Varies by step | Varies by step | Follow the specific guide's own reversal section |
| `09-cleanup` | Deletes Windows Update cache, runs DISM component cleanup, runs Disk Cleanup, enables Storage Sense | Yes | No | `/ResetBase` (DISM) is irreversible by design but harmless; Storage Sense toggles off in Settings |
| `10-developer` | HKLM AppModelUnlock + FileSystem LongPaths keys | Yes | No | `reg delete` the two keys (see the folder's README) |
| `11-terminal` | Installs software via winget, copies Windows Terminal/PowerShell/VSCode config files, sets ExecutionPolicy | Yes (winget installs, HKLM ExecutionPolicy) | No | Restore from `_backup\`; see the folder's README |
| `99-optional` | Varies per script — RDP server, Hyper-V/WSL features, disabling specific services/tasks/startup entries, or PuTTY sessions | Yes, for every script here | Yes, for the virtualization features script | Each script documents its own reversal in the folder's README |

`apply-all.ps1` covers `02` through `07`, `09`, and `10` (plus the ExecutionPolicy step from
`11`) in one run. `08`, the rest of `11`, and `99` are always opt-in and run on their own.

## What is deliberately excluded, and why

See `optimizations/README.md`'s "What is NOT here (and why)" table — it's the same table,
kept in the folder itself so it travels with the scripts it explains.

## Windows 11 Home vs Pro/Enterprise

Some keys in this package live under `HKLM\SOFTWARE\Policies\Microsoft\...` (the Group Policy
layer). On **Windows 11 Home**, those keys are written but **ignored by the system** (Home
doesn't honor Group Policy). On Pro/Enterprise they work normally. This mainly affects:
- `AllowTelemetry=0`, `AllowNewsAndInterests=0`, `LetAppsRunInBackground=2`
- `DisableSearchBoxSuggestions=1`, `NoAutoRebootWithLoggedOnUsers=1`
- Edge/Chrome enterprise policies
- `99-optional/enable-remote-desktop.bat` (Home does NOT have the RDP server)

It isn't a placebo (the keys work where they're supposed to), it just has no effect on Home.
Most of these have parallel HKCU versions in this package that work on any SKU.
