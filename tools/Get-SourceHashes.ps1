#Requires -Version 7.0
<#
.SYNOPSIS
    One-time, local-only tool: computes SHA-256 for pinned manifest entries
    against a private source folder and patches sha256/sha256CapturedOn.
.DESCRIPTION
    Walks manifests/programs.*.json and manifests/drivers.*.json, and for
    every entry with urlKind=pinned tries to resolve a matching file under
    -SourceRoot (by id prefix: an entry with id "06-7zip" matches a file
    named "06-7zip*.*" or "06-7zip-*.exe" etc.). Files over 1 GB are skipped
    (too slow to hash for a manifest refresh, and none of the pinned entries
    here are that large). -SourceRoot is never committed: it is a parameter,
    not a checked-in path, precisely so this script can run against the
    author's private folder without leaking its layout into the repo.
.PARAMETER SourceRoot
    Root of the private source folder (the layout this toolkit was built
    from: programs/core, programs/dev, drivers/G15 5525, etc.).
.PARAMETER WhatIf
    Preview matches and hashes without writing the manifests.
.EXAMPLE
    pwsh -NoProfile -File tools/Get-SourceHashes.ps1 -SourceRoot 'F:\path\to\private\source'
#>

[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$SourceRoot,
    [int64]$MaxFileSizeBytes = 1GB
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$manifestsDir = Join-Path $root 'manifests'

$searchRoots = @(
    (Join-Path $SourceRoot 'programs/core'),
    (Join-Path $SourceRoot 'programs/dev'),
    (Join-Path $SourceRoot 'drivers/G15 5525'),
    (Join-Path $SourceRoot 'drivers/G15 5530'),
    (Join-Path $SourceRoot 'drivers/DESKTOP')
) | Where-Object { Test-Path -LiteralPath $_ }

function Find-SourceFile {
    param([Parameter(Mandatory)][string]$Id)
    foreach ($dir in $searchRoots) {
        $match = Get-ChildItem -LiteralPath $dir -File -ErrorAction SilentlyContinue |
            Where-Object { $_.BaseName -like "$Id*" -or $_.Name -like "$Id*" } |
            Select-Object -First 1
        if ($match) { return $match }
    }
    return $null
}

$manifestFiles = Get-ChildItem -LiteralPath $manifestsDir -Filter 'programs.*.json' -File
$manifestFiles += Get-ChildItem -LiteralPath $manifestsDir -Filter 'drivers.*.json' -File

$today = Get-Date -Format 'yyyy-MM-dd'

foreach ($file in $manifestFiles) {
    $entries = Get-Content -LiteralPath $file.FullName -Raw | ConvertFrom-Json -Depth 10
    $changed = $false

    foreach ($entry in $entries) {
        if ($entry.urlKind -ne 'pinned') { continue }

        $match = Find-SourceFile -Id $entry.id
        if (-not $match) {
            Write-Host "[SKIP] $($file.Name): $($entry.id) — no matching file under -SourceRoot" -ForegroundColor DarkGray
            continue
        }
        if ($match.Length -gt $MaxFileSizeBytes) {
            Write-Host "[SKIP] $($file.Name): $($entry.id) — $($match.Name) exceeds the size limit" -ForegroundColor DarkGray
            continue
        }

        $hash = (Get-FileHash -LiteralPath $match.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($PSCmdlet.ShouldProcess("$($file.Name): $($entry.id)", "set sha256=$hash")) {
            $entry.sha256 = $hash
            $entry.sha256CapturedOn = $today
            $changed = $true
            Write-Host "[OK]   $($file.Name): $($entry.id) -> $hash ($today)" -ForegroundColor Green
        }
    }

    if ($changed -and $PSCmdlet.ShouldProcess($file.FullName, 'write updated manifest')) {
        ($entries | ConvertTo-Json -Depth 10) | Set-Content -LiteralPath $file.FullName -Encoding utf8
    }
}
