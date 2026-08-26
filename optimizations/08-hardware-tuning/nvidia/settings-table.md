# NVIDIA Profile Inspector — reference profile (240 Hz gaming + dev)

## How this becomes a replicable `.nip`

The `Reference.xml` shipped with a Profile Inspector build is **not the authoritative list of
SettingIDs** — the real settings come from the driver at runtime. So the reliable, community-
standard path is:

1. **Apply the settings in the GUI** following the tables below.
2. Run **`backup-current.bat`** (`-exportCustomized`) → produces a `.nip` that is valid by
   construction, saved next to the executable.
3. Rename that export to **`gaming-profile.nip`** in this folder.
4. Replicate it later with **`apply-nvidia.bat`** (`-silentImport`).

> Before changing anything, run `backup-current.bat` **once** to keep a backup of the current
> state.

Risk legend: **Safe** (no side effect) · **Controlled** (mild side effect) · **Aggressive**
(test per game).

---

## `_GLOBAL_DRIVER_PROFILE (Base Profile)` — applies to everything, including dev apps

| Section (Inspector) | Setting | Value | Risk | Purpose |
|---|---|---|---|---|
| 2 - Sync and Refresh | Vertical Sync | **On** | Safe | Safety net at the refresh-rate ceiling; pairs with G-SYNC |
| 2 - Sync and Refresh | Vertical Sync Tear Control | **Standard** | Safe | With G-SYNC on, Adaptive isn't needed |
| 2 - Sync and Refresh | Preferred refresh rate | **Highest available** | Safe | Guarantees the panel's max refresh rate |
| 4 - Texture Filtering | Texture filtering - Quality | **High performance** | Safe | More FPS, imperceptible in 2D/light games |
| 4 - Texture Filtering | Anisotropic sample optimization | **On** | Safe | Reduces filtering cost |
| 4 - Texture Filtering | Trilinear optimization | **On** | Safe | Same idea |
| 4 - Texture Filtering | Negative LOD bias | **Clamp** | Safe | Avoids shimmering from forced anisotropic filtering |
| 5 - Common | Power management mode | **Optimal power** | Safe | Lets the GPU scale normally on desktop/dev work |
| 5 - Common | Threaded optimization | **On** | Safe | Uses multiple CPU threads for driver work |
| 5 - Common | Shader Cache Size | **10 GB (or Unlimited)** | Safe | Less shader-compile stutter (NVMe space is cheap) |
| 5 - Common | CUDA - Force P2 State | **Off** | Controlled | Keeps VRAM at full clock (P0) → less micro-stutter/variance; costs a bit more idle power |

## Per-game profile (dedicated, low-latency)

Create one with **"Create new profile"** (the + icon) and add the game's executable(s).

| Section | Setting | Value | Purpose |
|---|---|---|---|
| 2 - Sync and Refresh | Vertical Sync | **On** | Safety net (with G-SYNC) |
| 2 - Sync and Refresh | Frame Rate Limiter | **refresh rate minus ~3** | Stays inside the VRR window; steadier frame times, less heat/coil whine |
| 2 - Sync and Refresh | GSYNC - Application Mode | **Fullscreen and windowed** | If the game runs borderless |
| 2 - Sync and Refresh | Preferred refresh rate | **Highest available** | Matches your panel |
| 5 - Common | Power management mode | **Prefer maximum performance** | Avoids clock-bouncing → more consistent latency (costs idle power, fine in-game) |
| 5 - Common | Maximum pre-rendered frames | **1** | Reinforces low latency (short flip queue) |
| 5 - Common | Threaded optimization | **On** | Multi-threaded driver |
| (NVIDIA App/Control Panel) | Low Latency Mode | **Ultra** | Reflex-like behavior on DX11 titles; set here too if exposed |

> The frame-rate cap can also be set in the **NVIDIA App → Max Frame Rate**. It's the same
> underlying setting either way — pick one to avoid conflicts.

### Frame Rate Limiter — the real stored value

On recent drivers, the `.nip` stores **`Frame Rate Limiter`** directly as an fps value (not the
legacy bit-encoded value from older `Reference.xml` files), plus a mirrored `Frame Rate Limiter
for NVCPL`. Setting **Max Frame Rate** in the NVIDIA App writes exactly this same value — use
only one of the two paths.

---

## Forced ReBAR — the "rBAR" section (07 - System, Memory and Compute)

If your system **already has ReBAR on** (check BAR1 size), games on NVIDIA's own whitelist
already use it. Forcing it here only helps games **outside** that whitelist (up to ~10% in some
titles; a few regress). Search for "rBar" in the Inspector:

| Setting | Value | Note |
|---|---|---|
| **rBAR - Enable** | **Enabled** | main toggle |
| **rBAR - Options** | **`0x00000001`** | a helper flag some titles need alongside Enable |
| **rBAR - Size Limit** | **`0x0000000060000000`** (1.5 GB) | window size; NVIDIA's own default. Try larger only in a heavy AAA title |
| rBAR - Flags (`0x000F00BE` / `0x000F00BF`) | **0** (default) | Enable handles this; only touch it if the setting doesn't take |
| rBAR - Intel CPU Exclusion | **0** | irrelevant on an AMD system |

Size Limit reference: `0x40000000` = 1 GB · `0x60000000` = 1.5 GB (NVIDIA default) ·
`0x80000000` = 2 GB · `0x100000000` = 4 GB · `0x200000000` = 8 GB.
**Warning:** don't overshoot the Size Limit — the GPU only caches the last four 256 MB blocks,
so a value that's too large won't help and can even hurt.

**How to apply it:** ideally **per game** (the profile dropdown at the top) with an actual
before/after FPS test; revert if it regresses. Enabling it globally is acceptable (NVIDIA itself
uses the max BAR globally), but still test the games that matter to you.

**For light, CPU-bound games: skip this.** ReBAR gives close to zero gain there. Reserve it for
heavy AAA titles.

Risk: **Aggressive**. References: NvStrapsReBar (GitHub), community force-ReBAR guides, and
third-party benchmarks showing ~10% gains in specific 3DMark tests.

---

## Verification after applying

- Reopen Profile Inspector → confirm the settings show up on the profiles.
- In-game: tearing disappears; FPS holds at the configured cap (overlay/HWiNFO).
- `..\capture-state.ps1` → confirms ReBAR/HAGS/MPO in the snapshot.
- If a setting doesn't seem to take after importing the `.nip`, adjust it in the GUI and
  re-export — the export is always the source of truth.
