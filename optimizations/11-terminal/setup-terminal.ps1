#Requires -Version 5.1
<#
.SYNOPSIS
    Replicates the terminal setup (Windows Terminal + PowerShell profile + Oh My Posh + font +
    modules + Linux/modern tools) and applies the VSCode keybindings.
.DESCRIPTION
    Flow: elevate -> backup -> ExecutionPolicy -> winget (Oh My Posh/Git + modern tools) -> font
    -> PowerShell modules -> copy settings/profile -> VSCode -> validate.
.PARAMETER SkipModernTools
    Do not install eza/bat/ripgrep/fd/fzf/zoxide.
.PARAMETER SkipVSCode
    Do not touch VSCode's keybindings.json.
.PARAMETER Aggressive
    Restore the author's original, less restrictive defaults: every Windows Terminal profile
    opens elevated (`elevate: true`), and PowerShell's ExecutionPolicy is set to Bypass instead
    of RemoteSigned. Both are real trade-offs for a shared/public package — see the README's
    security note before using this on a machine other than your own.
.EXAMPLE
    powershell.exe -ExecutionPolicy Bypass -File .\setup-terminal.ps1
#>

param(
    [switch]$Unattended,
    [switch]$SkipModernTools,
    [switch]$SkipVSCode,
    [switch]$Aggressive
)

if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]'Administrator')) {
    Write-Host "Elevating to administrator..." -ForegroundColor Yellow
    $argList = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ('"{0}"' -f $PSCommandPath))
    if ($Unattended) { $argList += '-Unattended' }
    if ($SkipModernTools) { $argList += '-SkipModernTools' }
    if ($SkipVSCode) { $argList += '-SkipVSCode' }
    if ($Aggressive) { $argList += '-Aggressive' }
    Start-Process powershell.exe -ArgumentList $argList -Verb RunAs
    exit
}

$ErrorActionPreference = 'Continue'
$root = $PSScriptRoot
$configDir = Join-Path $root 'config'
$backupDir = Join-Path $root '_backup'
$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
New-Item -ItemType Directory -Force -Path $backupDir | Out-Null

$wtSettingsPath = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json'
$profilePath = $PROFILE.CurrentUserCurrentHost
$vscodeKeybindingsPath = Join-Path $env:APPDATA 'Code\User\keybindings.json'

function Write-Banner {
    param([string]$Text)
    Write-Host ""
    Write-Host ("=" * 70) -ForegroundColor Cyan
    Write-Host $Text -ForegroundColor Cyan
    Write-Host ("=" * 70) -ForegroundColor Cyan
}

function Install-WinGetPackage {
    param([string]$Id)
    $installed = (& winget list --id $Id -e 2>$null | Select-String -SimpleMatch $Id)
    if ($installed) {
        & winget upgrade --id $Id -e --accept-package-agreements --accept-source-agreements 2>&1 | Out-Null
        Write-Host "  [OK]   $Id (upgraded/current)" -ForegroundColor Green
    } else {
        & winget install --id $Id -e --silent --accept-package-agreements --accept-source-agreements 2>&1 | Out-Null
        if ($LASTEXITCODE -eq 0) { Write-Host "  [OK]   $Id installed" -ForegroundColor Green }
        else { Write-Host "  [ERROR] $Id (exit=$LASTEXITCODE)" -ForegroundColor Red }
    }
}

function Install-PSModuleIfMissing {
    param([string]$Name)
    if (Get-Module -ListAvailable -Name $Name) {
        Write-Host "  [OK]   $Name (already installed)" -ForegroundColor Green
        return
    }
    try {
        Install-Module -Name $Name -Scope CurrentUser -Force -AllowClobber -ErrorAction Stop
        Write-Host "  [OK]   $Name installed" -ForegroundColor Green
    } catch {
        Write-Host "  [ERROR] $Name ($_)" -ForegroundColor Red
    }
}

function Backup-File {
    param([string]$Path, [string]$Label)
    if (Test-Path $Path) {
        $dest = Join-Path $backupDir ("$Label-$timestamp" + [IO.Path]::GetExtension($Path))
        Copy-Item $Path $dest -Force
        Write-Host "  [OK]   backed up $Label -> $(Split-Path $dest -Leaf)" -ForegroundColor Green
    } else {
        Write-Host "  [SKIP] $Label does not exist yet" -ForegroundColor DarkGray
    }
}

function Set-VSCodeKeybinding {
    param([string]$Path)
    if (-not (Test-Path $Path)) { Write-Host "  [SKIP] keybindings.json not found" -ForegroundColor Yellow; return }
    $raw = Get-Content $Path -Raw
    try { $entries = @($raw | ConvertFrom-Json -ErrorAction Stop) } catch { Write-Host "  [SKIP] keybindings.json is not plain JSON (JSONC?) - apply manually" -ForegroundColor Yellow; return }
    if ($entries | Where-Object { $_.key -eq 'ctrl+1' -and $_.command -eq 'workbench.action.openEditorAtIndex1' }) {
        Write-Host "  [OK]   VSCode keybindings already applied" -ForegroundColor Green
        return
    }
    $list = [System.Collections.Generic.List[object]]::new()
    foreach ($entry in $entries) {
        if ($entry.key -eq 'ctrl+n' -and ($entry.command -eq 'workbench.action.showAllSymbols' -or $entry.command -eq '-workbench.action.files.newUntitledFile')) { continue }
        $list.Add($entry)
    }
    $list.Add([pscustomobject]@{ command = 'workbench.action.files.newUntitledFile'; key = 'ctrl+n' })
    $list.Add([pscustomobject]@{ command = 'workbench.action.showAllSymbols'; key = 'ctrl+alt+o' })
    for ($i = 1; $i -le 8; $i++) {
        $list.Add([pscustomobject]@{ command = "workbench.action.openEditorAtIndex$i"; key = "ctrl+$i" })
    }
    $list.Add([pscustomobject]@{ command = 'workbench.action.lastEditorInGroup'; key = 'ctrl+9' })
    ($list | ConvertTo-Json -Depth 10) | Set-Content $Path -Encoding UTF8
    Write-Host "  [OK]   VSCode keybindings applied ($($list.Count) entries)" -ForegroundColor Green
}

Write-Banner "Terminal setup - 11-terminal"
Write-Host "Config:  $configDir"
Write-Host "Profile: $profilePath"
Write-Host "WT:      $wtSettingsPath"
if ($Aggressive) {
    Write-Host "Mode:    Aggressive (elevate:true + ExecutionPolicy Bypass)" -ForegroundColor Yellow
}
if (-not $Unattended) {
    $response = Read-Host "Continue? [Y/n]"
    if ($response -match '^[nN]') { Write-Host "Cancelled." -ForegroundColor Yellow; exit }
}

Write-Banner "Backup"
Backup-File $wtSettingsPath 'windows-terminal-settings'
Backup-File $profilePath 'powershell-profile'
Backup-File $vscodeKeybindingsPath 'vscode-keybindings'

Write-Banner "ExecutionPolicy"
if ($Aggressive) {
    Write-Host "  Setting ExecutionPolicy = Bypass (LocalMachine + CurrentUser)..." -ForegroundColor Yellow
    Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope LocalMachine -Force
    Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope CurrentUser -Force
} else {
    & cmd.exe /c "`"$(Join-Path $root 'powershell-executionpolicy.bat')`"" 2>&1 | Out-Host
}

Write-Banner "winget - Oh My Posh + Git"
Install-WinGetPackage 'JanDeDobbeleer.OhMyPosh'
Install-WinGetPackage 'Git.Git'

if (-not $SkipModernTools) {
    Write-Banner "winget - modern tools"
    foreach ($id in 'eza-community.eza', 'sharkdp.bat', 'BurntSushi.ripgrep.MSVC', 'sharkdp.fd', 'junegunn.fzf', 'ajeetdsouza.zoxide') {
        Install-WinGetPackage $id
    }
}

Write-Banner "FiraCode Nerd Font"
$fontInstalled = [bool](Get-ChildItem "$env:WINDIR\Fonts", "$env:LOCALAPPDATA\Microsoft\Windows\Fonts" -ErrorAction SilentlyContinue | Where-Object Name -match 'FiraCodeNerdFont')
if ($fontInstalled) {
    Write-Host "  [OK]   FiraCode Nerd Font already installed" -ForegroundColor Green
} else {
    $ompCommand = Get-Command oh-my-posh -ErrorAction SilentlyContinue
    if (-not $ompCommand) { $ompCommand = Join-Path $env:LOCALAPPDATA 'Programs\oh-my-posh\bin\oh-my-posh.exe' }
    if (Test-Path $ompCommand) {
        & $ompCommand font install FiraCode 2>&1 | Out-Host
        Write-Host "  [OK]   FiraCode Nerd Font installed" -ForegroundColor Green
    } else {
        Write-Host "  [SKIP] oh-my-posh not found (reopen the shell after winget finishes and run this again)" -ForegroundColor Yellow
    }
}

Write-Banner "PowerShell modules"
try { Get-PackageProvider -Name NuGet -ErrorAction Stop | Out-Null } catch { Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force -Scope CurrentUser | Out-Null }
if ((Get-PSRepository PSGallery -ErrorAction SilentlyContinue).InstallationPolicy -ne 'Trusted') { Set-PSRepository -Name PSGallery -InstallationPolicy Trusted -ErrorAction SilentlyContinue }
Install-PSModuleIfMissing 'CompletionPredictor'
Install-PSModuleIfMissing 'Microsoft.WinGet.CommandNotFound'
Install-PSModuleIfMissing 'PSReadLine'
Install-PSModuleIfMissing 'PSFzf'

Write-Banner "Copy configs"
New-Item -ItemType Directory -Force -Path (Split-Path $wtSettingsPath) | Out-Null
if ($Aggressive) {
    $settings = Get-Content (Join-Path $configDir 'windows-terminal-settings.json') -Raw | ConvertFrom-Json -Depth 20
    $settings.profiles.defaults | Add-Member -NotePropertyName 'elevate' -NotePropertyValue $true -Force
    ($settings | ConvertTo-Json -Depth 20) | Set-Content $wtSettingsPath -Encoding UTF8
} else {
    Copy-Item (Join-Path $configDir 'windows-terminal-settings.json') $wtSettingsPath -Force
}
Write-Host "  [OK]   settings.json -> WT LocalState" -ForegroundColor Green
New-Item -ItemType Directory -Force -Path (Split-Path $profilePath) | Out-Null
Copy-Item (Join-Path $configDir 'Microsoft.PowerShell_profile.ps1') $profilePath -Force
Write-Host "  [OK]   profile -> $profilePath" -ForegroundColor Green

Write-Banner "term/terminal launchers (open WT in the current folder from Explorer)"
$binDir = Join-Path (Split-Path (Split-Path $root)) 'bin'
New-Item -ItemType Directory -Force -Path $binDir | Out-Null
$launcherContent = '@start "" wt -d "%cd%"'
foreach ($name in 'term.cmd', 'terminal.cmd') {
    $launcherPath = Join-Path $binDir $name
    if (-not (Test-Path $launcherPath)) { Set-Content -Path $launcherPath -Value $launcherContent -Encoding ascii }
}
Write-Host "  [OK]   term.cmd / terminal.cmd in $binDir" -ForegroundColor Green
$userPath = [Environment]::GetEnvironmentVariable('PATH', 'User')
if ($userPath -notlike "*$binDir*") {
    [Environment]::SetEnvironmentVariable('PATH', ($userPath.TrimEnd(';') + ';' + $binDir), 'User')
    Write-Host "  [OK]   $binDir added to the user PATH" -ForegroundColor Green
    Write-Host "  [INFO] Restart Explorer (or sign out/in) for the address bar to see it" -ForegroundColor DarkGray
} else {
    Write-Host "  [OK]   $binDir was already on PATH" -ForegroundColor Green
}

if (-not $SkipVSCode) {
    Write-Banner "VSCode keybindings"
    Set-VSCodeKeybinding $vscodeKeybindingsPath
}

Write-Banner "Validation"
$totalChecks = 0
$passedChecks = 0
function Test-Item {
    param($Name, $Condition)
    $script:totalChecks++
    if ($Condition) { Write-Host "  [OK]   $Name" -ForegroundColor Green; $script:passedChecks++ }
    else { Write-Host "  [FAIL] $Name" -ForegroundColor Red }
}

Test-Item "oh-my-posh present" ([bool](Get-Command oh-my-posh -ErrorAction SilentlyContinue))
Test-Item "settings.json in place" (Test-Path $wtSettingsPath)
Test-Item "profile in place" (Test-Path $profilePath)
Test-Item "term.cmd launcher" (Test-Path "$binDir\term.cmd")
Test-Item "bin on the user PATH" ([Environment]::GetEnvironmentVariable('PATH', 'User') -like "*$binDir*")
Test-Item "CompletionPredictor module" ([bool](Get-Module -ListAvailable CompletionPredictor))
if (-not $SkipModernTools) {
    foreach ($tool in 'eza', 'bat', 'rg', 'fd', 'fzf', 'zoxide') {
        Test-Item "tool $tool" ([bool](Get-Command $tool -ErrorAction SilentlyContinue))
    }
}

Write-Host ""
$resultColor = if ($passedChecks -eq $totalChecks) { 'Green' } elseif ($passedChecks -ge $totalChecks * 0.8) { 'Yellow' } else { 'Red' }
Write-Host "Result: $passedChecks/$totalChecks checks OK" -ForegroundColor $resultColor
Write-Host ""
Write-Host "Close every Windows Terminal window and reopen it to apply the changes." -ForegroundColor Yellow
if (-not $Unattended) { Write-Host "Press Enter to close..."; Read-Host | Out-Null }
