### Discarded drivers (kept as a record, so the next refresh does not re-download these for nothing)

| Package (not present) | Why it was discarded |
|---|---|
| NVIDIA GeForce RTX 4060/4050/3050 Graphics Driver (driverId `5C6XD`) | Use the NVIDIA App instead (see `programs.dev.json`) or NVCleanstall (see the 5525 driver manifest) — Dell's package is just a rewrap of the vendor driver. |
| Realtek Memory Card Reader Driver (driverId `8N0GR`) | 2018-era driver; Windows 11's in-box driver covers this reader. Only worth reinstalling if you actually use the SD slot. |
| Realtek Audio Console Application (driverId `K55JY`) | An audio control-panel app, not a driver. |
| Dell Airplane Mode Switch Driver (driverId `4P0C3`) | 2013-era driver; the G15 5530 is not even listed among Dell's supported systems for it. |
| Intel Dynamic Tuning Driver (driverId `RXYW0`) | Not on the 5530's official compatibility list; covered by the BIOS instead. |

### Non-Dell pendencies

These do not live under a Dell driver page — install them separately:

- **NVIDIA GPU** — see `drivers.desktop-am4.json` (NVIDIA App) or the 5525 driver manifest (NVCleanstall).
- **AMD Adrenalin** — not applicable; this chassis has no AMD GPU.
- **Kingston KC3000 (1 TB) secondary SSD** — Dell does not distribute firmware for this drive. Update through **Kingston SSD Manager** — https://www.kingston.com/en/support/technical/SSDManager — which updates the SSD in any slot.

### Suggested refresh routine

Every 3 months, or after a Windows reinstall:

1. Open each driverId's detail URL above.
2. If the version on the page is newer than the one recorded here, download it and update the entry.
3. Update the BIOS first — some chipset/ME updates require a newer BIOS.

Components where Dell tends to lag behind the vendor (check the vendor directly if needed):

- **Intel iGPU (Iris Xe)** — https://www.intel.com/content/www/us/en/download/785597/ — Intel's own build is usually ahead of Dell's package, but Dell's package includes Dell-specific thermal tuning. Default: use Dell's package.
- **Intel Wi-Fi/Bluetooth** — https://www.intel.com/content/www/us/en/download-center/home.html — same trade-off as above.
