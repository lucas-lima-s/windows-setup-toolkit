# Programs

Generated from `manifests/programs.core.json` and `manifests/programs.dev.json` by `tools/New-ManifestReport.ps1`. Do not edit by hand — edit the JSON and re-run the tool.

No binaries are tracked in this repository. Download each program from the vendor URL below; `tools/Get-Programs.ps1` automates that and verifies the checksum where one is recorded.

A recorded SHA-256 attests to the exact file the author downloaded on `sha256CapturedOn`, not to a hash published by the vendor — vendors rarely publish one. Treat it as "this is the bit-for-bit file this manifest was built against," not as an independently verified signature.

`urlKind` meaning: `pinned` = a versioned URL plus a captured SHA-256; `evergreen` = a stable URL that always serves the vendor's current build, so no hash is recorded (it would go stale and lie); `manual` = no direct download exists (login wall, JavaScript-generated mirror, etc.) — see the notes column.

## Core

| Name | Version | urlKind | URL | SHA-256 | Notes |
|---|---|---|---|---|---|
| Visual C++ Redistributable AIO | 0.104.0 | evergreen | https://github.com/abbodi1406/vcredist/releases/latest | - | Release asset is VisualCppRedist_AIO_x86_x64.exe. Bundles every still-supported Microsoft VC++ redistributable (2005-2022) in one silent installer. |
| DirectX End-User Runtime | 9.29.1974.1 | evergreen | https://www.microsoft.com/download/details.aspx?id=35 | - | Web installer stub; it fetches the current runtime components at run time regardless of the version pinned here. |
| Java Runtime Environment 8 | 8u491 | evergreen | https://www.java.com/download/manual.jsp | - | Windows Offline (64-bit) build. The manual download page always serves the current 8.x release. |
| Display Driver Uninstaller | 18.1.5.3 | pinned | https://www.wagnardsoft.com/forums/viewtopic.php?t=1256 | f5923e10115f... | Run before reinstalling a GPU driver, in Safe Mode where possible. |
| HWMonitor | 1.63 | pinned | https://download.cpuid.com/hwmonitor/hwmonitor_1.63.exe | 6c8faba47687... |  |
| 7-Zip | 26.01 | evergreen | https://www.7-zip.org/ | - | x64 build. Homepage links always point at the current release. |
| Ditto | 3.25.113.0 | evergreen | https://github.com/sabrogden/Ditto/releases/latest | - | Clipboard manager. |
| Lightshot | stable | evergreen | https://app.prntscr.com/build/setup-lightshot.exe | - | Screenshot tool. |
| Brave Browser | latest | evergreen | https://referrals.brave.com/latest/BraveBrowserSetup.exe | - |  |
| Microsoft 365 (Click-to-Run) | latest | manual | https://account.microsoft.com/ | - | Sign in at account.microsoft.com, then Apps > Install Office. The Click-to-Run bootstrapper (OfficeSetup.exe) is only generated after that login step, so there is no direct download URL to automate. |
| Adobe Acrobat Reader DC | 26.001.21563 | pinned | https://get.adobe.com/reader/enterprise/ | b6688fca29da... | MUI x64 (multilingual) build. |
| Visual Studio Code | 1.121.0 | evergreen | https://code.visualstudio.com/sha/download?build=stable&os=win32-x64 | - | Stable, version-independent redirect URL. |
| AutoHotkey v2 | 2.0.26 | evergreen | https://www.autohotkey.com/download/ahk-v2.exe | - |  |
| Discord | latest | evergreen | https://discord.com/api/download?platform=win | - |  |
| TeamViewer (Full) | 15.76.6 | evergreen | https://dl.teamviewer.com/download/TeamViewer_Setup_x64.exe | - | URL has no version segment and always serves the current release, even though the observed version is pinned above. |
| VLC media player | 3.0.23 | pinned | https://download.videolan.org/pub/videolan/vlc/3.0.23/win64/vlc-3.0.23-win64.exe | 20ad19134868... |  |
| Spotify | stub | evergreen | https://download.scdn.co/SpotifySetup.exe | - |  |
| Stremio | 5.0.21 | pinned | https://dl.strem.io/stremio-shell-ng/v5.0.21/StremioSetup-v5.0.21_x64.exe | 36cbb5234320... |  |
| qBittorrent | 5.2.0 | evergreen | https://github.com/qbittorrent/qBittorrent/releases/latest | - |  |
| Steam | 2.10.91.91 | evergreen | https://cdn.cloudflare.steamstatic.com/client/installer/SteamSetup.exe | - |  |
| Battle.net | stub | evergreen | https://downloader.battle.net/download/getInstallerForGame?os=win&gameProgram=BATTLENET_APP&version=Live | - |  |
| Kaspersky Standard (pt-BR) | 21.25.7.504 | manual | https://www.kaspersky.com.br/downloads/standard | - | Kaspersky removed direct public download URLs after the 2024 Free-to-Standard rebrand. Download manually from the vendor page and re-check the version each refresh. |
| CCleaner (Free) | 7.07.1313 | evergreen | https://bits.avcdn.net/productfamily_CCLEANER7/insttype_FREE/platform_WIN/installertype_ONLINE/build_RELEASE | - | Free online-installer stub, not the Pro build. |

## Dev

| Name | Version | urlKind | URL | SHA-256 | Notes |
|---|---|---|---|---|---|
| .NET SDK 10 | 10.0.300 | pinned | https://dotnet.microsoft.com/download/dotnet/10.0 | c8b290d4dd04... |  |
| Vulkan SDK | 1.4.350.0 | evergreen | https://sdk.lunarg.com/sdk/download/latest/windows/vulkan-sdk.exe | - | Only needed for graphics development. |
| Python 3.14 | 3.14.5 | pinned | https://www.python.org/downloads/windows/ | f9c09f5ed6f7... | Current Python release. |
| Python 3.8 (last Windows-installer release) | 3.8.10 | pinned | https://www.python.org/ftp/python/3.8.10/python-3.8.10-amd64.exe | 7628244cb534... | 3.8.10 is the last Python 3.8 release with an official Windows installer. 3.8.11 through the end of the 3.8 line (EOL 2024-10) shipped as source-only security releases with no Windows/macOS installers; if you need a later 3.8.x security fix on Windows you must build it yourself from https://www.python.org/ftp/python/3.8.19/Python-3.8.19.tgz (or another 3.8.x source tarball under the same path). python.org's release page for 3.8.10 only publishes an MD5 checksum for this installer, not SHA-256; the value here was computed directly from the downloaded file. |
| Python 2.7.18 (x86) | 2.7.18 | pinned | https://www.python.org/ftp/python/2.7.18/python-2.7.18.msi | d901802e9002... | Last release in the Python 2.x series. Python 2 reached end-of-life on 2020-01-01 and will never receive another update. 32-bit build (no .amd64 suffix). |
| Eclipse Temurin JDK 21 (LTS) | 21 (latest GA) | evergreen | https://api.adoptium.net/v3/installer/latest/21/ga/windows/x64/jdk/hotspot/normal/eclipse | - |  |
| NVM for Windows | 1.2.2 | evergreen | https://github.com/coreybutler/nvm-windows/releases/latest | - | Run "nvm install lts" after installing. |
| Git for Windows | 2.54.0 | evergreen | https://github.com/git-for-windows/git/releases/latest | - |  |
| TortoiseGit | 2.18.0.1 | pinned | https://download.tortoisegit.org/tgit/ | cbf7d52aa0ec... | Requires Git for Windows to already be installed. |
| GitHub Desktop | latest | evergreen | https://central.github.com/deployments/desktop/desktop/latest/win32 | - |  |
| PyCharm Professional | 2026.1.2 | pinned | https://www.jetbrains.com/pycharm/download/other.html | aa65869bad34... | Requires a JetBrains license. |
| Notepad++ (x64) | 8.9.6 | evergreen | https://github.com/notepad-plus-plus/notepad-plus-plus/releases/latest | - |  |
| Notepad Replacer | 1.6c | pinned | https://www.binaryfortress.com/NotepadReplacer/ | d3115067c131... | Redirects the built-in Notepad to Notepad++. |
| Obsidian | 1.12.7 | evergreen | https://github.com/obsidianmd/obsidian-releases/releases/latest | - |  |
| Paint.NET | 5.1.12 | evergreen | https://github.com/paintdotnet/release/releases/latest | - | Extract .install.x64.exe from the release zip. |
| WinMerge | 2.16.56 | evergreen | https://github.com/WinMerge/winmerge/releases/latest | - |  |
| Docker Desktop | latest | evergreen | https://desktop.docker.com/win/main/amd64/Docker%20Desktop%20Installer.exe | - |  |
| IIS Express | 10.0 | pinned | https://download.microsoft.com/download/c/e/8/ce8d18f5-d4c0-45b5-b531-adecd637a1aa/iisexpress_amd64_en-US.msi | 18304fe8a65e... |  |
| Oracle VirtualBox | 7.2.8 | pinned | https://download.virtualbox.org/virtualbox/ | ae5415cc968c... | Direct asset pattern: <version>/VirtualBox-<version>-<build>-Win.exe. |
| Postman | latest | evergreen | https://dl.pstmn.io/download/latest/win64 | - |  |
| DB Browser for SQLite | 3.13.1 | evergreen | https://github.com/sqlitebrowser/sqlitebrowser/releases/latest | - |  |
| SQL Server Management Studio 21 | 21 | evergreen | https://aka.ms/ssms/21/release/vs_SSMS.exe | - | Visual Studio-style bootstrapper installer. |
| WinSCP | 6.5.6 | pinned | https://master.dl.sourceforge.net/project/winscp/WinSCP/6.5.6/WinSCP-6.5.6-Setup.exe?viasf=1 | 4488c493bafc... | SourceForge master-mirror URL; the winscp.net CDN requires a signed token that curl/Invoke-WebRequest cannot mint. |
| PuTTY | 0.83 | pinned | https://the.earth.li/~sgtatham/putty/latest/w64/ | aa8e5036d973... |  |
| PingPlotter Free | 5.x | evergreen | https://www.pingplotter.com/downloads/pingplotter_install.exe | - |  |
| Android Platform Tools (ADB) | rolling | evergreen | https://dl.google.com/android/repository/platform-tools-latest-windows.zip | - | ZIP archive; extract the platform-tools/ folder. |
| usbipd-win | 5.3.0 | evergreen | https://github.com/dorssel/usbipd-win/releases/latest | - | Release asset usbipd-win_<version>_x64.msi. Lets a USB device be attached from Windows into WSL (usbipd attach --wsl --busid X-Y). Also installed by optimizations/99-optional/setup-wsl.ps1. |
| Slack | 4.50.121 | pinned | https://downloads.slack-edge.com/desktop-releases/windows/x64/ | 2e53dfa92197... | MSIX package. |
| System Informer | 4.0.26133.456 | evergreen | https://github.com/winsiderss/si-builds/releases/latest | - | Actively maintained fork of Process Hacker. |
| TechPowerUp GPU-Z | 2.69.0 | manual | https://www.techpowerup.com/download/techpowerup-gpu-z/ | - | TechPowerUp serves a time-signed mirror URL generated by JavaScript on the download page, so there is no stable direct link to automate. |
| KeePass 2 | 2.61.1 | pinned | https://master.dl.sourceforge.net/project/keepass/KeePass%202.x/2.61.1/KeePass-2.61.1-Setup.exe?viasf=1 | 9923a8b228fe... | SourceForge master-mirror URL. |
| Rufus | 4.14 | evergreen | https://github.com/pbatard/rufus/releases/latest | - | Standalone executable; no installation step. |
| FortiClient VPN | 7.4.3.4799 | evergreen | https://links.fortinet.com/forticlient/win/vpnagent | - | Online installer stub (~5 MB). Fortinet tends to serve the latest VPN-only build from this URL; if it stops matching, check https://www.fortinet.com/support/product-downloads manually. |
| Claude Desktop | 1.8555.0 | evergreen | https://claude.ai/api/desktop/win32/x64/setup/latest/redirect | - | Stub installer (~7 MB) that downloads the full app on first run; the app self-updates afterward. |
| Codex CLI | 0.133.0 | evergreen | https://github.com/openai/codex/releases/latest | - | Grab the codex-x86_64-pc-windows-msvc.exe.zip asset and extract with 7-Zip. Single codex.exe binary (MSVC release, no VC++ runtime dependency). |

