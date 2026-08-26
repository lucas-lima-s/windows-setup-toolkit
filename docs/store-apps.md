# Microsoft Store apps

Generated from `manifests/store-apps.json` (table) plus `manifests/appendix/store-apps.md` (the two reference-only lists) by `tools/New-ManifestReport.ps1`.

## Install on any machine

These have a stable Microsoft Store product ID and make sense on any Windows 11 install:

| Name | Store ID | URL | Notes |
|---|---|---|---|
| Dolby Access | `9N0866FS04W8` | https://apps.microsoft.com/detail/9N0866FS04W8 | Companion app for Dolby Atmos-capable audio hardware. |
| PowerShell 7+ | `9MZ1SNWT0N5D` | https://apps.microsoft.com/detail/9MZ1SNWT0N5D |  |
| Windows Terminal | `9N0DX20HK701` | https://apps.microsoft.com/detail/9N0DX20HK701 |  |
| WhatsApp Beta | `9NBDXK71NK08` | https://apps.microsoft.com/detail/9NBDXK71NK08 |  |
| Windows Notepad | `9MSMLRH6LZF3` | https://apps.microsoft.com/detail/9MSMLRH6LZF3 |  |
| Microsoft Teams | `XP8BT8DW290MPQ` | https://apps.microsoft.com/detail/XP8BT8DW290MPQ |  |
| PowerToys | `XP89DCGQ3K6VLD` | https://apps.microsoft.com/detail/XP89DCGQ3K6VLD |  |

### OEM / device-specific — install only if you own the hardware

These live in the Microsoft Store but only make sense on the matching hardware, so they are not tracked as manifest entries with a fixed Store ID (the right package depends on the exact OEM SKU):

| App | Install it if you have |
|---|---|
| ASUS Astro Command Center | An ASUS ROG/TUF laptop or motherboard with Aura/Armoury peripherals |
| DTS Custom | A laptop with a DTS audio license (search the Store for your exact OEM variant) |
| LG Monitor App (OnScreen Control companion) | An LG monitor with Store-based control support |
| Realtek Audio Control | A desktop or laptop using Realtek's UWP audio control panel instead of the legacy Realtek Console |
| Galaxy Buds | Samsung Galaxy Buds earphones |
| NVIDIA Control Panel | An NVIDIA GPU on a system where the legacy desktop Control Panel is not installed |

### Windows inbox packages

These ship with Windows itself on most installs and rarely need a manual install — listed here for reference when auditing what is present on a machine, not as something to install.

Optional Microsoft utility apps (worth reinstalling manually if you removed them): Windows Terminal (`Microsoft.WindowsTerminal`), PowerShell 7+ (`Microsoft.PowerShell`), Dev Home (`Microsoft.Windows.DevHome`), Quick Assist (`MicrosoftCorporationII.QuickAssist`), WSL (`MicrosoftCorporationII.WindowsSubsystemForLinux`), Xbox app (`Microsoft.GamingApp`), Clipchamp (`Clipchamp.Clipchamp`), Paint (`Microsoft.Paint`), Notepad (`Microsoft.WindowsNotepad`), Snipping Tool (`Microsoft.ScreenSketch`), Calculator (`Microsoft.WindowsCalculator`), Sticky Notes (`Microsoft.MicrosoftStickyNotes`), Camera (`Microsoft.WindowsCamera`), Photos (`Microsoft.Windows.Photos`), Phone Link (`Microsoft.YourPhone`).

Background/inbox packages that come with Windows 11 and almost never need attention: `Microsoft.ApplicationCompatibilityEnhancements`, `Microsoft.AV1VideoExtension`, `Microsoft.AVCEncoderVideoExtension`, `Microsoft.BingSearch`, `Microsoft.BingWeather`, `Microsoft.DesktopAppInstaller`, `Microsoft.GamingServices`, `Microsoft.GetHelp`, `Microsoft.HEIFImageExtension`, `Microsoft.HEVCVideoExtension`, `Microsoft.Ink.Handwriting.*`, `Microsoft.MicrosoftOfficeHub`, `Microsoft.MPEG2VideoExtension`, `Microsoft.People`, `Microsoft.RawImageExtension`, `Microsoft.SecHealthUI`, `Microsoft.StartExperiencesApp`, `Microsoft.StorePurchaseApp`, `Microsoft.VP9VideoExtensions`, `Microsoft.WebMediaExtensions`, `Microsoft.WebpImageExtension`, `Microsoft.WidgetsPlatformRuntime`, `Microsoft.WindowsAlarms`, `Microsoft.WindowsMaps`, `Microsoft.WindowsSoundRecorder`, `Microsoft.WindowsStore`, `Microsoft.Winget.Fonts.Source`, `Microsoft.Winget.Source`, `Microsoft.Xbox.TCUI`, `Microsoft.XboxGameOverlay`, `Microsoft.XboxGamingOverlay`, `Microsoft.XboxIdentityProvider`, `Microsoft.XboxSpeechToTextOverlay`, `Microsoft.ZuneVideo`, `MicrosoftWindows.Client.WebExperience`, `MicrosoftWindows.CrossDevice`.

Exact package names and versions vary by Windows build; use `Get-AppxPackage | Select-Object Name, Version` on the target machine to see what is actually installed rather than treating this list as authoritative.

