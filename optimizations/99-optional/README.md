# 99-optional

Items with a **significant trade-off**, or only useful in specific scenarios. None of these run
through `apply-all.ps1`. Apply them manually if you want them.

## enable-remote-desktop.bat (Win11 Pro/Enterprise)

Enables the RDP **server** (lets other machines connect to this PC via `mstsc`). Applies:
- `fDenyTSConnections=0` (allows connections)
- `UserAuthentication=1` (forces NLA — more secure)
- Opens the "Remote Desktop" firewall rule
- Ensures the `TermService` service is Automatic and running

**Does not work on Windows 11 Home** — Home only ships the client (`mstsc.exe`), not the
server. Check with `winver`.

**Prerequisite**: your user account needs a non-empty password.

**Reversal**:
```cmd
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server" /v fDenyTSConnections /t REG_DWORD /d 1 /f
netsh advfirewall firewall set rule group="remote desktop" new enable=No
```

## enable-virtualization-features.bat (dev/VM)

Enables Hyper-V + WSL + VirtualMachinePlatform + HypervisorPlatform + Containers + Windows
Sandbox + .NET 3.5. **Requires a reboot**.

**Do not run this on a PC used only for browsing/gaming** — Hyper-V uses ~500 MB of RAM and
adds ~2–3s to boot time. In exchange, you get:
- Hyper-V: VMs through Hyper-V Manager.
- WSL/VirtualMachinePlatform: `wsl --install -d Ubuntu` works.
- HypervisorPlatform: VirtualBox/VMware can coexist with Hyper-V.
- Containers: Docker Desktop works.
- Windows Sandbox: a disposable environment for testing suspicious `.exe` files.
- NetFx3: some legacy apps (older installers) still ask for it.

**Reversal**: `dism /online /disable-feature /featurename:<name> /norestart` for each one.

## setup-wsl.ps1 + setup-wsl.sh (dev/WSL)

Full **WSL2 + Ubuntu 24.04** setup, in 2 steps. Unlike `enable-virtualization-features.bat`
(which only turns the *features* on), this pair actually **installs Ubuntu** and configures a
dev environment inside it.

| File | Side | What it does |
|---|---|---|
| `setup-wsl.ps1` | Windows (elevated PowerShell) | 9 steps: VMP+WSL features, WslService, default version 2, installs Ubuntu-24.04, usbipd-win via winget, Defender exclusions, `wsl --update`. |
| `setup-wsl.sh` | Linux (inside Ubuntu) | 13 steps: apt update, build-essential, git, Node 22 LTS via nvm, a Python toolchain, `~/.bashrc` config, `.wslconfig` + `/etc/wsl.conf`. Reads `GIT_USER_NAME`/`GIT_USER_EMAIL` from the environment or a gitignored `.env` (see `.env.example`) and skips the git-identity step silently if neither is set. A legacy Python 3.8 toolchain (deadsnakes PPA, `python3.8*` packages, the `get-pip` bootstrap, and repointing the system `python` command at 3.8) is behind an explicit `--legacy-python` flag, off by default — repointing `python` system-wide at an EOL release is not something this script does without being asked. |

Both are **idempotent** (safe to run multiple times).

**How to run it (in order):**

1. **Windows side** — elevated PowerShell: `powershell.exe -ExecutionPolicy Bypass -File .\setup-wsl.ps1`
   - If the Windows features weren't already enabled, it asks for a **reboot** at the end.
     Restart and run it again (it's idempotent).
   - Open the **Ubuntu** app from the Start menu and create a Linux user/password on first run.

2. **Linux side** — inside Ubuntu, run the command `setup-wsl.ps1` prints at the end (it
   resolves the Windows path to this script automatically).

**Reversal**:
```powershell
wsl --unregister Ubuntu-24.04
dism /online /disable-feature /featurename:Microsoft-Windows-Subsystem-Linux /norestart
dism /online /disable-feature /featurename:VirtualMachinePlatform /norestart
# reboot
```
Defender exclusions that were added stay in place until removed with `Remove-MpPreference`.

## disable-program-bloat.ps1 (programs installed by this toolkit)

Disables **services + scheduled tasks + startup entries** for programs under `programs/core/`
and `programs/dev/` that are known for bloat (auto-updaters, telemetry, RAM-resident startup
helpers). Idempotent.

### Section 1 — Services (`Set-Service` StartupType)

| Service | Mode | Why |
|---|---|---|
| `AdobeARMservice` | Disabled | Adobe Reader update agent — unnecessary, Reader updates itself from within the app |
| `AGSService`, `AGMService` | Disabled | Adobe Genuine Software Integrity/Monitor — license telemetry |
| `NvTelemetryContainer` | Disabled | NVIDIA telemetry — usage collection |
| `ClickToRunSvc` (Office) | **Manual** | Starts when Word/Excel opens. Do NOT disable it — that breaks Office |
| `TeamViewer` | **Manual** | TeamViewer only starts when you open the app |
| `com.docker.service` (Docker Desktop) | **Manual** | Docker only runs when you open Docker Desktop |

### Section 2 — Scheduled tasks (disable)

Adobe Acrobat Update · CCleaner Update · Office background/telemetry tasks (4) · Windows
CEIP/Compatibility Appraiser/ProgramDataUpdater · Brave Update (wildcard) · NVIDIA Driver/Profile
Update (wildcard) · Edge/Google Update (wildcard).

### Section 3 — Startup entries (HKCU + HKLM Run keys)

Removes the auto-launch entry for: Spotify · Discord · Steam · Battle.net Helper · Slack ·
Postman · GitHub Desktop · Brave Update · Adobe ARM/AAM/GC · OneDrive (comment this one out if
you actively use it) · Edge AutoLaunch.

### How to run it

```powershell
pwsh.exe -ExecutionPolicy Bypass -File .\disable-program-bloat.ps1
```

To skip one of the 3 sections, comment out its function call in the `# === EXECUTION ===`
section at the bottom of the script.

### Reversal

Every item is reversible individually — the script prints the exact commands in its final
summary. For example, to re-add Spotify to startup, either reopen Spotify once (it re-registers
its own startup entry) or add the Run-key value back manually with
`New-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name Spotify -Value '<path to Spotify.exe> --autostart' -PropertyType String`.

## New-PuttySessions.ps1

Bulk-creates PuTTY saved sessions from a CSV file, so you don't have to re-enter host details by
hand on a new machine.

1. Copy `hosts.example.csv` to `hosts.csv` (gitignored) next to this script.
2. Fill in your own `SessionName,HostName,Port,Username` rows.
3. Run `powershell -ExecutionPolicy Bypass -File .\New-PuttySessions.ps1` (add `-Force` to
   overwrite sessions that already exist).

**Reversal**: delete the session under PuTTY's own session manager, or
`Remove-Item "HKCU:\Software\SimonTatham\PuTTY\Sessions\<name>"`.
