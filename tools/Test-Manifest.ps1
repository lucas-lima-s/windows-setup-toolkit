#Requires -Version 7.0
<#
.SYNOPSIS
    Validates every manifest under manifests/ against the JSON Schema plus the
    cross-field rules the schema cannot express.
.DESCRIPTION
    Two manifest shapes are validated:
      - Program/driver manifests (programs.*.json, drivers.*.json): validated
        against manifests/schema/manifest.schema.json, then against the
        urlKind/sha256 cross-field rules.
      - The Store-app manifest (store-apps.json): a simpler shape with its own
        checks (storeId format, url pattern, unique storeId).
    Exits 0 and prints entry counts on success; exits 1 and prints every
    violation otherwise.
.EXAMPLE
    pwsh -NoProfile -File tools/Test-Manifest.ps1
#>

[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$manifestsDir = Join-Path $root 'manifests'
$schemaPath = Join-Path $manifestsDir 'schema/manifest.schema.json'

$driverFiles = @(
    'drivers.dell-g15-5525.json',
    'drivers.dell-g15-5530.json',
    'drivers.desktop-am4.json'
)
$programFiles = @('programs.core.json', 'programs.dev.json')
$storeAppsFile = 'store-apps.json'

$findings = [System.Collections.Generic.List[string]]::new()
function Add-Finding {
    param(
        [Parameter(Mandatory)][string]$File,
        [Parameter(Mandatory)][string]$Message
    )
    $findings.Add("${File}: ${Message}")
}

$schemaJson = Get-Content -LiteralPath $schemaPath -Raw

function Test-EntrySchemaFile {
    param(
        [Parameter(Mandatory)][string]$FileName
    )
    $path = Join-Path $manifestsDir $FileName
    $raw = Get-Content -LiteralPath $path -Raw
    if (-not (Test-Json -Json $raw -Schema $schemaJson -ErrorAction SilentlyContinue)) {
        Test-Json -Json $raw -Schema $schemaJson -ErrorVariable schemaErrors -ErrorAction SilentlyContinue | Out-Null
        foreach ($e in $schemaErrors) { Add-Finding -File $FileName -Message "schema violation: $($e.Exception.Message)" }
    }
    $entries = $raw | ConvertFrom-Json -Depth 10

    $seenIds = [System.Collections.Generic.HashSet[string]]::new()
    foreach ($entry in $entries) {
        if (-not $seenIds.Add($entry.id)) {
            Add-Finding -File $FileName -Message "duplicate id '$($entry.id)'"
        }
        if ($entry.url -notmatch '^https://') {
            Add-Finding -File $FileName -Message "entry '$($entry.id)': url must start with https://"
        }
        if ([string]::IsNullOrWhiteSpace($entry.version)) {
            Add-Finding -File $FileName -Message "entry '$($entry.id)': version must be non-empty"
        }
        switch ($entry.urlKind) {
            'pinned' {
                if ($null -eq $entry.sha256 -or $entry.sha256 -notmatch '^[a-f0-9]{64}$') {
                    Add-Finding -File $FileName -Message "entry '$($entry.id)': urlKind=pinned requires a 64-hex sha256"
                }
                if ([string]::IsNullOrWhiteSpace($entry.sha256CapturedOn)) {
                    Add-Finding -File $FileName -Message "entry '$($entry.id)': urlKind=pinned requires sha256CapturedOn"
                }
            }
            { $_ -in 'evergreen', 'manual' } {
                if ($null -ne $entry.sha256) {
                    Add-Finding -File $FileName -Message "entry '$($entry.id)': urlKind=$($entry.urlKind) must have sha256=null (a stub's hash changes and would be a lie)"
                }
            }
            default {
                Add-Finding -File $FileName -Message "entry '$($entry.id)': urlKind must be one of pinned, evergreen, manual"
            }
        }
    }
    return $entries.Count
}

function Test-StoreAppsFile {
    param(
        [Parameter(Mandatory)][string]$FileName
    )
    $path = Join-Path $manifestsDir $FileName
    $entries = Get-Content -LiteralPath $path -Raw | ConvertFrom-Json -Depth 10

    $seenIds = [System.Collections.Generic.HashSet[string]]::new()
    foreach ($entry in $entries) {
        if (-not $seenIds.Add($entry.storeId)) {
            Add-Finding -File $FileName -Message "duplicate storeId '$($entry.storeId)'"
        }
        if ($entry.storeId -notmatch '^[A-Z0-9]{10,16}$') {
            Add-Finding -File $FileName -Message "entry '$($entry.storeId)': storeId does not look like a Microsoft Store product id"
        }
        if ([string]::IsNullOrWhiteSpace($entry.name)) {
            Add-Finding -File $FileName -Message "entry '$($entry.storeId)': name must be non-empty"
        }
        if ($entry.url -notmatch '^https://apps\.microsoft\.com/detail/') {
            Add-Finding -File $FileName -Message "entry '$($entry.storeId)': url must be an apps.microsoft.com/detail/ link"
        }
        if ([string]::IsNullOrWhiteSpace($entry.category)) {
            Add-Finding -File $FileName -Message "entry '$($entry.storeId)': category must be non-empty"
        }
    }
    return $entries.Count
}

$programCount = 0
foreach ($f in $programFiles) { $programCount += Test-EntrySchemaFile -FileName $f }

$driverCount = 0
foreach ($f in $driverFiles) { $driverCount += Test-EntrySchemaFile -FileName $f }

$storeCount = Test-StoreAppsFile -FileName $storeAppsFile

if ($programCount -lt 55) { Add-Finding -File 'programs.*.json' -Message "expected >= 55 total program entries, found $programCount" }
if ($storeCount -ne 7) { Add-Finding -File $storeAppsFile -Message "expected exactly 7 Store-app entries, found $storeCount" }
if ($driverCount -lt 20) { Add-Finding -File 'drivers.*.json' -Message "expected >= 20 total driver entries, found $driverCount" }

Write-Host "Programs:   $programCount entries"
Write-Host "Store apps: $storeCount entries"
Write-Host "Drivers:    $driverCount entries"
Write-Host ""

if ($findings.Count -gt 0) {
    Write-Host "$($findings.Count) finding(s):" -ForegroundColor Red
    foreach ($finding in $findings) { Write-Host "  - $finding" -ForegroundColor Red }
    exit 1
}

Write-Host "All manifests valid (0 findings)." -ForegroundColor Green
exit 0
