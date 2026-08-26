# unattend-recipe.md

`autounattend.xml` in this folder is intentionally minimal: locale, the Windows 11 hardware-check
bypass, a generic local account, and nothing else. It gets you an unattended install with no
telemetry-of-choices baked in and no third-party script running during setup.

If you want a richer answer file — debloat during setup, a specific taskbar layout, dark theme,
classic context menu, disabled Recall/Copilot, and so on — build one with the public generator
at **https://schneegans.de/windows/unattend-generator/** instead of hand-editing XML. It is a
static page (no data leaves your browser) that turns a form into a valid `autounattend.xml`.

## Options this toolkit recommends, if you use the generator

These mirror choices already made elsewhere in this package, so applying them at install time
just means `apply-all.ps1` has less work to do afterward:

| Generator option | Value | Why |
|---|---|---|
| `BypassRequirementsCheck` / `BypassNetworkCheck` | On | Same bypass this file's `LabConfig` keys implement; the generator's version also covers older machines this file may miss. |
| `ComputerNameMode` | Random or your own | Avoid a name that leaks a machine's role or owner. |
| `UserAccountMode` | Unattended, local | No Microsoft account prompt during OOBE. |
| `HideTaskViewButton`, `TaskbarIconsMode` | Empty / hidden | Matches `06-ui-tweaks/explorer.reg`. |
| `DisableWidgets`, `DisableBingResults` | On | Matches `02-system-debloat/copilot-widgets.reg`. |
| `ColorMode` / `SystemColorTheme` / `AppsColorTheme` | Dark | Matches `06-ui-tweaks/explorer.reg`. |
| `Remove*` app list | Whatever you never use | Matches the spirit of `02-system-debloat`, just applied before first boot instead of after. |
| `DisableSmartScreen` | **Off** (leave unchecked) | See the note below — do not disable Edge SmartScreen. |
| `AllowPowerShellScripts` | On, but do not paste a third-party payload | Keep the generated file's `SetupComplete.ps1`/`FirstLogon` scripts to Microsoft-documented tweaks only. |

## What not to carry over

Do not check `DisableUac` or `DisableSac` in the generator. Disabling UAC during unattended setup
is a common "debloat" recommendation that this toolkit deliberately does not ship, in setup or
anywhere else — it is a real attack-surface trade for a convenience this package does not need.

Do not check `DisableSmartScreen`. An earlier draft of this file disabled Edge's SmartScreen
(`SmartScreenEnabled=0`, `SmartScreenPuaEnabled=0`) while its own README claimed SmartScreen
had been left alone — a real inconsistency between doc and script, not a style choice. The file
in this folder now matches its own documentation: SmartScreen stays on.

## How to use either version

1. Generate or hand-edit the answer file, then copy it to the **root** of a Windows 11 install
   USB (same folder as `setup.exe`) — build the USB with Rufus (`programs.dev.json`, id
   `33-rufus`) or Ventoy.
2. Boot from the USB. Setup detects `autounattend.xml` automatically and skips every question it
   answers.
3. After Windows is installed, run `optimizations/apply-all.ps1` from an elevated shell to apply
   the rest of this package.
