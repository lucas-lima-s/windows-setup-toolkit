# BIOS Audit — ASUS TUF GAMING X570-PLUS (WI-FI)

Goal: **inventory every relevant BIOS setting** (current value + recommendation + purpose) and
tune it **without updating the firmware** unless a specific setting requires a newer BIOS
version to exist.

## How to capture the current state (two angles)

A consumer motherboard's UEFI menu **cannot be dumped by software**. Combine both:

### A) Runtime (automated)

- `..\capture-state.ps1` → already covers ReBAR, VBS, TPM, Secure Boot, power plan, and DIMMs.
- **HWiNFO64**: open it → *Sensors* → the **Report** button → save the `.html` into
  `_snapshots\`. Covers **FCLK/UCLK/MCLK**, rail voltages (SoC/VDDG/VDDP/VDDCR), the PBO limits
  actually in effect, fan RPMs, and temperatures.
- **ZenTimings** (https://zentimings.com): a screenshot is the canonical dump of every RAM
  timing plus FCLK and SoC voltage. Save it into `_snapshots\`.
- **Ryzen Master**: the *Memory/Control* tab shows the PBO/Curve Optimizer settings actually
  applied.

### B) The BIOS menu itself (manual)

- In the UEFI screen, **F12 saves a screenshot** to a **FAT32** USB drive. Capture each page
  below and fill in the "Current" column.

---

## Checklist by section (fill in "Current" from your own screenshots/HWiNFO)

### Ai Tweaker

| Setting | Current | Recommended | Purpose |
|---|---|---|---|
| Ai Overclock Tuner | | **D.O.C.P.** | Enables the RAM's XMP/DOCP profile |
| DRAM Frequency | | Match your kit's rated speed | Don't chase a higher speed than your kit and IMC comfortably support with mixed-rank DIMMs |
| Infinity Fabric Frequency (FCLK) | | **1:1 with MCLK** | 1:1 with MCLK gives the lowest latency on Zen 3; if it's on "Auto", pin it explicitly |
| DRAM Timings | | tighten only after a ZenTimings baseline | Mixed-rank kits limit how far you can safely tighten |
| VDDG / VDDP / SoC | | leave on Auto | Only touch these if FCLK is unstable at 1:1 |
| Precision Boost Overdrive | | **Advanced** (see `cpu-curve-optimizer.md`) | Enables PBO + Curve Optimizer |
| Max CPU Boost Clock Override | | +100 to +150 MHz, once validated | More boost headroom once Curve Optimizer is holding temperatures down |

### Advanced → CPU Configuration / AMD CBS

| Setting | Current | Recommended | Purpose |
|---|---|---|---|
| SVM Mode | | **Enabled** | Required for Hyper-V/WSL2/Docker/VirtualBox/VMware |
| IOMMU | | **Enabled** | Device passthrough into VMs, if you use it; safe to leave on regardless |
| CPPC | | **Enabled** | Lets Windows schedule onto the best cores |
| CPPC Preferred Cores | | **Enabled** | Prioritizes the strongest 1-2 cores (helps single-thread/game boost) |
| Global C-state Control | | **Enabled (Auto)** | Cooler/quieter idle; Curve Optimizer needs C-states active to validate correctly |
| Power Supply Idle Control | | **Typical Current Idle** | Avoids the classic Ryzen deep-idle reboot/crash |

### Advanced → PCI Subsystem Settings

| Setting | Current | Recommended | Purpose |
|---|---|---|---|
| Above 4G Decoding | | **Enabled** | Prerequisite for Resizable BAR |
| Re-Size BAR Support | | **Enabled** | Measurable FPS gain on supported GPUs |
| PCIe slot/M.2 Link Speed | | **Auto (Gen4 where supported)** | Keep the GPU slot at Gen4 if your GPU and slot both support it |

### Advanced → Onboard Devices

| Setting | Current | Recommended | Purpose |
|---|---|---|---|
| HD Audio | | Enabled | — |
| RGB / Aura (if present) | | to taste | — |

### Monitor → Q-Fan Configuration (see `thermals-fan-curve.md`)

| Setting | Current | Recommended | Purpose |
|---|---|---|---|
| CPU Fan / AIO Pump Q-Fan | | **Pump: full/constant speed** | The pump barely affects noise; running it constant favors thermal stability |
| Chassis fan curve(s) | | **Quiet, with hysteresis** | Quiet at idle, ramps smoothly under load |
| CPU Fan Step Up/Down | | **slow** | Prevents audible fan "hunting" |

### Boot / Security

| Setting | Current | Recommended | Purpose |
|---|---|---|---|
| fTPM | | **Enabled** | Required by anti-cheats that check for TPM 2.0 |
| Secure Boot | | optional | Only enable it if a specific anti-cheat requires it |
| Fast Boot | | to taste | Faster boot vs. easy access to the UEFI menu |
| CSM | | **Disabled** | Pure UEFI mode (ReBAR/Secure Boot both require CSM off) |

### Tool

- **ASUS User Profile**: save a finished **OC profile** and **export it to a USB drive**
  (`.CMO`) — copy it into `_snapshots\`. This is the closest thing to a replicable "BIOS
  backup" this board supports.

---

## Recommended tuning (priority order)

1. **FCLK at 1:1 with MCLK**, if it's on Auto — free latency.
2. **PBO + Curve Optimizer** (see the dedicated doc) — the biggest return on temperature/noise/boost.
3. **CPPC Preferred Cores ON** — better core scheduling in games.
4. **Power Supply Idle = Typical Current Idle** — idle stability.
5. **CSM Off** — required for Resizable BAR.
6. RAM: stay at your kit's rated speed; only tighten timings after a ZenTimings baseline and a
   real stability test.
