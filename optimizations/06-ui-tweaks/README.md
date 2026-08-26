# 06-ui-tweaks

Quality-of-life fixes for Explorer/Taskbar — not performance, but they remove daily friction.

## Files

| File | What it does | Effectiveness |
|---|---|---|
| `explorer.reg` | **Disables the new Windows 11 context menu (reverts to the classic Win10 one)** + visible file extensions + This PC as the default view + recent-files off + transparency off + dark theme + left-aligned taskbar + removes 3D Objects/Gallery + no mouse acceleration + zero menu show delay | HIGH QoL |
| `quality-of-life.reg` | TaskbarEndTask (right-click "End task", Win11 23H2+) + seconds in the clock + hidden files visible + verbose boot/logon status + no auto-reboot with users logged on | HIGH QoL |
| `accessibility-off.reg` | Turns off annoying shortcuts: Sticky Keys (5x Shift), Filter Keys, Toggle Keys, Mouse Keys, Sound Sentry, Narrator (Win+Ctrl+Enter), Print Screen → Snipping Tool | HIGH QoL |

## After applying

- Restart Explorer to see the effect immediately (no reboot needed):
  ```cmd
  taskkill /f /im explorer.exe & start explorer.exe
  ```
- Right-click the desktop — the classic Win10 menu should appear (no "Show more options").

## Reverting the context menu (back to the new Win11 one)

```cmd
reg delete "HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}" /f
taskkill /f /im explorer.exe & start explorer.exe
```
