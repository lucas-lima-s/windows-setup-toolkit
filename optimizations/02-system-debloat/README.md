# 02-system-debloat

Reduces telemetry, ads, background processes, and intrusive features that run even when you
never open them.

## Files

| File | What it does | Effectiveness |
|---|---|---|
| `telemetry-services.reg` | Disables the DiagTrack, dmwappushservice, diagsvc, and WIA (`stisvc`) services + `AllowTelemetry=0` via GPO + Event Transcript off; activity history stays on because cross-device clipboard sync needs it | HIGH |
| `disable-telemetry-tasks.bat` | Disables ~10 CEIP / Application Experience / Feedback Siuf scheduled tasks | HIGH |
| `content-delivery.reg` | Turns off the advertising ID, suggested Start menu apps, lock screen ads, feedback prompts, tailored experiences, inking/typing personalization, and app-launch tracking | MEDIUM |
| `copilot-widgets.reg` | Copilot off, News & Interests off, Widgets off, Bing search in Start off, Task View button off, Chat icon off | MEDIUM |
| `browser-background.reg` | Edge/Chrome without StartupBoost and BackgroundMode; NVIDIA tray off; suggested actions off | MEDIUM |

## Order

The four `.reg` files can be imported in any order (they don't conflict). Run the `.bat` last.

## Not included

- `stisvc` (WIA) is disabled by default — if you use a USB scanner, **edit `telemetry-services.reg`
  before applying it** and remove that block.
- Edge/Chrome **keep GPU acceleration** and their update services (you want security patches).
- Windows Update itself is left untouched.

## Reversal

```cmd
reg import _backup\content-delivery.reg
reg import _backup\copilot-widgets.reg
:: and so on for each .reg
:: for the tasks, swap /Disable for /Enable in disable-telemetry-tasks.bat
```
