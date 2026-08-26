# 07-power

Notebook vs desktop variants. **Run only ONE** of the two:

| File | For | What it does |
|---|---|---|
| `notebook-power-balanced.bat` | **NOTEBOOK** | Activates the Balanced plan (Microsoft's default) + USB/PCIe without suspend |
| `ultimate-performance-desktop.bat` | **DESKTOP** | Creates/activates Ultimate Performance + CPU 100% + Active system cooling + USB/PCIe without suspend |
| `usb-pcie-no-suspend.bat` | Helper (called by both above) | Applies USB selective suspend off + PCIe link state off to the current plan |
| `disable-fast-startup.reg` | Both | Turns off Fast Startup (Hybrid Shutdown) — see the file for why |

## Why not Ultimate Performance on a notebook?

It pins the CPU at a 100% minimum state continuously. On a notebook:
- Battery drains in minutes.
- Thermals climb and fans run at maximum RPM.
- No measurable gain in modern games (they're GPU-bound anyway).

The Balanced plan already lets the CPU hit 100% under load and drop when idle — exactly what
you want on a notebook.

## The USB/PCIe-without-suspend trade-off

- **Gain**: reduces USB/PCIe wakeup latency (peaks of ~5–10ms). Useful for cutting input lag.
- **Cost (notebook)**: battery life drops by roughly 5–10%.

If notebook battery life is critical, edit `notebook-power-balanced.bat` and remove the
`call ".\usb-pcie-no-suspend.bat"` line.

## Reversal

```cmd
powercfg -restoredefaultschemes
```
Restores every plan to Microsoft's defaults. Deletes any Ultimate Performance plan that was
created.
