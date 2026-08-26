#Requires -RunAsAdministrator
<#
.SYNOPSIS
    WSL Windows-side setup - pairs with setup-wsl.sh.
.DESCRIPTION
    Run from an ELEVATED PowerShell (Win+X -> Terminal (Admin)).
    Idempotent: safe to run multiple times.
#>

$ErrorActionPreference = "Stop"

function Write-Step {
    param([string]$Number, [string]$Message)
    Write-Host "`n[$Number/9] $Message" -ForegroundColor Cyan
}
function Write-Ok { param([string]$Message) Write-Host "    OK $Message" -ForegroundColor Green }
function Write-Skip { param([string]$Message) Write-Host "    -> $Message" -ForegroundColor DarkGray }
function Write-Warn { param([string]$Message) Write-Host "    ! $Message" -ForegroundColor Yellow }

$needsReboot = $false

Write-Step 1 "Enabling Windows features (VirtualMachinePlatform + WSL)"
foreach ($feature in @("VirtualMachinePlatform", "Microsoft-Windows-Subsystem-Linux")) {
    $info = & dism.exe /online /get-featureinfo /featurename:$feature 2>&1 | Out-String
    if ($info -match "State\s*:\s*Enabled") {
        Write-Skip "$feature already enabled"
    } else {
        Write-Host "    Enabling $feature (via DISM)..." -ForegroundColor DarkGray
        & dism.exe /online /enable-feature /featurename:$feature /all /norestart | Out-Host
        if ($LASTEXITCODE -eq 3010) { $needsReboot = $true }
        Write-Ok "$feature enabled"
    }
}

Write-Step 2 "Configuring WslService"
$wslService = Get-Service -Name WslService -ErrorAction SilentlyContinue
if ($null -eq $wslService) {
    Write-Warn "WslService does not exist yet - it will be created after reboot/WSL install."
} else {
    if ($wslService.StartType -eq "Disabled") {
        Set-Service -Name WslService -StartupType Manual
        Write-Ok "WslService: StartupType set to Manual"
    } else {
        Write-Skip "WslService is already $($wslService.StartType)"
    }
    if ($wslService.Status -ne "Running") {
        try { Start-Service WslService; Write-Ok "WslService started" }
        catch { Write-Warn "Could not start WslService right now: $_" }
    }
}

Write-Step 3 "Setting WSL 2 as the default version"
$null = wsl --set-default-version 2 2>&1
Write-Ok "Default version = 2"

Write-Step 4 "Checking for an Ubuntu distro (any version)"
$previousEncoding = [Console]::OutputEncoding
[Console]::OutputEncoding = [System.Text.Encoding]::Unicode
$distros = (wsl -l -q 2>&1) |
    ForEach-Object { ($_ -replace "[^\x20-\x7E]", "").Trim() } |
    Where-Object { $_ }
[Console]::OutputEncoding = $previousEncoding
Write-Host "    Distros detected: $($distros -join ', ')" -ForegroundColor DarkGray
$ubuntuInstalled = $distros | Where-Object { $_ -match "^Ubuntu(-\d+\.\d+)?$" }
if ($ubuntuInstalled) {
    Write-Skip "Ubuntu is already installed as: $($ubuntuInstalled -join ', ')"
} else {
    Write-Host "    Installing Ubuntu-24.04 (non-interactive)..." -ForegroundColor DarkGray
    wsl --install -d Ubuntu-24.04 --no-launch
    Write-Warn "Ubuntu-24.04 installed. Open the 'Ubuntu' app from the Start menu and create a Linux user/password before continuing."
}

Write-Step 5 "Installing usbipd-win (USB/IP passthrough)"
$wingetCommand = Get-Command winget -ErrorAction SilentlyContinue
if ($null -eq $wingetCommand) {
    Write-Warn "winget not found. Install manually from https://github.com/dorssel/usbipd-win/releases"
} else {
    $listed = (winget list --id dorssel.usbipd-win 2>&1 | Out-String)
    if ($listed -match "dorssel\.usbipd-win") {
        Write-Skip "usbipd-win already installed"
    } else {
        winget install --silent --exact dorssel.usbipd-win --accept-package-agreements --accept-source-agreements
        Write-Ok "usbipd-win installed"
    }
}

Write-Step 6 "Windows Defender: exclusions for WSL (I/O performance)"
$defenderActive = $false
try {
    $mpStatus = Get-MpComputerStatus -ErrorAction Stop
    $defenderActive = $mpStatus.AntivirusEnabled
} catch {
    $defenderActive = $false
}

if (-not $defenderActive) {
    Write-Warn "Windows Defender is inactive (likely a third-party antivirus is managing this). Skipping exclusions."
    Write-Warn "If you want exclusions in your corporate antivirus, configure these paths manually:"
    Write-Warn "    $env:LOCALAPPDATA\Packages\CanonicalGroupLimited.Ubuntu*"
    Write-Warn "    $env:LOCALAPPDATA\Docker\wsl"
    Write-Warn "    Processes: vmmem.exe, wsl.exe, wslhost.exe, wslservice.exe, vmcompute.exe"
} else {
    $exclusionPaths = @(
        "$env:LOCALAPPDATA\Packages\CanonicalGroupLimited.Ubuntu*",
        "$env:LOCALAPPDATA\Docker\wsl"
    )
    $exclusionProcesses = @("vmmem.exe", "wsl.exe", "wslhost.exe", "wslservice.exe", "vmcompute.exe")

    $currentPaths = (Get-MpPreference).ExclusionPath
    foreach ($path in $exclusionPaths) {
        if ($currentPaths -contains $path) {
            Write-Skip "Path already excluded: $path"
        } else {
            try {
                Add-MpPreference -ExclusionPath $path -ErrorAction Stop
                Write-Ok "Path excluded: $path"
            } catch {
                Write-Warn "Failed to exclude path ${path}: $_"
            }
        }
    }
    $currentProcesses = (Get-MpPreference).ExclusionProcess
    foreach ($processName in $exclusionProcesses) {
        if ($currentProcesses -contains $processName) {
            Write-Skip "Process already excluded: $processName"
        } else {
            try {
                Add-MpPreference -ExclusionProcess $processName -ErrorAction Stop
                Write-Ok "Process excluded: $processName"
            } catch {
                Write-Warn "Failed to exclude process ${processName}: $_"
            }
        }
    }
}

Write-Step 7 "Updating the WSL kernel"
wsl --update 2>&1 | Out-Host
Write-Ok "WSL kernel checked"

Write-Step 8 "Shutting down the WSL VM (to apply .wslconfig / /etc/wsl.conf written by the .sh script)"
wsl --shutdown
Write-Ok "VM shut down"

Write-Step 9 "Final status"
Write-Host "    WSL version:" -NoNewline; wsl --version 2>&1 | Select-Object -First 1 | ForEach-Object { Write-Host " $_" }
Write-Host "    Installed distros:"
wsl -l -v

$wslScriptPath = & wsl wslpath -a (Join-Path $PSScriptRoot 'setup-wsl.sh').Replace('\', '/')

Write-Host ""
if ($needsReboot) {
    Write-Host "REBOOT REQUIRED" -ForegroundColor Red -BackgroundColor Black
    Write-Host "Windows features were enabled. Restart the PC before continuing." -ForegroundColor Yellow
    Write-Host "After rebooting:" -ForegroundColor Yellow
    Write-Host "  1. Open the 'Ubuntu' app and create a Linux user/password" -ForegroundColor Yellow
    Write-Host "  2. Inside Ubuntu, run: bash '$wslScriptPath'" -ForegroundColor Yellow
} else {
    Write-Host "Windows-side setup complete." -ForegroundColor Green
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Cyan
    Write-Host "  1. If Ubuntu was just installed: open 'Ubuntu' from the Start menu and create a user/password"
    Write-Host "  2. Inside WSL, run the Linux-side setup:"
    Write-Host "     bash '$wslScriptPath'"
}
