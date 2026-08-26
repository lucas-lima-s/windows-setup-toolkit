# 08-hardware-tuning

The **hardware tuning** layer (NVIDIA / CPU / BIOS / thermals) of this toolkit. It complements
blocks 02–10 (Windows-side tweaks) with the adjustments that live **outside the OS**.

> **This block is standalone and is never invoked by `apply-all.ps1`.** Everything here is
> either manual/GUI work (BIOS, Curve Optimizer in Ryzen Master, fan curves in Armoury Crate) or
> a tool that needs a GUI session to configure once before it can be replicated headlessly. Run
> the items in this folder on demand, on the machine you're tuning.

## Reference profile this package was tuned against

**Ryzen 9 5900X + RTX 4070 Ti + ASUS TUF X570-PLUS**, used both for gaming on a 240 Hz OLED and
as a development machine (Hyper-V + WSL2/Docker + VirtualBox/VMware). Goal: performance and low
latency **without** giving up virtualization, with every step documented/scriptable enough to
reproduce on a rebuild.

The specific CPU/GPU/motherboard models are named throughout this folder because the tuning
advice (Curve Optimizer offsets, BIOS settings, fan curves) is meaningless without knowing the
exact hardware it was validated against — treat every number here as a starting point for
similar hardware, not a value to copy blindly onto different silicon.

## Why it's separate from `apply-all.ps1`

Unlike blocks 02–10, most of this is **manual/GUI** work (BIOS, Curve Optimizer in Ryzen
Master, fan curves in Armoury Crate) — none of that is `reg import`-able. Only the NVIDIA layer
is partly scriptable (`-silentImport`). That is why this block never runs as part of
`apply-all.ps1` (which reboots the machine) — run its pieces on demand instead.

## Layout

```
08-hardware-tuning\
├── README.md                  <- this file
├── capture-state.ps1          <- read-only snapshot (baseline + diff). Run this first.
├── _snapshots\                <- output of capture-state.ps1 (plus your own HWiNFO/ZenTimings exports)
├── nvidia\
│   ├── settings-table.md      <- source of truth: setting + value + risk + purpose
│   ├── backup-current.bat     <- Profile Inspector -exportCustomized (backup / build the .nip)
│   ├── apply-nvidia.bat       <- -silentImport gaming-profile.nip (replicate)
│   ├── disable-mpo.reg        <- OverlayTestMode=5 (fixes MPO stutter on dual-monitor + G-SYNC)
│   └── gaming-profile.nip     <- Base Profile export, ready to replicate (see settings-table.md)
├── bios-audit.md               <- every BIOS setting: recommended value + purpose (fill in "Current" yourself)
├── cpu-curve-optimizer.md      <- PBO + Curve Optimizer (balanced) + validation
└── thermals-fan-curve.md       <- pump/fan curve in Armoury Crate / Q-Fan
```

## Recommended order

1. **`capture-state.ps1`** → baseline (plus your own HWiNFO/ZenTimings report in `_snapshots\`).
2. **NVIDIA**: `backup-current.bat` → apply `settings-table.md` in the GUI → `backup-current.bat`
   again → rename the export to `gaming-profile.nip`. Import `disable-mpo.reg` (double-click,
   admin) + sign out.
3. **BIOS audit** (`bios-audit.md`): F12 screenshots + HWiNFO → fill in the table; apply FCLK
   1:1, CPPC, Power Idle, etc.
4. **Thermals** (`thermals-fan-curve.md`): tune the curve in Armoury Crate / Q-Fan + export it.
5. **CPU** (`cpu-curve-optimizer.md`): PBO + Curve Optimizer in Ryzen Master → BIOS → validate
   (CoreCycler).
6. **`capture-state.ps1`** again → diff against the baseline.

## Verification

- ReBAR: NVIDIA App/GPU-Z shows "Resizable BAR: Enabled".
- NVIDIA: no tearing, FPS holds at the configured cap (HWiNFO/overlay).
- Curve Optimizer: Cinebench score at or above baseline, lower temps, no WHEA errors under
  CoreCycler.
- Thermals: idle CPU under 55 °C, GPU under 50 °C; fans don't audibly "hunt".

## Replication (keeping this reproducible)

`gaming-profile.nip` + `disable-mpo.reg` + the offsets recorded in `cpu-curve-optimizer.md` +
a filled-in `bios-audit.md` + your BIOS/Armoury profile export in `_snapshots\` together make up
the full package needed to reproduce this tuning on a reinstall or a new machine with similar
hardware.
