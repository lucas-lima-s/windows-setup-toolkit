#Requires -Version 5.1
<#
.SYNOPSIS
    Bulk-creates PuTTY saved sessions from a CSV file.
.DESCRIPTION
    Reads hosts.csv (gitignored - see hosts.example.csv for the expected columns:
    SessionName, HostName, Port, Username) and writes one PuTTY session per row under
    HKCU\Software\SimonTatham\PuTTY\Sessions\<name>. Existing sessions with the same name are
    left untouched unless -Force is passed.
.PARAMETER CsvPath
    Path to the CSV file. Defaults to hosts.csv next to this script.
.PARAMETER Force
    Overwrite a session if one with the same name already exists.
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\New-PuttySessions.ps1
#>

param(
    [string]$CsvPath = (Join-Path $PSScriptRoot 'hosts.csv'),
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $CsvPath)) {
    Write-Host "[ERROR] $CsvPath not found." -ForegroundColor Red
    Write-Host "Copy hosts.example.csv to hosts.csv next to this script and fill in your own hosts (hosts.csv is gitignored)." -ForegroundColor Yellow
    exit 1
}

$rows = Import-Csv -LiteralPath $CsvPath
$created = 0
$skipped = 0

foreach ($row in $rows) {
    $sessionKey = "HKCU:\Software\SimonTatham\PuTTY\Sessions\$($row.SessionName)"
    if ((Test-Path $sessionKey) -and -not $Force) {
        Write-Host "  [SKIP] $($row.SessionName) already exists (use -Force to overwrite)" -ForegroundColor DarkGray
        $skipped++
        continue
    }

    New-Item -Path $sessionKey -Force | Out-Null
    New-ItemProperty -Path $sessionKey -Name 'HostName' -Value $row.HostName -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $sessionKey -Name 'PortNumber' -Value ([int]$row.Port) -PropertyType DWord -Force | Out-Null
    New-ItemProperty -Path $sessionKey -Name 'UserName' -Value $row.Username -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $sessionKey -Name 'Protocol' -Value 'ssh' -PropertyType String -Force | Out-Null

    Write-Host "  [OK]   $($row.SessionName) -> $($row.Username)@$($row.HostName):$($row.Port)" -ForegroundColor Green
    $created++
}

Write-Host ""
Write-Host "Created: $created, skipped: $skipped"
