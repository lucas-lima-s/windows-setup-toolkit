#Requires -Version 7.0
<#
.SYNOPSIS
    Network-dependent link check: HEAD (falling back to a ranged GET) on
    every URL across every manifest, and reports the overall pass rate.
.DESCRIPTION
    Not part of the required CI job — some vendor pages block HEAD requests,
    block scripted clients outright, or simply rot between runs. Meant to run
    on its own scheduled, continue-on-error CI job. Exits 1 only if the
    2xx/3xx rate across all entries drops under 90%, since a handful of
    flaky or blocked vendor pages is normal.
.EXAMPLE
    pwsh -NoProfile -File tools/Test-ManifestLinks.ps1
#>

[CmdletBinding()]
param()

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
$manifestsDir = Join-Path $root 'manifests'

$manifestFiles = Get-ChildItem -LiteralPath $manifestsDir -Filter '*.json' -File

$results = [System.Collections.Generic.List[pscustomobject]]::new()

foreach ($file in $manifestFiles) {
    $entries = Get-Content -LiteralPath $file.FullName -Raw | ConvertFrom-Json -Depth 10
    foreach ($entry in $entries) {
        $label = if ($entry.PSObject.Properties.Name -contains 'storeId') { "$($entry.name) ($($entry.storeId))" } else { "$($entry.name) $($entry.version)" }
        $url = $entry.url
        $status = $null
        try {
            $response = Invoke-WebRequest -Uri $url -Method Head -MaximumRedirection 5 -TimeoutSec 20 -ErrorAction Stop
            $status = [int]$response.StatusCode
        } catch [System.Net.Http.HttpRequestException] {
            $status = -1
        } catch {
            try {
                $response = Invoke-WebRequest -Uri $url -Method Get -Headers @{ Range = 'bytes=0-0' } -MaximumRedirection 5 -TimeoutSec 20 -ErrorAction Stop
                $status = [int]$response.StatusCode
            } catch {
                $status = -1
            }
        }
        $ok = ($status -ge 200 -and $status -lt 400)
        $results.Add([pscustomobject]@{
            File = $file.Name
            Name = $label
            Url = $url
            Status = $status
            Ok = $ok
        })
    }
}

$results | ForEach-Object {
    $color = if ($_.Ok) { 'Green' } else { 'Red' }
    Write-Host ("[{0,4}] {1,-24} {2}" -f $_.Status, $_.File, $_.Name) -ForegroundColor $color
}

$total = $results.Count
$passing = ($results | Where-Object Ok).Count
$rate = if ($total -gt 0) { [math]::Round(100.0 * $passing / $total, 1) } else { 0 }

Write-Host ''
Write-Host "Pass rate: $passing/$total ($rate%)"

if ($rate -lt 90) {
    Write-Host 'Pass rate below 90% — one or more manifest URLs likely rotted and needs a refresh.' -ForegroundColor Red
    exit 1
}
exit 0
