#Requires -Version 5.1
<#
.SYNOPSIS
    Master script: applies every optimization in this package in order, with
    automatic registry backup and a final validation pass.
.DESCRIPTION
    Flow: elevate admin -> banner -> notebook/desktop detection -> backup ->
    apply 02..10 -> validation -> reboot.
    Non-interactive mode: -Unattended [-MachineType notebook|desktop]
        [-HeavyCleanup] [-RebootWhenDone]
    -DryRun prints every reg/.bat invocation it would run without executing
    any of them - safe to run in CI or on a machine you don't want to touch.
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\apply-all.ps1
.EXAMPLE
    pwsh -NoProfile -File .\apply-all.ps1 -DryRun -Unattended -MachineType desktop
#>

param(
    [switch]$Unattended,
    [ValidateSet('notebook', 'desktop')][string]$MachineType,
    [switch]$HeavyCleanup,
    [switch]$RebootWhenDone,
    [switch]$DryRun
)

if (-not $DryRun -and -not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]'Administrator')) {
    Write-Host "Elevating to administrator..." -ForegroundColor Yellow
    $argList = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ('"{0}"' -f $PSCommandPath))
    if ($Unattended) { $argList += '-Unattended' }
    if ($MachineType) { $argList += @('-MachineType', $MachineType) }
    if ($HeavyCleanup) { $argList += '-HeavyCleanup' }
    if ($RebootWhenDone) { $argList += '-RebootWhenDone' }
    Start-Process powershell.exe -ArgumentList $argList -Verb RunAs
    exit
}

$ErrorActionPreference = 'Continue'
$root = $PSScriptRoot
$backupDir = Join-Path $root '_backup'
$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$logPath = Join-Path $backupDir ("apply-$timestamp.log")
New-Item -ItemType Directory -Force -Path $backupDir | Out-Null
if (-not $DryRun) {
    Start-Transcript -Path $logPath -Append | Out-Null
}

function Write-Banner {
    param([string]$Text)
    Write-Host ""
    Write-Host ("=" * 70) -ForegroundColor Cyan
    Write-Host $Text -ForegroundColor Cyan
    Write-Host ("=" * 70) -ForegroundColor Cyan
}

function Import-RegFile {
    param([string]$Path)
    if ($DryRun) {
        Write-Host "  [DRY RUN] reg.exe import `"$Path`"" -ForegroundColor DarkCyan
        return
    }
    if (-not (Test-Path $Path)) {
        Write-Host "  [SKIP] $Path not found" -ForegroundColor Yellow
        return
    }
    & reg.exe import $Path 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  [OK]   $(Split-Path $Path -Leaf)" -ForegroundColor Green
    } else {
        Write-Host "  [ERROR] $(Split-Path $Path -Leaf) (exit=$LASTEXITCODE)" -ForegroundColor Red
    }
}

function Invoke-Bat {
    param([string]$Path)
    if ($DryRun) {
        Write-Host "  [DRY RUN] cmd.exe /c `"$Path`"" -ForegroundColor DarkCyan
        return
    }
    if (-not (Test-Path $Path)) {
        Write-Host "  [SKIP] $Path not found" -ForegroundColor Yellow
        return
    }
    & cmd.exe /c "`"$Path`"" 2>&1 | Out-Host
    Write-Host "  [OK]   $(Split-Path $Path -Leaf)" -ForegroundColor Green
}

# ============================================================
# Pre-flight: fail fast if a referenced file is missing, before
# touching anything.
# ============================================================
$plannedRelativePaths = @(
    '02-system-debloat\telemetry-services.reg',
    '02-system-debloat\content-delivery.reg',
    '02-system-debloat\copilot-widgets.reg',
    '02-system-debloat\browser-background.reg',
    '02-system-debloat\recall-and-ai.reg',
    '02-system-debloat\disable-telemetry-tasks.bat',
    '03-gaming-performance\gpu-scheduling.reg',
    '03-gaming-performance\game-bar-off.reg',
    '04-security\disable-core-isolation.reg',
    '05-privacy\app-permissions.reg',
    '05-privacy\configure-dns-cloudflare.bat',
    '06-ui-tweaks\explorer.reg',
    '06-ui-tweaks\quality-of-life.reg',
    '06-ui-tweaks\accessibility-off.reg',
    '07-power\disable-fast-startup.reg',
    '07-power\notebook-power-balanced.bat',
    '07-power\ultimate-performance-desktop.bat',
    '10-developer\dev-mode-longpaths.reg',
    '11-terminal\powershell-executionpolicy.bat',
    '10-developer\enable-sudo.bat',
    '09-cleanup\enable-storage-sense.reg',
    '09-cleanup\windows-update-cache.bat',
    '09-cleanup\component-store-cleanup.bat',
    '09-cleanup\disk-cleanup.bat'
)
$missing = $plannedRelativePaths | Where-Object { -not (Test-Path (Join-Path $root $_)) }
if ($missing.Count -gt 0) {
    Write-Banner "Pre-flight check failed"
    Write-Host "The following referenced files are missing:" -ForegroundColor Red
    foreach ($path in $missing) { Write-Host "  - $path" -ForegroundColor Red }
    if (-not $DryRun) { Stop-Transcript | Out-Null }
    exit 1
}

Write-Banner "Windows 11 optimization package"
Write-Host "Folder: $root"
if ($DryRun) {
    Write-Host "Mode:   DRY RUN - nothing will be changed" -ForegroundColor Yellow
} else {
    Write-Host "Log:    $logPath"
}
Write-Host ""
Write-Host "Will be applied in order:"
Write-Host "  02 - Debloat: telemetry, CEIP tasks, ads, Copilot/Widgets, browser background"
Write-Host "  03 - Gaming: Hardware GPU Scheduling, Game Bar off, Game Mode on"
Write-Host "  04 - Security: HVCI/VBS OFF (no-Valorant profile - recovers FPS)"
Write-Host "  05 - Privacy: app permissions deny (camera/mic kept) + Cloudflare Family DNS + DoH"
Write-Host "  06 - UI: classic Win10 context menu, dark theme, QoL (End task, seconds), accessibility off"
Write-Host "  07 - Power: notebook OR desktop profile depending on your choice"
Write-Host "  09 - Cleanup: Storage Sense + optional disk/DISM/WU cache (takes 5-15 min)"
Write-Host "  10 - Developer: Dev Mode + Long Paths + PowerShell RemoteSigned + sudo (Win11 24H2+)"
Write-Host ""
Write-Host "NOT applied:"
Write-Host "  01 - autounattend.xml (used BEFORE Windows is installed)"
Write-Host "  08 - hardware-tuning (standalone, run it on demand)"
Write-Host "  11 - setup-terminal.ps1 (opt-in, installs software)"
Write-Host "  99 - Hyper-V/WSL/Containers/Sandbox, and other optional items"
Write-Host ""

if (-not $Unattended) {
    $response = Read-Host "Continue? [Y/n]"
    if ($response -match '^[nN]') {
        Write-Host "Cancelled." -ForegroundColor Yellow
        if (-not $DryRun) { Stop-Transcript | Out-Null }
        exit
    }
}

Write-Banner "Machine type"
$hasBattery = $null -ne (Get-CimInstance -ClassName Win32_Battery -ErrorAction SilentlyContinue)
$defaultChoice = if ($hasBattery) { 'N' } else { 'D' }
if ($hasBattery) {
    Write-Host "Auto-detected: NOTEBOOK (battery present)" -ForegroundColor Green
} else {
    Write-Host "Auto-detected: DESKTOP (no battery)" -ForegroundColor Green
}
if ($Unattended) {
    $choice = if ($MachineType) { $MachineType.Substring(0, 1).ToUpper() } else { $defaultChoice }
    Write-Host "[unattended] Machine type: $choice" -ForegroundColor DarkGray
} else {
    $choice = Read-Host "[N]otebook / [D]esktop / [C]ancel [$defaultChoice]"
    if ([string]::IsNullOrWhiteSpace($choice)) { $choice = $defaultChoice }
}

switch -Regex ($choice) {
    '^[nN]' { $machineType = 'notebook' }
    '^[dD]' { $machineType = 'desktop' }
    '^[cC]' { Write-Host "Cancelled." -ForegroundColor Yellow; if (-not $DryRun) { Stop-Transcript | Out-Null }; exit }
    default { Write-Host "Invalid answer. Aborting." -ForegroundColor Red; if (-not $DryRun) { Stop-Transcript | Out-Null }; exit }
}
Write-Host "Machine: $machineType" -ForegroundColor Cyan

Write-Banner "Registry key backup"
if ($DryRun) {
    Write-Host "  [DRY RUN] skipped" -ForegroundColor DarkCyan
} else {
    $keysToBackup = @(
        @{ Path = 'HKLM\SYSTEM\CurrentControlSet\Services\DiagTrack'; Name = 'diagtrack' }
        @{ Path = 'HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection'; Name = 'datacollection' }
        @{ Path = 'HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name = 'contentdelivery' }
        @{ Path = 'HKCU\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo'; Name = 'advertisinginfo' }
        @{ Path = 'HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers'; Name = 'graphicsdrivers' }
        @{ Path = 'HKLM\SOFTWARE\Policies\Microsoft\Windows\DeviceGuard'; Name = 'deviceguard' }
        @{ Path = 'HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'explorer-advanced' }
        @{ Path = 'HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize'; Name = 'themes' }
        @{ Path = 'HKCU\System\GameConfigStore'; Name = 'gameconfig' }
        @{ Path = 'HKCU\Software\Microsoft\Windows\CurrentVersion\GameDVR'; Name = 'gamedvr' }
        @{ Path = 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore'; Name = 'app-permissions' }
        @{ Path = 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock'; Name = 'devmode' }
        @{ Path = 'HKLM\SYSTEM\CurrentControlSet\Control\FileSystem'; Name = 'filesystem' }
        @{ Path = 'HKCU\Control Panel\Accessibility'; Name = 'accessibility' }
        @{ Path = 'HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings'; Name = 'taskbar-developer' }
    )
    foreach ($key in $keysToBackup) {
        $exportPath = Join-Path $backupDir ($key.Name + '.reg')
        & reg.exe export $key.Path $exportPath /y 2>$null | Out-Null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  [OK]   $($key.Path)" -ForegroundColor Green
        } else {
            Write-Host "  [SKIP] $($key.Path) (key does not exist)" -ForegroundColor DarkGray
        }
    }
    powercfg /list | Out-File (Join-Path $backupDir 'power-plans-before.txt') -Encoding UTF8
    Get-Service DiagTrack, dmwappushservice, diagsvc -ErrorAction SilentlyContinue |
        Select-Object Name, StartType, Status |
        Out-File (Join-Path $backupDir 'services-before.txt') -Encoding UTF8
}

Write-Banner "02 - System Debloat"
Import-RegFile (Join-Path $root '02-system-debloat\telemetry-services.reg')
Import-RegFile (Join-Path $root '02-system-debloat\content-delivery.reg')
Import-RegFile (Join-Path $root '02-system-debloat\copilot-widgets.reg')
Import-RegFile (Join-Path $root '02-system-debloat\browser-background.reg')
Import-RegFile (Join-Path $root '02-system-debloat\recall-and-ai.reg')
Invoke-Bat (Join-Path $root '02-system-debloat\disable-telemetry-tasks.bat')

Write-Banner "03 - Gaming Performance"
Import-RegFile (Join-Path $root '03-gaming-performance\gpu-scheduling.reg')
Import-RegFile (Join-Path $root '03-gaming-performance\game-bar-off.reg')

Write-Banner "04 - Security (HVCI/VBS OFF - no-Valorant profile)"
Import-RegFile (Join-Path $root '04-security\disable-core-isolation.reg')

Write-Banner "05 - Privacy"
Import-RegFile (Join-Path $root '05-privacy\app-permissions.reg')
Invoke-Bat (Join-Path $root '05-privacy\configure-dns-cloudflare.bat')

Write-Banner "06 - UI Tweaks"
Import-RegFile (Join-Path $root '06-ui-tweaks\explorer.reg')
Import-RegFile (Join-Path $root '06-ui-tweaks\quality-of-life.reg')
Import-RegFile (Join-Path $root '06-ui-tweaks\accessibility-off.reg')

Write-Banner "07 - Power ($machineType)"
Import-RegFile (Join-Path $root '07-power\disable-fast-startup.reg')
if ($machineType -eq 'notebook') {
    Invoke-Bat (Join-Path $root '07-power\notebook-power-balanced.bat')
} else {
    Invoke-Bat (Join-Path $root '07-power\ultimate-performance-desktop.bat')
}

Write-Banner "10 - Developer (Dev Mode + Long Paths + sudo) + ExecutionPolicy (11-terminal)"
Import-RegFile (Join-Path $root '10-developer\dev-mode-longpaths.reg')
Invoke-Bat (Join-Path $root '11-terminal\powershell-executionpolicy.bat')
Invoke-Bat (Join-Path $root '10-developer\enable-sudo.bat')

Write-Banner "09 - Cleanup"
Import-RegFile (Join-Path $root '09-cleanup\enable-storage-sense.reg')
if ($DryRun) {
    Write-Host "  [DRY RUN] heavy cleanup skipped" -ForegroundColor DarkCyan
} else {
    $runCleanup = if ($Unattended) { if ($HeavyCleanup) { 'y' } else { 'n' } } else { Read-Host "Run disk/DISM/Windows Update cleanup now? (takes 5-15 min) [y/N]" }
    if ($runCleanup -match '^[yY]') {
        Invoke-Bat (Join-Path $root '09-cleanup\windows-update-cache.bat')
        Invoke-Bat (Join-Path $root '09-cleanup\component-store-cleanup.bat')
        Invoke-Bat (Join-Path $root '09-cleanup\disk-cleanup.bat')
    } else {
        Write-Host "  [SKIP] Cleanup postponed. Run it manually whenever you want." -ForegroundColor Yellow
    }
}

Write-Banner "Restart Explorer (applies the UI tweaks)"
if ($DryRun) {
    Write-Host "  [DRY RUN] skipped" -ForegroundColor DarkCyan
} else {
    try {
        Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
        Start-Sleep -Milliseconds 500
        Start-Process explorer.exe
        Write-Host "  [OK]   Explorer restarted" -ForegroundColor Green
    } catch {
        Write-Host "  [WARN] Failed to restart Explorer ($_). Sign out/in instead." -ForegroundColor Yellow
    }
}

Write-Banner "Validation"

function Test-Setting {
    param($Name, $Got, $Want)
    if ($Got -eq $Want) {
        Write-Host ("  [OK]   {0}" -f $Name) -ForegroundColor Green
        return $true
    } else {
        $gotDisplay = if ($null -eq $Got) { '<null>' } else { $Got }
        Write-Host ("  [FAIL] {0} (expected={1}, got={2})" -f $Name, $Want, $gotDisplay) -ForegroundColor Red
        return $false
    }
}

if ($DryRun) {
    Write-Host "  [DRY RUN] skipped - nothing was changed to validate" -ForegroundColor DarkCyan
} else {
    $totalChecks = 0
    $passedChecks = 0

    $got = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' HwSchMode -ErrorAction SilentlyContinue).HwSchMode
    if (Test-Setting "HwSchMode = 2 (Hardware GPU Scheduling)" $got 2) { $passedChecks++ }; $totalChecks++

    $got = (Get-ItemProperty 'HKCU:\System\GameConfigStore' GameDVR_Enabled -ErrorAction SilentlyContinue).GameDVR_Enabled
    if (Test-Setting "GameDVR_Enabled = 0" $got 0) { $passedChecks++ }; $totalChecks++

    $got = (Get-Service DiagTrack -ErrorAction SilentlyContinue).StartType
    if (Test-Setting "DiagTrack service Disabled" $got 'Disabled') { $passedChecks++ }; $totalChecks++

    $got = (Get-Service dmwappushservice -ErrorAction SilentlyContinue).StartType
    if (Test-Setting "dmwappushservice Disabled" $got 'Disabled') { $passedChecks++ }; $totalChecks++

    $got = (Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection' AllowTelemetry -ErrorAction SilentlyContinue).AllowTelemetry
    if (Test-Setting "AllowTelemetry = 0 (GPO)" $got 0) { $passedChecks++ }; $totalChecks++

    $got = (Get-ItemProperty 'HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot' TurnOffWindowsCopilot -ErrorAction SilentlyContinue).TurnOffWindowsCopilot
    if (Test-Setting "TurnOffWindowsCopilot = 1" $got 1) { $passedChecks++ }; $totalChecks++

    $got = Test-Path 'HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32'
    if (Test-Setting "Classic Win10 context menu applied" $got $true) { $passedChecks++ }; $totalChecks++

    $got = (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' HideFileExt -ErrorAction SilentlyContinue).HideFileExt
    if (Test-Setting "HideFileExt = 0 (extensions visible)" $got 0) { $passedChecks++ }; $totalChecks++

    $got = (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy' '01' -ErrorAction SilentlyContinue).'01'
    if (Test-Setting "Storage Sense active" $got 1) { $passedChecks++ }; $totalChecks++

    $got = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\webcam' Value -ErrorAction SilentlyContinue).Value
    if (Test-Setting "Camera Allow (preserved)" $got 'Allow') { $passedChecks++ }; $totalChecks++

    $got = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\microphone' Value -ErrorAction SilentlyContinue).Value
    if (Test-Setting "Microphone Allow (preserved)" $got 'Allow') { $passedChecks++ }; $totalChecks++

    $got = (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo' Enabled -ErrorAction SilentlyContinue).Enabled
    if (Test-Setting "Advertising ID = 0" $got 0) { $passedChecks++ }; $totalChecks++

    $got = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock' AllowDevelopmentWithoutDevLicense -ErrorAction SilentlyContinue).AllowDevelopmentWithoutDevLicense
    if (Test-Setting "Developer Mode = 1" $got 1) { $passedChecks++ }; $totalChecks++

    $got = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem' LongPathsEnabled -ErrorAction SilentlyContinue).LongPathsEnabled
    if (Test-Setting "LongPathsEnabled = 1" $got 1) { $passedChecks++ }; $totalChecks++

    $got = (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings' TaskbarEndTask -ErrorAction SilentlyContinue).TaskbarEndTask
    if (Test-Setting "TaskbarEndTask = 1 (right-click End task)" $got 1) { $passedChecks++ }; $totalChecks++

    $got = (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' ShowSecondsInSystemClock -ErrorAction SilentlyContinue).ShowSecondsInSystemClock
    if (Test-Setting "ShowSecondsInSystemClock = 1" $got 1) { $passedChecks++ }; $totalChecks++

    $got = (Get-ItemProperty 'HKCU:\Control Panel\Accessibility\StickyKeys' Flags -ErrorAction SilentlyContinue).Flags
    if (Test-Setting "StickyKeys Flags = 0 (5x Shift shortcut off)" $got '0') { $passedChecks++ }; $totalChecks++

    try {
        $deviceGuard = Get-CimInstance -ClassName Win32_DeviceGuard -Namespace root\Microsoft\Windows\DeviceGuard -ErrorAction Stop
        $vbsStatus = $deviceGuard.VirtualizationBasedSecurityStatus
        if ($vbsStatus -eq 0) {
            Write-Host "  [OK]   VBS/HVCI off (expected on this no-Valorant profile)" -ForegroundColor Green; $passedChecks++
        } else {
            Write-Host "  [PENDING] VBS still active (status=$vbsStatus) - reboot to turn HVCI off" -ForegroundColor Yellow
        }
        $totalChecks++
    } catch {
        Write-Host "  [SKIP] VBS check (Win32_DeviceGuard not available)" -ForegroundColor DarkGray
    }

    Write-Host ""
    $resultColor = if ($passedChecks -eq $totalChecks) { 'Green' } elseif ($passedChecks -ge $totalChecks * 0.8) { 'Yellow' } else { 'Red' }
    Write-Host ("Result: $passedChecks/$totalChecks checks OK") -ForegroundColor $resultColor
}

Write-Banner "Summary"
if ($DryRun) {
    Write-Host "DRY RUN complete - nothing was changed." -ForegroundColor Yellow
} else {
    Write-Host "Active power profile:"
    powercfg /getactivescheme
    Write-Host ""
    Write-Host "Log:    $logPath"
    Write-Host "Backup: $backupDir"
}
Write-Host ""

if ($DryRun) {
    if (-not $Unattended) {
        Write-Host "Press Enter to close..."
        Read-Host | Out-Null
    }
    exit 0
}

if ($Unattended) {
    if ($RebootWhenDone) {
        Write-Host "Rebooting in 5s... (Ctrl+C to cancel)" -ForegroundColor Yellow
        Stop-Transcript | Out-Null
        Start-Sleep -Seconds 5
        Restart-Computer -Force
    } else {
        Write-Host "[unattended] Reboot pending: restart to activate GPU Scheduling and turn off HVCI." -ForegroundColor Yellow
        Stop-Transcript | Out-Null
    }
} else {
    $reboot = Read-Host "Reboot now? (HVCI off and GPU Scheduling both need a reboot) [Y/n]"
    if ([string]::IsNullOrWhiteSpace($reboot) -or $reboot -match '^[yY]') {
        Write-Host "Rebooting in 5s... (Ctrl+C to cancel)" -ForegroundColor Yellow
        Stop-Transcript | Out-Null
        Start-Sleep -Seconds 5
        Restart-Computer -Force
    } else {
        Write-Host "Remember to reboot to activate GPU Scheduling and turn off HVCI." -ForegroundColor Yellow
        Stop-Transcript | Out-Null
        Write-Host ""
        Write-Host "Press Enter to close..."
        Read-Host | Out-Null
    }
}
