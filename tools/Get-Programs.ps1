#Requires -Version 7.0
<#
.SYNOPSIS
    Downloads (or just lists) every manifest entry, verifying SHA-256 where
    the manifest records one. This is the feature that replaces the ~22 GB of
    installers/drivers this repo intentionally does not track.
.DESCRIPTION
    With no -Manifest, walks every manifests/*.json file (all program, driver
    and Store-app manifests) so the total line count under -ListOnly matches
    the total entry count tools/Test-Manifest.ps1 reports.
.PARAMETER Manifest
    Path to a single manifest JSON file. Defaults to every manifest.
.PARAMETER OutDir
    Where downloaded files are saved. Defaults to ./downloads (gitignored).
.PARAMETER ListOnly
    Print the plan and exit without downloading or verifying anything.
.PARAMETER Category
    Restrict to 'core' or 'dev' — only meaningful for the program manifests
    (programs.core.json / programs.dev.json); ignored for driver and
    Store-app manifests.
.EXAMPLE
    pwsh -NoProfile -File tools/Get-Programs.ps1 -ListOnly
.EXAMPLE
    pwsh -NoProfile -File tools/Get-Programs.ps1 -Category core -OutDir D:\downloads
#>

[CmdletBinding()]
param(
    [string]$Manifest,
    [string]$OutDir = './downloads',
    [switch]$ListOnly,
    [ValidateSet('core', 'dev')][string]$Category
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$manifestsDir = Join-Path $root 'manifests'

function Get-ManifestFile {
    param(
        [string]$ManifestPath,
        [string]$CategoryFilter
    )
    if ($ManifestPath) { return @((Resolve-Path -LiteralPath $ManifestPath).Path) }
    $all = Get-ChildItem -LiteralPath $manifestsDir -Filter '*.json' -File |
        Where-Object { $_.DirectoryName -eq $manifestsDir }
    if ($CategoryFilter) {
        $all = $all | Where-Object { $_.Name -eq "programs.$CategoryFilter.json" }
    }
    return $all.FullName
}

function Get-EntryLabel {
    param([Parameter(Mandatory)]$Entry)
    if ($Entry.PSObject.Properties.Name -contains 'storeId') { return "$($Entry.name) ($($Entry.storeId))" }
    return "$($Entry.name) $($Entry.version)"
}

function Get-EntryUrl {
    param([Parameter(Mandatory)]$Entry)
    return $Entry.url
}

$manifestFiles = Get-ManifestFile -ManifestPath $Manifest -CategoryFilter $Category
if ($manifestFiles.Count -eq 0) {
    Write-Host 'No manifest matched.' -ForegroundColor Yellow
    exit 0
}

$allEntries = [System.Collections.Generic.List[object]]::new()
foreach ($file in $manifestFiles) {
    $entries = Get-Content -LiteralPath $file -Raw | ConvertFrom-Json -Depth 10
    foreach ($entry in $entries) {
        $allEntries.Add([pscustomobject]@{
            SourceFile = Split-Path -Leaf $file
            Entry = $entry
        })
    }
}

[Console]::Error.WriteLine("Plan: $($allEntries.Count) entries across $($manifestFiles.Count) manifest file(s).")
foreach ($row in $allEntries) {
    Write-Host ("{0,-28} {1}" -f $row.SourceFile, (Get-EntryLabel -Entry $row.Entry))
}

if ($ListOnly) { exit 0 }
[Console]::Error.WriteLine('')

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$results = [System.Collections.Generic.List[pscustomobject]]::new()

foreach ($row in $allEntries) {
    $entry = $row.Entry
    $label = Get-EntryLabel -Entry $entry
    $urlKind = if ($entry.PSObject.Properties.Name -contains 'urlKind') { $entry.urlKind } else { 'evergreen' }

    if ($urlKind -eq 'manual') {
        $results.Add([pscustomobject]@{ Name = $label; Status = 'SKIPPED(manual)' })
        continue
    }
    if ($entry.PSObject.Properties.Name -contains 'storeId') {
        $results.Add([pscustomobject]@{ Name = $label; Status = 'SKIPPED(manual)' })
        continue
    }

    $url = Get-EntryUrl -Entry $entry
    $fileName = if ($entry.id) { $entry.id } else { $entry.storeId }
    $destination = Join-Path $OutDir $fileName

    try {
        Invoke-WebRequest -Uri $url -OutFile $destination -MaximumRedirection 5 -ErrorAction Stop | Out-Null
    } catch {
        $results.Add([pscustomobject]@{ Name = $label; Status = "FAIL(download: $($_.Exception.Message))" })
        continue
    }

    if ($urlKind -eq 'pinned' -and $entry.sha256) {
        $actualHash = (Get-FileHash -LiteralPath $destination -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($actualHash -ne $entry.sha256.ToLowerInvariant()) {
            $results.Add([pscustomobject]@{ Name = $label; Status = 'FAIL(sha256 mismatch)' })
            continue
        }
    }

    $results.Add([pscustomobject]@{ Name = $label; Status = 'PASS' })
}

Write-Host ''
$results | Format-Table -AutoSize | Out-Host

$failures = $results | Where-Object { $_.Status -like 'FAIL*' }
if ($failures.Count -gt 0) {
    Write-Host "$($failures.Count) verification failure(s)." -ForegroundColor Red
    exit 1
}
exit 0
