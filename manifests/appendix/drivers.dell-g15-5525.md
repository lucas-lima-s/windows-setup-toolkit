### Discarded drivers (kept as a record, so the next refresh does not re-download these for nothing)

| Package (not present) | Why it was discarded |
|---|---|
| Dell Airplane Mode Switch Driver (driverId `D6CV6`) | Toggles the fn-key airplane-mode indicator. Non-essential, dropped for consistency with the 5530 cleanup. |
| Extracted `wifi/` folder | Redundant — it was the `89KDF` package pre-extracted (same `vendorVersion=3.3.3.760`, `releaseID=89KDFA11`). |
| Adata SM2P41C3 Solid State Drive Firmware Update (driverId `PR9M5`) | Dell's package for this firmware does **not** list the G15 5525 as a supported system (it covers the 5515/5530, Alienware, Inspiron, Latitude, etc.); the installer checks the chassis id and refuses to run on the 5525 even though the SSD model matches. See "Non-Dell pendencies" below for how to update this SSD instead. |

### Non-Dell pendencies

These do not live under a Dell driver page — install them separately:

- **AMD Radeon iGPU** — https://www.amd.com/en/support/download/drivers.html (Adrenalin for Ryzen 6000 series). Dell does not publish a Radeon iGPU package for every SKU of the 5525.
- **NVIDIA dGPU** — use NVCleanstall (see `drivers.desktop-am4.json` / the AM4 desktop manifest, or https://www.techpowerup.com/download/techpowerup-nvcleanstall/ directly) to get a clean NVIDIA driver without GeForce Experience.
- **Adata SSD (~512 GB) on the 5525** — Dell does not distribute compatible firmware for this model (the `PR9M5` package covers the 5530 and others, not the 5525). Update through **ADATA SSD ToolBox** — https://www.adata.com/en/ss/software/index/65 — after confirming the exact SSD model in Device Manager → Storage controllers.

### Suggested refresh routine

Every 3 months, or after a Windows reinstall:

1. Open each driverId's detail URL above.
2. If the version on the page is newer than the one recorded here, download it and update the entry.
3. Update the BIOS first — some chipset/ME updates require a newer BIOS.

Components where Dell tends to lag behind the vendor (check the vendor directly if needed):

- **AMD Chipset** — https://www.amd.com/en/support/chipsets/amd-socket-fp7/promontory — the vendor's Adrenalin/Chipset build is usually ahead of Dell's package.
- **MediaTek Wi-Fi/Bluetooth** — MediaTek does not distribute end-user binaries directly; rely on Dell or Windows Update.
