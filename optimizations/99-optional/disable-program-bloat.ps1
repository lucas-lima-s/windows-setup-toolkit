#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Disables services, scheduled tasks, and startup entries for programs installed by this
    toolkit that are notorious for bloat. Idempotent: safe to run multiple times.
.DESCRIPTION
    Usage: pwsh.exe -ExecutionPolicy Bypass -File .\disable-program-bloat.ps1
    Requires admin.
    To SKIP a section, comment out its function call at the bottom of the script (look for
    "=== EXECUTION ===").
#>

$ErrorActionPreference = 'Continue'
$script:countOk = 0
$script:countSkip = 0
$script:countFail = 0

function Write-Step { param([string]$Message) Write-Host "`n>>> $Message" -ForegroundColor Cyan }
function Write-Ok { param([string]$Message) Write-Host "    OK  $Message" -ForegroundColor Green; $script:countOk++ }
function Write-Skip { param([string]$Message) Write-Host "    --  $Message" -ForegroundColor DarkGray; $script:countSkip++ }
function Write-Fail { param([string]$Message) Write-Host "    !!  $Message" -ForegroundColor Yellow; $script:countFail++ }

function Disable-BloatService {
    Write-Step "Section 1/3 - Services"
    $targets = @(
        @{ Name = 'AdobeARMservice'; Mode = 'Disabled'; Reason = 'Adobe Reader update agent' }
        @{ Name = 'AGSService'; Mode = 'Disabled'; Reason = 'Adobe Genuine Software Integrity' }
        @{ Name = 'AGMService'; Mode = 'Disabled'; Reason = 'Adobe Genuine Monitor' }
        @{ Name = 'NvTelemetryContainer'; Mode = 'Disabled'; Reason = 'NVIDIA telemetry' }
        @{ Name = 'ClickToRunSvc'; Mode = 'Manual'; Reason = 'Office Click-to-Run (Manual - starts on demand; do not Disable, it breaks Office)' }
        @{ Name = 'TeamViewer'; Mode = 'Manual'; Reason = 'TeamViewer (Manual - only starts when you open the app)' }
        @{ Name = 'com.docker.service'; Mode = 'Manual'; Reason = 'Docker Desktop service (Manual - only starts when you open Docker Desktop)' }
    )
    foreach ($target in $targets) {
        $service = Get-Service -Name $target.Name -ErrorAction SilentlyContinue
        if ($null -eq $service) {
            Write-Skip "$($target.Name) - service not installed on this PC ($($target.Reason))"
            continue
        }
        if ($service.StartType -eq $target.Mode) {
            Write-Skip "$($target.Name) - already $($target.Mode) ($($target.Reason))"
            continue
        }
        try {
            Set-Service -Name $target.Name -StartupType $target.Mode -ErrorAction Stop
            if ($target.Mode -eq 'Disabled' -and $service.Status -eq 'Running') {
                Stop-Service -Name $target.Name -Force -ErrorAction SilentlyContinue
            }
            Write-Ok "$($target.Name) -> $($target.Mode) ($($target.Reason))"
        } catch {
            Write-Fail "$($target.Name) - $($_.Exception.Message)"
        }
    }
}

function Disable-BloatTask {
    Write-Step "Section 2/3 - Scheduled Tasks"
    $fixedTasks = @(
        '\Adobe Acrobat Update Task',
        '\CCleaner Update',
        '\Microsoft\Office\OfficeBackgroundTaskHandlerRegistration',
        '\Microsoft\Office\OfficeBackgroundTaskHandlerLogon',
        '\Microsoft\Office\OfficeTelemetryAgentLogOn2016',
        '\Microsoft\Office\OfficeTelemetryAgentFallBack2016',
        '\Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser',
        '\Microsoft\Windows\Application Experience\ProgramDataUpdater',
        '\Microsoft\Windows\Customer Experience Improvement Program\Consolidator',
        '\Microsoft\Windows\Customer Experience Improvement Program\UsbCeip'
    )
    foreach ($taskPath in $fixedTasks) {
        $task = Get-ScheduledTask -TaskPath ($taskPath -replace '\\[^\\]+$', '\') -TaskName ([System.IO.Path]::GetFileName($taskPath)) -ErrorAction SilentlyContinue
        if ($null -eq $task) {
            Write-Skip "$taskPath - task does not exist"
            continue
        }
        if ($task.State -eq 'Disabled') {
            Write-Skip "$taskPath - already disabled"
            continue
        }
        try {
            Disable-ScheduledTask -TaskPath $task.TaskPath -TaskName $task.TaskName -ErrorAction Stop | Out-Null
            Write-Ok "$taskPath"
        } catch {
            Write-Fail "$taskPath - $($_.Exception.Message)"
        }
    }

    $wildcardTasks = @(
        @{ Pattern = '*Brave*Update*'; Reason = 'Brave updater' }
        @{ Pattern = '*NvDriverUpdate*'; Reason = 'NVIDIA driver update check' }
        @{ Pattern = '*NvProfileUpdater*'; Reason = 'NVIDIA profile updater' }
        @{ Pattern = '*GoogleUpdate*'; Reason = 'Google Update (Chrome, if installed later)' }
        @{ Pattern = '*EdgeUpdate*'; Reason = 'Microsoft Edge update' }
    )
    foreach ($wildcard in $wildcardTasks) {
        $found = Get-ScheduledTask -ErrorAction SilentlyContinue | Where-Object { $_.TaskName -like $wildcard.Pattern -or $_.TaskPath -like "*$($wildcard.Pattern -replace '\*', '')*" }
        if ($null -eq $found -or $found.Count -eq 0) {
            Write-Skip "Pattern $($wildcard.Pattern) - no matching task found ($($wildcard.Reason))"
            continue
        }
        foreach ($task in $found) {
            if ($task.State -eq 'Disabled') {
                Write-Skip "$($task.TaskPath)$($task.TaskName) - already disabled"
                continue
            }
            try {
                Disable-ScheduledTask -TaskPath $task.TaskPath -TaskName $task.TaskName -ErrorAction Stop | Out-Null
                Write-Ok "$($task.TaskPath)$($task.TaskName)"
            } catch {
                Write-Fail "$($task.TaskPath)$($task.TaskName) - $($_.Exception.Message)"
            }
        }
    }
}

function Disable-BloatStartup {
    Write-Step "Section 3/3 - Startup entries (HKCU + HKLM Run keys)"
    $entryNames = @(
        'Spotify', 'SpotifyWebHelper',
        'Discord',
        'Steam',
        'Battle.net-Helper',
        'com.squirrel.slack.slack', 'Slack',
        'Postman',
        'GitHubDesktop',
        'BraveUpdate',
        'Adobe ARM', 'AdobeAAMUpdater', 'AdobeGCInvoker-1.0',
        'Razer Cortex', 'RzCortexLauncher',
        'OneDrive',
        'MicrosoftEdgeAutoLaunch_*'
    )
    $runKeyHives = @(
        'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run',
        'HKLM:\Software\Microsoft\Windows\CurrentVersion\Run',
        'HKCU:\Software\Microsoft\Windows\CurrentVersion\RunOnce',
        'HKLM:\Software\Microsoft\Windows\CurrentVersion\RunOnce',
        'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Run'
    )
    foreach ($hive in $runKeyHives) {
        if (-not (Test-Path $hive)) { continue }
        $properties = (Get-Item $hive).Property
        foreach ($entryName in $entryNames) {
            $matchedNames = $properties | Where-Object { $_ -like $entryName -or $_ -ieq $entryName }
            foreach ($match in $matchedNames) {
                try {
                    Remove-ItemProperty -Path $hive -Name $match -ErrorAction Stop
                    Write-Ok "$hive`:$match"
                } catch {
                    Write-Fail "$hive`:$match - $($_.Exception.Message)"
                }
            }
        }
    }

    Write-Host "    info: other startup items managed by Task Manager's Startup Apps tab are listed under StartupApproved\Run." -ForegroundColor DarkGray
}

# === EXECUTION ===
Disable-BloatService
Disable-BloatTask
Disable-BloatStartup

Write-Host "`n============================================================" -ForegroundColor White
Write-Host "Summary: $($script:countOk) applied, $($script:countSkip) skipped, $($script:countFail) failed" -ForegroundColor White
Write-Host "============================================================" -ForegroundColor White
Write-Host @"

INDIVIDUAL REVERSAL:
- Service: Set-Service <ServiceName> -StartupType Automatic; Start-Service <Name>
- Scheduled task: Enable-ScheduledTask -TaskPath '\path\' -TaskName 'Name'
- Startup entry: New-ItemProperty -Path 'HKCU:\...\Run' -Name 'X' -Value 'path\to.exe' -PropertyType String

LISTING WHAT WAS CHANGED:
- Get-Service | Where-Object StartType -in 'Disabled', 'Manual' | Sort-Object Name | Format-Table Name, StartType, Status
- Get-ScheduledTask | Where-Object State -eq 'Disabled' | Format-Table TaskPath, TaskName
- Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
- Get-ItemProperty 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Run'
"@ -ForegroundColor DarkGray
