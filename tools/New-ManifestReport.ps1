#Requires -Version 7.0
<#
.SYNOPSIS
    Renders docs/programs.md, docs/drivers.md and docs/store-apps.md from the
    JSON manifests, so the docs can never drift from the data.
.DESCRIPTION
    Every table is generated straight from manifests/*.json. Two of the three
    docs also carry a short hand-written appendix (discarded drivers /
    non-Dell pendencies for the driver docs; OEM-specific and inbox packages
    for the Store-app doc) pulled verbatim from manifests/appendix/*.md,
    because that content does not fit the structured manifest schema.
.PARAMETER Check
    Render into memory and diff against the files already on disk instead of
    writing them. Exits 1 if anything would change, so CI can catch docs that
    were hand-edited out of sync with the manifests.
.EXAMPLE
    pwsh -NoProfile -File tools/New-ManifestReport.ps1
.EXAMPLE
    pwsh -NoProfile -File tools/New-ManifestReport.ps1 -Check
#>

[CmdletBinding()]
param(
    [switch]$Check
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$manifestsDir = Join-Path $root 'manifests'
$appendixDir = Join-Path $manifestsDir 'appendix'
$docsDir = Join-Path $root 'docs'

function Get-Manifest {
    param([Parameter(Mandatory)][string]$FileName)
    Get-Content -LiteralPath (Join-Path $manifestsDir $FileName) -Raw | ConvertFrom-Json -Depth 10
}

function Format-ShortHash {
    param([AllowNull()][string]$Sha256)
    if ([string]::IsNullOrEmpty($Sha256)) { return '-' }
    return $Sha256.Substring(0, 12) + '...'
}

function New-ProgramsTable {
    param([Parameter(Mandatory)][array]$Entries)
    $lines = [System.Collections.Generic.List[string]]::new()
    $lines.Add('| Name | Version | urlKind | URL | SHA-256 | Notes |')
    $lines.Add('|---|---|---|---|---|---|')
    foreach ($e in $Entries) {
        $notes = if ($e.notes) { $e.notes -replace '\|', '\|' } else { '' }
        $lines.Add("| $($e.name) | $($e.version) | $($e.urlKind) | $($e.url) | $(Format-ShortHash $e.sha256) | $notes |")
    }
    return $lines
}

function New-DriverTable {
    param([Parameter(Mandatory)][array]$Entries)
    $lines = [System.Collections.Generic.List[string]]::new()
    $lines.Add('| Component | Version | driverId | URL | Notes |')
    $lines.Add('|---|---|---|---|---|')
    foreach ($e in $Entries) {
        $notes = if ($e.notes) { $e.notes -replace '\|', '\|' } else { '' }
        $driverId = if ($e.PSObject.Properties.Name -contains 'driverId') { $e.driverId } else { '-' }
        $lines.Add("| $($e.name) | $($e.version) | $driverId | $($e.url) | $notes |")
    }
    return $lines
}

function New-StoreAppsTable {
    param([Parameter(Mandatory)][array]$Entries)
    $lines = [System.Collections.Generic.List[string]]::new()
    $lines.Add('| Name | Store ID | URL | Notes |')
    $lines.Add('|---|---|---|---|')
    foreach ($e in $Entries) {
        $notes = if ($e.notes) { $e.notes -replace '\|', '\|' } else { '' }
        $lines.Add("| $($e.name) | ``$($e.storeId)`` | $($e.url) | $notes |")
    }
    return $lines
}

$core = Get-Manifest 'programs.core.json'
$dev = Get-Manifest 'programs.dev.json'

$programsDoc = [System.Collections.Generic.List[string]]::new()
$programsDoc.Add('# Programs')
$programsDoc.Add('')
$programsDoc.Add('Generated from `manifests/programs.core.json` and `manifests/programs.dev.json` by `tools/New-ManifestReport.ps1`. Do not edit by hand — edit the JSON and re-run the tool.')
$programsDoc.Add('')
$programsDoc.Add('No binaries are tracked in this repository. Download each program from the vendor URL below; `tools/Get-Programs.ps1` automates that and verifies the checksum where one is recorded.')
$programsDoc.Add('')
$programsDoc.Add('A recorded SHA-256 attests to the exact file the author downloaded on `sha256CapturedOn`, not to a hash published by the vendor — vendors rarely publish one. Treat it as "this is the bit-for-bit file this manifest was built against," not as an independently verified signature.')
$programsDoc.Add('')
$programsDoc.Add('`urlKind` meaning: `pinned` = a versioned URL plus a captured SHA-256; `evergreen` = a stable URL that always serves the vendor''s current build, so no hash is recorded (it would go stale and lie); `manual` = no direct download exists (login wall, JavaScript-generated mirror, etc.) — see the notes column.')
$programsDoc.Add('')
$programsDoc.Add('## Core')
$programsDoc.Add('')
$programsDoc.AddRange([string[]](New-ProgramsTable -Entries $core))
$programsDoc.Add('')
$programsDoc.Add('## Dev')
$programsDoc.Add('')
$programsDoc.AddRange([string[]](New-ProgramsTable -Entries $dev))
$programsDoc.Add('')

$g5525 = Get-Manifest 'drivers.dell-g15-5525.json'
$g5530 = Get-Manifest 'drivers.dell-g15-5530.json'
$am4 = Get-Manifest 'drivers.desktop-am4.json'

$driversDoc = [System.Collections.Generic.List[string]]::new()
$driversDoc.Add('# Drivers')
$driversDoc.Add('')
$driversDoc.Add('Generated from `manifests/drivers.*.json` by `tools/New-ManifestReport.ps1`. Do not edit by hand — edit the JSON (and the matching file under `manifests/appendix/`) and re-run the tool.')
$driversDoc.Add('')
$driversDoc.Add('Every entry links to the vendor''s own driver page rather than a direct binary URL, because direct driver download links rotate on every release. Open the link, compare the version shown there against the `Version` column, and download if newer.')
$driversDoc.Add('')
$driversDoc.Add('## Dell G15 5525')
$driversDoc.Add('')
$driversDoc.Add('AMD Ryzen 6000 (Rembrandt) + AMD Radeon iGPU + MediaTek MT7921/7922 Wi-Fi and Bluetooth.')
$driversDoc.Add('')
$driversDoc.AddRange([string[]](New-DriverTable -Entries $g5525))
$driversDoc.Add('')
$driversDoc.AddRange([string[]](Get-Content -LiteralPath (Join-Path $appendixDir 'drivers.dell-g15-5525.md')))
$driversDoc.Add('')
$driversDoc.Add('## Dell G15 5530')
$driversDoc.Add('')
$driversDoc.Add('Intel 13th gen (Raptor Lake-HX) + Intel Iris Xe iGPU + NVIDIA RTX 4060/4050/3050 + Intel AX211 Wi-Fi / Killer Bluetooth.')
$driversDoc.Add('')
$driversDoc.AddRange([string[]](New-DriverTable -Entries $g5530))
$driversDoc.Add('')
$driversDoc.AddRange([string[]](Get-Content -LiteralPath (Join-Path $appendixDir 'drivers.dell-g15-5530.md')))
$driversDoc.Add('')
$driversDoc.Add('## Desktop (AM4 platform)')
$driversDoc.Add('')
$driversDoc.Add('Not a Dell laptop — authored from a generic AM4 desktop build (AMD Ryzen CPU, ASUS motherboard, NVIDIA GPU, HWiNFO64 for monitoring, an LG monitor). Every entry is `evergreen`: these are vendor pages, not versioned asset URLs.')
$driversDoc.Add('')
$driversDoc.AddRange([string[]](New-DriverTable -Entries $am4))
$driversDoc.Add('')

$storeApps = Get-Manifest 'store-apps.json'

$storeDoc = [System.Collections.Generic.List[string]]::new()
$storeDoc.Add('# Microsoft Store apps')
$storeDoc.Add('')
$storeDoc.Add('Generated from `manifests/store-apps.json` (table) plus `manifests/appendix/store-apps.md` (the two reference-only lists) by `tools/New-ManifestReport.ps1`.')
$storeDoc.Add('')
$storeDoc.Add('## Install on any machine')
$storeDoc.Add('')
$storeDoc.Add('These have a stable Microsoft Store product ID and make sense on any Windows 11 install:')
$storeDoc.Add('')
$storeDoc.AddRange([string[]](New-StoreAppsTable -Entries $storeApps))
$storeDoc.Add('')
$storeDoc.AddRange([string[]](Get-Content -LiteralPath (Join-Path $appendixDir 'store-apps.md')))
$storeDoc.Add('')

$renders = [ordered]@{
    'programs.md' = $programsDoc
    'drivers.md' = $driversDoc
    'store-apps.md' = $storeDoc
}

if ($Check) {
    $drift = $false
    foreach ($name in $renders.Keys) {
        $path = Join-Path $docsDir $name
        $expected = ($renders[$name] -join "`r`n") + "`r`n"
        if (-not (Test-Path -LiteralPath $path)) {
            Write-Host "[DRIFT] $name does not exist on disk" -ForegroundColor Red
            $drift = $true
            continue
        }
        $actual = Get-Content -LiteralPath $path -Raw
        if ($actual -ne $expected) {
            Write-Host "[DRIFT] $name is out of date; run tools/New-ManifestReport.ps1 to regenerate it" -ForegroundColor Red
            $drift = $true
        } else {
            Write-Host "[OK]    $name matches the manifests" -ForegroundColor Green
        }
    }
    if ($drift) { exit 1 }
    Write-Host 'All docs match the manifests.' -ForegroundColor Green
    exit 0
}

New-Item -ItemType Directory -Force -Path $docsDir | Out-Null
foreach ($name in $renders.Keys) {
    $path = Join-Path $docsDir $name
    $content = ($renders[$name] -join "`r`n") + "`r`n"
    [System.IO.File]::WriteAllText($path, $content, [System.Text.UTF8Encoding]::new($false))
    Write-Host "[OK]    wrote $name" -ForegroundColor Green
}
exit 0
