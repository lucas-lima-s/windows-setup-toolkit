# Thermals & acoustics — pump/fan curve (AIO liquid cooler via a motherboard fan controller)

## Who controls what

Figure this out before touching anything: if the cooler vendor's own software (e.g. Corsair
iCUE for an H-series AIO) is installed, it usually owns the pump and fan headers directly. If it
is **not** installed and the pump/fan cables land on the motherboard's own headers instead, the
motherboard's utility (ASUS Armoury Crate, MSI Center, etc.) or the BIOS's own Q-Fan/Smart Fan
control owns them instead — and the two should never be installed and configured at the same
time, since they will fight over the same header.

Before wiring up a curve, confirm in the BIOS which physical header each of the pump and the
radiator fans are actually plugged into (labeled CPU_FAN, CHASSIS_FAN, AIO_PUMP, etc. — the
labeling and which one the pump ends up on varies by board and by how the AIO was installed).
Don't assume the pump is on the header named "AIO_PUMP"; verify by RPM reading in the BIOS or
HWiNFO with the pump running.

## Principles

- **Pump**: keep it **constant and high** (full speed or ~100%). Varying pump speed barely
  changes noise and can hurt thermal stability. The noise you actually hear comes from the
  **fans**, not the pump.
- **Radiator fans**: use a **quiet curve with hysteresis** — silent under light use
  (desktop/light gaming), ramping up smoothly only once it actually gets warm.
- **Hysteresis / step timing**: make the ramp **slow** so the fans don't audibly "hunt" (speed
  oscillating up and down).

## Suggested curve (radiator fans, based on CPU temperature)

| CPU temp | Duty | Note |
|---|---|---|
| ≤ 45 °C | ~30% (or the quietest audible minimum) | idle/light gaming — silent |
| 50 °C | ~35% | — |
| 60 °C | ~50% | starting to ramp |
| 70 °C | ~70% | under load (heavy game/compiling) |
| ≥ 80 °C | 100% | protection |

- **Step up/down**: slow (several seconds). In Q-Fan, set "Fan Step Up/Down Time" high.
- Reference sensor: **CPU** temperature (Tctl/Tdie). Avoid curving off a water-temperature
  sensor unless your loop actually exposes one.

## Where to configure it

- **Motherboard utility** (Armoury Crate, MSI Center, etc.) → check whether your board's utility
  actually exposes a fan-curve module for your specific model; not every SKU gets one.
- **Or the BIOS** → *Monitor → Q-Fan Configuration* (or the Q-Fan hotkey on ASUS boards). The
  BIOS curve is persistent and works whether or not the vendor utility is running — usually the
  better place for the **pump**, specifically.
- Ideal split: **pump fixed in the BIOS** (full speed), **fan curve** wherever is more
  convenient (vendor utility or BIOS).

## Replication

- Vendor utility: export or screenshot the fan profile → save it into `_snapshots\`.
- BIOS: save an **ASUS User Profile** (or your board's equivalent) and export it to a USB drive
  (see `bios-audit.md`).
- There's no generally scriptable fan-curve API here; "replicable" means the **exported profile
  + this document**.

## Validation

- Idle: CPU **under 55 °C**, fans inaudible.
- Load (CoreCycler/OCCT): temperatures stay controlled, no fan "hunting".
- Pump: stable RPM in HWiNFO (no oscillation).

## Optional

- Install the AIO vendor's own software only if you want fine-grained pump/RGB control the
  motherboard utility doesn't expose. If you do, **disable fan control in the motherboard
  utility** so the two don't fight over the same header.
