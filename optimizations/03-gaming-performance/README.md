# 03-gaming-performance

Gaming tweaks with real, measurable effectiveness.

## Files

| File | What it does | Effectiveness |
|---|---|---|
| `gpu-scheduling.reg` | `HwSchMode=2` (Hardware-accelerated GPU Scheduling) — reduces driver overhead on the CPU | HIGH on RTX 20-series and newer |
| `game-bar-off.reg` | Game DVR/Capture off (causes stutter), Game Mode on, Print Screen reverts to its classic behavior | HIGH |

## Not included

- `Win32PrioritySeparation=0x26` — placebo for GPU-bound gaming.
- Extreme MMCSS `NetworkThrottlingIndex` — causes audio stutter.
- `WaitToKillAppTimeout` / `HungAppTimeout` — only affect shutdown.
- `GameDVR_FSEBehaviorMode=2` (global Fullscreen Optimizations off) — opinion is split on this one; tune it per game instead, via Properties → Compatibility.

## Reboot required?

`HwSchMode=2` needs a reboot to take effect. Confirm in `dxdiag` → "Hardware-accelerated GPU
scheduling: Enabled".
