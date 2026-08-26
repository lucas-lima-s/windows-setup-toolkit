# Drivers

Generated from `manifests/drivers.*.json` by `tools/New-ManifestReport.ps1`. Do not edit by hand — edit the JSON (and the matching file under `manifests/appendix/`) and re-run the tool.

Every entry links to the vendor's own driver page rather than a direct binary URL, because direct driver download links rotate on every release. Open the link, compare the version shown there against the `Version` column, and download if newer.

## Dell G15 5525

AMD Ryzen 6000 (Rembrandt) + AMD Radeon iGPU + MediaTek MT7921/7922 Wi-Fi and Bluetooth.

| Component | Version | driverId | URL | Notes |
|---|---|---|---|---|
| BIOS | 1.23.0 | - | https://www.dell.com/support/home/en-us/product-support/product/g-series-15-5525-laptop/drivers | The driverId changes with every BIOS release, so link the product driver list rather than a fixed detail page; take the newest entry under "BIOS". |
| AMD Chipset Driver (7x30U series) | 7.8.6.151 A03 | XRWMH | https://www.dell.com/support/home/en-us/drivers/driversdetails?driverid=XRWMH&oscode=w2021&productcode=g-series-15-5525-laptop | Essential. Specific to Ryzen 6000U/H series (Rembrandt). |
| MediaTek MT7921/MT7922 Wi-Fi UWD Driver | 3.3.3.760 A11 | 89KDF | https://www.dell.com/support/home/en-us/drivers/driversdetails?driverid=89KDF&oscode=w2021&productcode=g-series-15-5525-laptop | A newer MT7920/MT7925 driver (driverId vv467) exists but does not cover the 5525. |
| MediaTek MT7922/MT7921 Bluetooth UWD Driver | 1.930.3.287 A13 | PRXTG | https://www.dell.com/support/home/en-us/drivers/driversdetails?driverid=PRXTG&oscode=w2021&productcode=g-series-15-5525-laptop |  |
| NVCleanstall | 1.19.0 | - | https://www.techpowerup.com/download/techpowerup-nvcleanstall/ | Not a Dell asset. Installs a clean NVIDIA GPU driver without GeForce Experience; also the recommended path for the NVIDIA dGPU on the G15 5530 (no model dependency). |
| Realtek High Definition Audio Driver (ALC3204) | 6.0.9738.1 A06 | N3XT5 | https://www.dell.com/support/home/en-us/drivers/driversdetails?driverid=N3XT5&oscode=w2021&productcode=g-series-15-5525-laptop | Do not confuse with driverId 4TVGM on the G15 5530 - each Dell Update Package wrapper refuses to install outside its own compatibility list even though both target ALC3204. |
| Realtek PCIe Ethernet Controller Driver | 1168.25.422.2025 A01 | NWC1F | https://www.dell.com/support/home/en-us/drivers/driversdetails?driverid=NWC1F&oscode=w2021&productcode=g-series-15-5525-laptop | Byte-identical to the G15 5530 package - the only driver here that is genuinely cross-platform. |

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

## Dell G15 5530

Intel 13th gen (Raptor Lake-HX) + Intel Iris Xe iGPU + NVIDIA RTX 4060/4050/3050 + Intel AX211 Wi-Fi / Killer Bluetooth.

| Component | Version | driverId | URL | Notes |
|---|---|---|---|---|
| BIOS | 1.31.0 (2026-02-11) | x1t9x | https://www.dell.com/support/home/en-us/drivers/driversdetails?driverid=x1t9x | Shared with the G16 7630. Includes security fixes DSA-2025-153 and DSA-2026-010. Downgrading below 1.30.0 is blocked once installed. |
| Intel Chipset Device Software | 10.1.19468.8385 A23 | RVRV0 | https://www.dell.com/support/home/en-us/drivers/driversdetails?driverid=RVRV0&oscode=w2021&productcode=g-series-15-5530-laptop | Essential - installs the chipset device IDs Device Manager needs to resolve the rest of the platform. |
| Intel Management Engine Interface Driver | 2413.5.68.0 A03 | VCNT3 | https://www.dell.com/support/home/en-us/drivers/driversdetails?driverid=VCNT3&oscode=w2021&productcode=g-series-15-5530-laptop | Also compatible with the G16 7630. |
| Intel Serial IO Driver | 30.100.2531.33 A02 | DHPVC | https://www.dell.com/support/home/en-us/drivers/driversdetails?driverid=DHPVC&oscode=w2021&productcode=g-series-15-5530-laptop | Touchpad and sensor bus. |
| Intel UHD/Iris Xe Graphics Driver | 32.0.101.6881 A05 | 89PPC | https://www.dell.com/support/home/en-us/drivers/driversdetails?driverid=89PPC&oscode=w2021&productcode=g-series-15-5530-laptop | Roughly 720 MB. Addresses security advisory DSA-2025-217. |
| Intel Wi-Fi Driver (AX411/AX211/AX210/AX201/AX200/9xxx/7265/3165) | 22.250.0.4 A49 | MMF78 | https://www.dell.com/support/home/en-us/drivers/driversdetails?driverid=MMF78&oscode=w2021&productcode=g-series-15-5530-laptop |  |
| Bluetooth Driver (Killer AX16xx / Intel AX2xx / 9xxx) | 22.200.0.2 A41 | XJFW3 | https://www.dell.com/support/home/en-us/drivers/driversdetails?driverid=XJFW3&oscode=w2021&productcode=g-series-15-5530-laptop |  |
| Realtek High Definition Audio Driver (ALC3204) | 6.0.9459.1 A00 | 4TVGM | https://www.dell.com/support/home/en-us/drivers/driversdetails?driverid=4TVGM&oscode=w2021&productcode=g-series-15-5530-laptop | Shared with the G16 7630. Do not confuse with driverId N3XT5 on the G15 5525 - different Dell Update Package wrapper, refuses to cross-install. |
| Realtek PCIe Ethernet Controller Driver | 1168.25.422.2025 A01 | NWC1F | https://www.dell.com/support/home/en-us/drivers/driversdetails?driverid=NWC1F&oscode=w2021&productcode=g-series-15-5530-laptop | Byte-identical to the G15 5525 package - the only driver here that is genuinely cross-platform. |
| Adata SM2P41C3 Solid State Drive Firmware Update | 9241.1141 A06 (2025-02-19) | PR9M5 | https://www.dell.com/support/home/en-us/drivers/driversdetails?driverid=PR9M5&oscode=w2021&productcode=g-series-15-5530-laptop | Hardware-specific: G15 5530 units with the Adata SM2P41C3 SSD (256/512 GB). Does not cover a second Kingston KC3000 drive - see the Pendencies section in docs/drivers.md. |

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

## Desktop (AM4 platform)

Not a Dell laptop — authored from a generic AM4 desktop build (AMD Ryzen CPU, ASUS motherboard, NVIDIA GPU, HWiNFO64 for monitoring, an LG monitor). Every entry is `evergreen`: these are vendor pages, not versioned asset URLs.

| Component | Version | driverId | URL | Notes |
|---|---|---|---|---|
| NVIDIA App | 11.0.7.247 | - | https://www.nvidia.com/en-us/software/nvidia-app/ | GeForce/RTX driver + settings client. Vendor page always serves the current installer; no stable versioned asset URL to pin against. |
| ASUS Armoury Crate | latest | - | https://www.asus.com/supportonly/armoury%20crate/helpdesk_download/ | RGB/fan/OC control for ASUS AM4 motherboards. ASUS ships it as a large bundled installer package that changes with every release; download the current one from the support page rather than a fixed link. |
| AMD Ryzen Master | 3.1.0.5185 | - | https://www.amd.com/en/products/software/ryzen-master.html | CPU monitoring, PBO and Curve Optimizer tuning for Ryzen desktop parts. AMD's download page always serves the current build. |
| HWiNFO64 | 8.48 | - | https://www.hwinfo.com/download/ | Sensor/monitoring tool used throughout the 08-hardware-tuning guides to read FCLK/UCLK/MCLK, voltages and temperatures. |
| LG OnScreen Control | 9.43 | - | https://www.lg.com/us/support | Search the LG support site for your exact monitor model to find the current OnScreen Control build and its bundled ICM color profile; LG does not publish a stable direct download URL per model. |

