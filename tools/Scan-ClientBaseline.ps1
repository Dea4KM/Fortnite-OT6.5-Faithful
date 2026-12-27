param(
    [Parameter(Mandatory = $true)]
    [string]$ClientRoot
)

$ErrorActionPreference = 'Continue'

try {
    $resolvedRoot = (Resolve-Path -LiteralPath $ClientRoot -ErrorAction Stop).Path
} catch {
    throw "ClientRoot does not exist or cannot be accessed: $ClientRoot"
}

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$documents = [Environment]::GetFolderPath('MyDocuments')
if ([string]::IsNullOrWhiteSpace($documents) -or !(Test-Path -LiteralPath $documents)) {
    $documents = $env:TEMP
}
$reportPath = Join-Path $documents "Fortnite-Client-Baseline-$stamp.txt"

$lines = New-Object System.Collections.Generic.List[string]
function Add-Line([string]$Value = '') {
    [void]$script:lines.Add($Value)
}

Add-Line 'FORTNITE CLIENT BASELINE SCAN'
Add-Line ('Scan time (local, ISO 8601): ' + [DateTimeOffset]::Now.ToString('o'))
Add-Line ('PowerShell version: ' + $PSVersionTable.PSVersion.ToString())
Add-Line ('Client root: ' + $resolvedRoot)
Add-Line 'Scope: metadata and configuration-path discovery only; no client files are modified.'
Add-Line 'Large PAK files are not hashed in this first pass.'
Add-Line

Add-Line '=== ROOT DIRECTORIES ==='
Get-ChildItem -LiteralPath $resolvedRoot -Directory -ErrorAction SilentlyContinue |
    Sort-Object Name |
    ForEach-Object { Add-Line ('DIR  ' + $_.Name) }
Add-Line

Add-Line '=== BUILD VERSION ==='
$buildVersionPath = Join-Path $resolvedRoot 'Engine\Build\Build.version'
if (Test-Path -LiteralPath $buildVersionPath) {
    Get-Content -LiteralPath $buildVersionPath | ForEach-Object { Add-Line $_ }
    try {
        $hash = (Get-FileHash -LiteralPath $buildVersionPath -Algorithm SHA256).Hash
        Add-Line ('Build.version SHA256: ' + $hash)
    } catch {
        Add-Line ('Build.version hash error: ' + $_.Exception.Message)
    }
} else {
    Add-Line 'Engine\Build\Build.version not found at expected relative path.'
}
Add-Line

Add-Line '=== EXECUTABLES ==='
$binaryRoots = @(
    (Join-Path $resolvedRoot 'Engine\Binaries'),
    (Join-Path $resolvedRoot 'FortniteGame\Binaries')
)
$executables = @()
foreach ($binaryRoot in $binaryRoots) {
    if (Test-Path -LiteralPath $binaryRoot) {
        $executables += Get-ChildItem -LiteralPath $binaryRoot -Filter '*.exe' -File -Recurse -ErrorAction SilentlyContinue
    } else {
        Add-Line ('Binary directory not found: ' + $binaryRoot)
    }
}
if ($executables.Count -eq 0) {
    Add-Line 'No executables found under the expected Engine/FortniteGame binary roots.'
} else {
    foreach ($file in ($executables | Sort-Object FullName)) {
        $version = ''
        try { $version = $file.VersionInfo.FileVersion } catch {}
        Add-Line ('EXE  {0} | bytes={1} | fileVersion={2}' -f $file.FullName.Substring($resolvedRoot.Length).TrimStart('\'), $file.Length, $version)
    }
}
Add-Line

Add-Line '=== MODULE / TARGET MANIFESTS ==='
$manifests = @()
foreach ($binaryRoot in $binaryRoots) {
    if (Test-Path -LiteralPath $binaryRoot) {
        $manifests += Get-ChildItem -LiteralPath $binaryRoot -File -Recurse -ErrorAction SilentlyContinue |
            Where-Object { $_.Extension -in @('.modules', '.target') }
    }
}
if ($manifests.Count -eq 0) {
    Add-Line 'No .modules or .target files found under the expected binary roots.'
} else {
    foreach ($file in $manifests) {
        Add-Line ('MANIFEST  ' + $file.FullName.Substring($resolvedRoot.Length).TrimStart('\'))
        if ($file.Extension -eq '.modules') {
            Get-Content -LiteralPath $file.FullName -ErrorAction SilentlyContinue |
                ForEach-Object { Add-Line ('  ' + $_) }
        }
    }
}
Add-Line

Add-Line '=== PAK FILES ==='
$pakRoot = Join-Path $resolvedRoot 'FortniteGame\Content\Paks'
if (Test-Path -LiteralPath $pakRoot) {
    $pakFiles = Get-ChildItem -LiteralPath $pakRoot -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Extension -in @('.pak', '.utoc', '.ucas') } |
        Sort-Object Name
    if ($pakFiles.Count -eq 0) { Add-Line 'No .pak, .utoc, or .ucas files found in FortniteGame\Content\Paks.' }
    foreach ($file in $pakFiles) {
        Add-Line ('PAK  {0} | bytes={1} | lastWriteUtc={2}' -f $file.Name, $file.Length, $file.LastWriteTimeUtc.ToString('o'))
    }
} else {
    Add-Line 'FortniteGame\Content\Paks not found at expected relative path.'
}
Add-Line

Add-Line '=== CONFIGURATION FILES ==='
$configRoots = @(
    (Join-Path $resolvedRoot 'FortniteGame\Config'),
    (Join-Path $resolvedRoot 'Engine\Config')
)
$configFiles = @()
foreach ($configRoot in $configRoots) {
    if (Test-Path -LiteralPath $configRoot) {
        $configFiles += Get-ChildItem -LiteralPath $configRoot -Filter '*.ini' -File -Recurse -ErrorAction SilentlyContinue
    }
}
if ($configFiles.Count -eq 0) {
    Add-Line 'No .ini files found under the expected config roots.'
} else {
    foreach ($file in ($configFiles | Sort-Object FullName)) {
        Add-Line ('INI  {0} | bytes={1}' -f $file.FullName.Substring($resolvedRoot.Length).TrimStart('\'), $file.Length)
    }
}
Add-Line

Add-Line '=== LAUNCHER BATCH FILES ==='
$batchFiles = @()
foreach ($scanRoot in @($resolvedRoot, (Join-Path $resolvedRoot 'FortniteGame\Binaries'))) {
    if (Test-Path -LiteralPath $scanRoot) {
        $batchFiles += Get-ChildItem -LiteralPath $scanRoot -Filter '*.bat' -File -ErrorAction SilentlyContinue
    }
}
if ($batchFiles.Count -eq 0) {
    Add-Line 'No launcher .bat files found at the root or FortniteGame\Binaries.'
} else {
    foreach ($file in ($batchFiles | Sort-Object FullName -Unique)) {
        Add-Line ('BATCH  ' + $file.Name)
        Get-Content -LiteralPath $file.FullName -ErrorAction SilentlyContinue | ForEach-Object {
            $line = $_ -replace '(?i)(password|token|secret|auth)=\S+', '$1=[REDACTED]'
            Add-Line ('  ' + $line)
        }
    }
}
Add-Line

Add-Line '=== SCAN LIMITS ==='
Add-Line 'This scan does not hash PAKs or executables, inspect binary strings, extract assets, modify launch settings, or contact any network service.'
Add-Line 'A missing expected path means only that the path was not found at that location; it does not prove the file is absent elsewhere.'
Add-Line

[System.IO.File]::WriteAllLines($reportPath, $lines, [System.Text.Encoding]::UTF8)
Write-Host 'Baseline scan completed.'
Write-Host ('Report: ' + $reportPath)
Write-Host 'No game files were modified.'
