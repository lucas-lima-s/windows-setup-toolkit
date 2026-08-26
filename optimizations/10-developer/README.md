# 10-developer

Universal developer settings — useful on any modern PC, not just a dev machine.

## Files

| File | What it does | Effectiveness |
|---|---|---|
| `dev-mode-longpaths.reg` | Developer Mode (sideloading + symlinks without admin) + LongPathsEnabled=1 | HIGH |
| `enable-sudo.bat` | Native `sudo` on Win11 24H2+ (Inline mode) | HIGH on 24H2+, inert on earlier versions |

> **Moved:** `powershell-executionpolicy.bat` (ExecutionPolicy = Bypass) now lives in
> `11-terminal\` — it's a terminal prerequisite. `apply-all.ps1` still applies it at this same
> step, just from the other path.

## Why for "any PC"?

- **Developer Mode**: not just for developers — any sideloaded UWP app (installed outside the
  Store) needs it. Symlinks also start working without a UAC prompt.
- **Long Paths**: npm/yarn/pip/Java/Maven/Gradle silently fail on paths over 260 characters
  without this. Worth turning on even if you don't write code — modern apps increasingly hit
  this limit.

## Reversal

```cmd
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock" /f
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\FileSystem" /v LongPathsEnabled /f
```
