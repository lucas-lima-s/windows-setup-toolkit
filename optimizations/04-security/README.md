# 04-security

## Files

| File | What it does | Effectiveness |
|---|---|---|
| `disable-core-isolation.reg` | **Turns off** HVCI (Memory Integrity) + VBS | Recovers FPS |

## Why it's turned OFF in this package

The reference profile (WoW + League of Legends + single-player AAA, **no Valorant**) does not
need HVCI:

- **League of Legends + Vanguard** only requires **TPM 2.0** (not HVCI, not Secure Boot). HVCI
  being on can even trigger the VAN 9005 error.
- **WoW** (Warden, user-mode) and single-player titles require none of this.
- Only **Valorant** requires HVCI (since July 2024) — and it isn't part of this profile.

Cost of leaving HVCI/VBS on (why this package turns it off):
- **-2% to -8%** average FPS; peaks of **-10%/-11%** in CPU-bound scenarios.
- **1% lows down as much as -38%** in CPU-bound games (a busy WoW raid at 240 Hz is the worst
  case).

`disable-core-isolation.reg` zeroes out the DeviceGuard policies and the control keys (Memory
Integrity + VBS) **without** touching `hypervisorlaunchtype` — WSL2 / Sandbox / Hyper-V keep
working.

## Verification (after reboot)

```powershell
Get-CimInstance -ClassName Win32_DeviceGuard -Namespace root\Microsoft\Windows\DeviceGuard | Select-Object VirtualizationBasedSecurityStatus, SecurityServicesRunning
```

`VirtualizationBasedSecurityStatus = 0` means it's off (expected). In `msinfo32`,
"Virtualization-based security" should read **Not enabled**.

> **Requires a reboot** for the change to take effect.

## Planning to play Valorant one day?

Turn Memory Integrity back on: Windows Security → Device Security → Core isolation →
**Memory Integrity ON** + reboot.
