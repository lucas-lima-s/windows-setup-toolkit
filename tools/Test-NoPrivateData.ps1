#Requires -Version 7.0
<#
.SYNOPSIS
    The required privacy/security guard: scans every tracked file for leaked
    identity, machine paths, and binary payloads that should never be
    committed to this repository.
.DESCRIPTION
    Runs `git ls-files` and greps the resulting file list for a denylist of
    literal strings and patterns, plus a separate check for tracked binary
    extensions. Prints file:line for every hit and exits 1 if any is found.
.EXAMPLE
    pwsh -NoProfile -File tools/Test-NoPrivateData.ps1
#>

[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Push-Location $root
try {
    $trackedFiles = git ls-files
} finally {
    Pop-Location
}

$findings = [System.Collections.Generic.List[string]]::new()

$exemptFiles = @(
    'tools/Test-NoPrivateData.ps1',
    'LICENSE'
)

$substringDenylist = @(
    'lucas',
    'drythz',
    'e-deploy',
    'edeploy',
    'systools',
    'lucas.lima@',
    'C:\Users\lucas',
    'F:\Users\lucas',
    'D:\Projects',
    'E:\W11-toolkit',
    'F:\temp',
    'JNEWQH-H4Y5RJ-5EUFY6'
)

$wholeWordDenylist = @(
    'EDP',
    'RDC',
    'RBI'
)

$termExemptions = @{
    'OneDrive' = @(
        'optimizations/99-optional/disable-program-bloat.ps1',
        'optimizations/99-optional/README.md'
    )
    'SimonTatham\PuTTY\Sessions' = @(
        'optimizations/99-optional/New-PuttySessions.ps1',
        'optimizations/99-optional/README.md'
    )
}

$rfc1918Regex = '\b(10\.|192\.168\.|172\.(1[6-9]|2[0-9]|3[01])\.)\d{1,3}\.\d{1,3}\b'

$ipLikeWhitelist = @(
    '1.1.1.1', '1.0.0.1',
    '1.1.1.2', '1.0.0.2',
    '1.1.1.3', '1.0.0.3',
    '9.9.9.9', '149.112.112.112',
    '94.140.14.14', '94.140.15.15',
    '10.0.300', '10.1.19468', '10.91.91'
)

$binaryExtensionPattern = '\.(exe|msi|msix|zip|7z|iso|pdf|icm|pdb)$'

function Test-DenylistHit {
    param(
        [Parameter(Mandatory)][string]$Term,
        [Parameter(Mandatory)][string]$File,
        [Parameter(Mandatory)][bool]$Matched
    )
    if (-not $Matched) { return $false }
    $exemptedFiles = $termExemptions[$Term]
    if ($exemptedFiles -and $exemptedFiles -contains $File) { return $false }
    return $true
}

foreach ($file in $trackedFiles) {
    if ($file -match $binaryExtensionPattern) {
        $findings.Add("${file}:0: tracked binary file ($($Matches[1]))")
    }
}

$textLikeFiles = $trackedFiles | Where-Object { $_ -notmatch $binaryExtensionPattern -and $exemptFiles -notcontains $_ }

$allTerms = @()
$allTerms += ($substringDenylist + $termExemptions.Keys) | ForEach-Object { @{ Term = $_; WholeWord = $false } }
$allTerms += $wholeWordDenylist | ForEach-Object { @{ Term = $_; WholeWord = $true } }

foreach ($file in $textLikeFiles) {
    $fullPath = Join-Path $root $file
    if (-not (Test-Path -LiteralPath $fullPath -PathType Leaf)) { continue }

    $lines = Get-Content -LiteralPath $fullPath -ErrorAction SilentlyContinue
    if ($null -eq $lines) { continue }

    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        $lineNumber = $i + 1

        foreach ($entry in $allTerms) {
            $term = $entry.Term
            $pattern = if ($entry.WholeWord) { "\b$([regex]::Escape($term))\b" } else { [regex]::Escape($term) }
            $isMatch = $line -match $pattern
            if (Test-DenylistHit -Term $term -File $file -Matched $isMatch) {
                $findings.Add("${file}:${lineNumber}: matched denylist term '$term'")
            }
        }

        $ipMatches = [regex]::Matches($line, $rfc1918Regex)
        foreach ($m in $ipMatches) {
            if ($ipLikeWhitelist -notcontains $m.Value) {
                $findings.Add("${file}:${lineNumber}: matched private-IP pattern '$($m.Value)'")
            }
        }
    }
}

if ($findings.Count -gt 0) {
    Write-Host "$($findings.Count) findings:" -ForegroundColor Red
    foreach ($finding in $findings) { Write-Host "  $finding" -ForegroundColor Red }
    exit 1
}

Write-Host '0 findings' -ForegroundColor Green
exit 0
