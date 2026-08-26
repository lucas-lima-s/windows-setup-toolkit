# CPU — PBO + Curve Optimizer (Ryzen 9 5900X) — balanced, performance-leaning

The highest-return item in this set: **lower temperature and noise at the same or better boost**.
An undervolt without giving up performance.

## Strategy: test in Ryzen Master, persist in the BIOS

- **Ryzen Master** = find/validate values **without a reboot** (fast iteration). The *Curve
  Optimizer* tab.
- **BIOS** = where the values become **persistent** (independent of any software running).
  Ai Tweaker → Precision Boost Overdrive (or Advanced → AMD Overclocking → PBO → Curve
  Optimizer).
- Record the final offsets at the bottom of this file so the tuning is replicable.

## Step by step (balanced)

### 1. Baseline (before)

- Run Cinebench (whichever current version you have), multi + single core, and record the score
  plus max temperature (HWiNFO).
- Note the boost clocks: on the 5900X, expect roughly 4.9–5.0 GHz single-core and 4.4–4.6 GHz
  all-core as a typical starting point — your silicon and cooling will vary.
- Check whether the baseline run is **power-limited** or **thermally-limited** in HWiNFO (PPT
  Limit % vs. Thermal Limit %). A run that hits its power limit with thermal headroom to spare is
  the case where raising the PBO power limits (next step) pays off; a run that's already at its
  thermal limit should not have its power limits raised further.

### 2. PBO

- Set **PBO = Advanced**, and pick **Manual** limits that leave some headroom above stock (stock
  on the 5900X is PPT 142 W / TDC 95 A / EDC 140 A) if step 1 showed the CPU was power-limited
  with thermal headroom to spare. The 5900X's practical sweet spot is roughly 180–200 W PPT —
  beyond that the extra heat outweighs the extra clock. The real-world gain from this step shows
  up in **all-core loads** (compiling, VM-heavy work) — a light single-threaded game will not
  look any different.
- Start with **Max CPU Boost Clock Override = +0** to isolate variables. Add +100 to +200 MHz
  only *after* Curve Optimizer is validated and stable, and only if thermals allow it.

### 3. Curve Optimizer (negative = less voltage)

- Mode **All Core**, sign **Negative**, start at **magnitude 15**.
- Validate (step 4). If stable, try **-20 all-core** and re-validate.
- Afterward, tune **per-core**: the 5900X has 2 CCDs; its **preferred cores** (marked with a
  star in Ryzen Master) tolerate **less** offset (around -10 to -15), while the weaker cores
  tolerate **more** (around -25 to -30). Only worth the extra effort if you want to squeeze out
  the last bit of headroom.

### 4. Validation (CRITICAL — Curve Optimizer fails differently than you'd expect)

Curve Optimizer instability shows up at **idle/single-thread**, not at full load. Because of
that:

- **CoreCycler** (https://github.com/sp00n/corecycler) with **y-cruncher SSE/AVX**, one core at
  a time, for 6+ hours (or overnight). This is the test that actually catches per-core WHEA
  errors and hangs caused by an over-aggressive Curve Optimizer offset.
- **OCCT** "CPU + RAM" for 1 hour and **Prime95 Small FFTs** for 30 minutes — thermal/full-load
  stability.
- A few days of normal use: random freezes at idle/while browsing usually mean Curve Optimizer
  is too aggressive on one specific core — raise (make less negative) that core's offset.
- **WHEA** errors in Event Viewer (IDs 18/19) mean instability — back off the offset.

### 5. Expected result (reference)

- **5 to 15 °C** lower temperatures under load, quieter fans/pump.
- Cinebench score equal to or **3–8% higher** than baseline (boost sustains better with thermal
  and power headroom to spare).

## Recording your final values (fill in)

```
Target: PBO Advanced | Limits MANUAL PPT ____ / TDC ____ / EDC ____ | Boost Override +____ · Scalar ____
Curve Optimizer:
  All-core: ____ (validate; then try a bigger negative offset if stable)
  Per-core (if applied): ____ (record from Ryzen Master)
Baseline (Cinebench, pre-CO): Multi ____ @ ____°C / ____W | Single ____ @ ____MHz
After tuning (Ryzen Master): Multi ____ (+___%) @ ____°C / ____W | Single ____ | all-core ____MHz | WHEA ____
After tuning (BIOS, persisted): Multi ____ (+___% vs baseline) @ ____°C / ____W | all-core ____MHz | WHEA ____
Validated: CoreCycler ____h OK | OCCT 1h OK | Prime95 30min OK
Date applied in BIOS: ____
```

## Risks / reversal

- Start conservative (-15) to avoid instability; never jump straight to -30 all-core.
- To revert: BIOS → Curve Optimizer = Auto / PBO = Disabled, or clear CMOS.
- Requires **Global C-state Control = Enabled** (see `bios-audit.md`) for Curve Optimizer
  validation to be meaningful.
