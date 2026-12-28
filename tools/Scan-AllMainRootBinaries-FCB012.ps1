[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$ClientRoot,
    [string]$ReportDirectory = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Fortnite-Research-Reports'),
    [ValidateRange(1,20)][int]$MaxOffsetsPerTerm = 5,
    [ValidateRange(16,1024)][int]$MaxStringScanMiB = 96
)

$ErrorActionPreference = 'Stop'
$ClientRoot = (Resolve-Path -LiteralPath $ClientRoot).Path.TrimEnd('\')
$versionPath = Join-Path $ClientRoot 'Engine\Build\Build.version'
if (!(Test-Path -LiteralPath $versionPath -PathType Leaf)) { throw 'Engine\Build\Build.version not found. ClientRoot must be the main client root.' }
$build = Get-Content -LiteralPath $versionPath -Raw | ConvertFrom-Json
if ($build.MajorVersion -ne 4 -or $build.MinorVersion -ne 12 -or $build.PatchVersion -ne 0 -or $build.Changelist -ne 2870186) {
    throw ('Wrong build layer. Expected UE 4.12.0 / CL 2870186; found UE {0}.{1}.{2} / CL {3}.' -f $build.MajorVersion,$build.MinorVersion,$build.PatchVersion,$build.Changelist)
}

$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$reportPath = Join-Path $ReportDirectory "Fortnite-All-MainRoot-Binaries-FCB-012-$timestamp.md"
$null = New-Item -ItemType Directory -Path $ReportDirectory -Force
$report = New-Object 'System.Collections.Generic.List[string]'
$report.Add('# FCB-012 Complete Main-Root PE Inventory and Identifier Scan')
$report.Add('')
$report.Add('- Timestamp (local, ISO 8601): ' + (Get-Date).ToString('o'))
$report.Add('- PowerShell: ' + $PSVersionTable.PSVersion.ToString())
$report.Add('- Verified build: UE 4.12.0 / CL 2870186 / ' + $build.BranchName)
$report.Add('- Scope: every EXE/DLL and .modules/.target file under the main root, excluding the nested .lysEB installation.')
$report.Add('- Includes Engine ThirdParty and nonstandard binary locations.')
$report.Add('- Mode: read-only metadata and exact embedded string search. No binary is executed or modified.')
$report.Add('- String scan maximum per PE: ' + $MaxStringScanMiB + ' MiB.')
$report.Add('')

$allFiles = @(Get-ChildItem -LiteralPath $ClientRoot -File -Recurse -Force -ErrorAction Stop)
$mainFiles = @($allFiles | Where-Object {
    $relative = $_.FullName.Substring($ClientRoot.Length).TrimStart('\').Replace('\','/')
    !$relative.StartsWith('.lysEB/', [System.StringComparison]::OrdinalIgnoreCase)
})
$excludedLayerFiles = $allFiles.Count - $mainFiles.Count
$peFiles = @($mainFiles | Where-Object { $_.Extension -in @('.exe','.dll') } | Sort-Object FullName -Unique)
$manifests = @($mainFiles | Where-Object { $_.Extension -in @('.modules','.target') })
$namedCandidates = @($mainFiles | Where-Object { $_.Name -match '(?i)FortniteServer|FortGameMode|DedicatedServer' })
$report.Add('## Scope counts')
$report.Add('')
$report.Add('- All files under supplied root: ' + $allFiles.Count)
$report.Add('- Files excluded from nested .lysEB layer: ' + $excludedLayerFiles)
$report.Add('- Main-root files considered: ' + $mainFiles.Count)
$report.Add('- Main-root EXE/DLL files: ' + $peFiles.Count)
$report.Add('- Main-root .modules/.target manifests: ' + $manifests.Count)
$report.Add('- Main-root server/game-mode-named files: ' + $namedCandidates.Count)
$report.Add('')

function Get-RelativeClientPath([string]$FullName, [string]$Root) {
    return $FullName.Substring($Root.Length).TrimStart('\').Replace('\','/')
}

function Get-PeMachineFromPath([string]$Path) {
    $stream = $null
    $reader = $null
    try {
        $stream = [System.IO.File]::OpenRead($Path)
        $reader = New-Object System.IO.BinaryReader($stream)
        if ($stream.Length -lt 64) { return 'TooSmall' }
        $stream.Position = 0
        if ($reader.ReadUInt16() -ne 0x5A4D) { return 'NotPE' }
        $stream.Position = 0x3C
        $peOffset = $reader.ReadInt32()
        if ($peOffset -lt 0 -or $peOffset -gt ($stream.Length - 6)) { return 'InvalidPEOffset' }
        $stream.Position = $peOffset
        if ($reader.ReadUInt32() -ne 0x00004550) { return 'NoPESignature' }
        $machine = $reader.ReadUInt16()
        switch ($machine) {
            0x014c { return 'x86 (0x014C)' }
            0x8664 { return 'x64 (0x8664)' }
            0x01c0 { return 'ARM (0x01C0)' }
            0xaa64 { return 'ARM64 (0xAA64)' }
            default { return ('Unknown PE machine (0x{0:X4})' -f $machine) }
        }
    } catch {
        return ('PEReadError: ' + $_.Exception.Message)
    } finally {
        if ($reader) { $reader.Dispose() } elseif ($stream) { $stream.Dispose() }
    }
}

$terms = @(
    'FortniteServer',
    'FortGameModeZone',
    'FortGameModeKeep',
    'FortGameModeManor',
    'FortGameModeOutpost',
    'FortGameModeEmptyDedicated',
    'FortGameModeFrontEnd',
    'FortGamePvPBase',
    'DedicatedServer',
    'OnlineSubsystemMcp',
    'McpDedicatedServerCommandUrl',
    'McpClientCommandUrl',
    'FortMcpProfileAccount',
    'FortMcpWorlds',
    'FortGameInstance'
)
$maxBytes = [int64]$MaxStringScanMiB * 1MB
$report.Add('## Complete main-root PE inventory')
$report.Add('')
$scanResults = New-Object 'System.Collections.Generic.List[object]'
$index = 0
foreach ($peFile in $peFiles) {
    $index++
    $relative = Get-RelativeClientPath $peFile.FullName $ClientRoot
    $hash = (Get-FileHash -LiteralPath $peFile.FullName -Algorithm SHA256).Hash
    $machine = Get-PeMachineFromPath $peFile.FullName
    $stringStatus = 'Skipped: exceeds configured string-scan size cap'
    $fileHits = New-Object 'System.Collections.Generic.List[string]'
    if ($peFile.Length -le $maxBytes) {
        $bytes = [System.IO.File]::ReadAllBytes($peFile.FullName)
        if ($machine -notmatch '^(NotPE|TooSmall|InvalidPEOffset|NoPESignature|PEReadError)') {
            $ascii = [System.Text.Encoding]::ASCII.GetString($bytes)
            $wide = [System.Text.Encoding]::Unicode.GetString($bytes)
            foreach ($term in $terms) {
                foreach ($encodingName in @('ASCII','UTF-16LE')) {
                    if ($encodingName -eq 'ASCII') { $textValue = $ascii; $offsetFactor = 1 }
                    else { $textValue = $wide; $offsetFactor = 2 }
                    $positions = New-Object 'System.Collections.Generic.List[string]'
                    $count = 0
                    $position = 0
                    while (($position = $textValue.IndexOf($term,$position,[System.StringComparison]::OrdinalIgnoreCase)) -ge 0) {
                        $count++
                        if ($positions.Count -lt $MaxOffsetsPerTerm) { $positions.Add([string]($position * $offsetFactor)) }
                        $position += $term.Length
                    }
                    if ($count -gt 0) {
                        $fileHits.Add(('- `{0}` [{1}]: {2} occurrence(s); byte offsets: {3}' -f $term,$encodingName,$count,($positions -join ', ')))
                    }
                }
            }
            $stringStatus = 'Scanned'
            $ascii = $null
            $wide = $null
        } else {
            $stringStatus = 'Skipped: invalid PE image'
        }
        $bytes = $null
    }
    $scanResults.Add([pscustomobject]@{ Path=$relative; Length=$peFile.Length; Machine=$machine; SHA256=$hash; StringStatus=$stringStatus; Hits=$fileHits })
    $report.Add(('- `{0}` | {1} bytes | {2} | strings: {3} | SHA-256 `{4}`' -f $relative,$peFile.Length,$machine,$stringStatus,$hash))
    if ($index % 25 -eq 0) { Write-Output ('Processed {0}/{1} PE files...' -f $index,$peFiles.Count) }
}
if ($peFiles.Count -eq 0) { $report.Add('- No EXE/DLL files found outside .lysEB.') }
$report.Add('')

$report.Add('## Module and target manifests')
$report.Add('')
if ($manifests.Count -eq 0) { $report.Add('- No .modules or .target files found in the main root outside .lysEB.') }
else { foreach ($file in $manifests) { $report.Add('- `' + (Get-RelativeClientPath $file.FullName $ClientRoot) + '` | ' + $file.Length + ' bytes') } }
$report.Add('')
$report.Add('## Fortnite/server-named file candidates')
$report.Add('')
if ($namedCandidates.Count -eq 0) { $report.Add('- No main-root file names matched FortniteServer, FortGameMode, or DedicatedServer outside .lysEB.') }
else { foreach ($file in $namedCandidates) { $report.Add('- `' + (Get-RelativeClientPath $file.FullName $ClientRoot) + '` | ' + $file.Length + ' bytes') } }
$report.Add('')

$report.Add('## Embedded string search results')
$report.Add('')
$hitFileCount = 0
$scannedFileCount = @($scanResults | Where-Object { $_.StringStatus -eq 'Scanned' }).Count
$skippedFileCount = $scanResults.Count - $scannedFileCount
foreach ($result in $scanResults) {
    if ($result.Hits.Count -gt 0) {
        $hitFileCount++
        $report.Add('### ' + $result.Path)
        $report.Add('')
        foreach ($hit in $result.Hits) { $report.Add($hit) }
        $report.Add('')
    }
}
if ($hitFileCount -eq 0) { $report.Add('- No target identifiers found in any scanned PE image.') }
else { $report.Add(('- Target identifiers found in {0} PE image(s); {1} PE image(s) scanned; {2} skipped.' -f $hitFileCount,$scannedFileCount,$skippedFileCount)) }
$report.Add('')

$report.Add('## Interpretation limits')
$report.Add('')
$report.Add('- This scan covers EXE/DLL files across the entire main root outside `.lysEB`, including Engine ThirdParty and nonstandard locations. It does not scan the nested UE4.14 layer.')
$report.Add('- The string pass uses exact case-insensitive ASCII and UTF-16LE matches; it does not disassemble code, resolve Unreal reflection metadata, or prove that a class can load.')
$report.Add('- PE files larger than the configured maximum are inventoried and hashed, but their contents are skipped by the string pass; the skipped count and per-file reason are recorded.')
$report.Add('- No string hit is not proof of absence. Identifiers may be stripped, encoded, stored in another representation, or implemented outside PE files.')
$report.Add('- No binary is executed, patched, or modified. The 13.4 GB PAK is not opened by this script.')
$report.Add('')

$encoding = [System.Text.UTF8Encoding]::new($false)
[System.IO.File]::WriteAllLines($reportPath,$report,$encoding)
$reportHash = (Get-FileHash -LiteralPath $reportPath -Algorithm SHA256).Hash
Write-Output 'FCB-012 scan report created.'
Write-Output ('Report: ' + $reportPath)
Write-Output ('Report size: ' + (Get-Item -LiteralPath $reportPath).Length + ' bytes')
Write-Output ('Report SHA-256: ' + $reportHash)
Write-Output ('Main-root PE files inventoried: ' + $peFiles.Count)
Write-Output ('PE files string-scanned: ' + $scannedFileCount)
Write-Output ('PE files skipped by size or invalid format: ' + $skippedFileCount)
Write-Output ('Main-root .modules/.target manifests: ' + $manifests.Count)
Write-Output 'No game executable was launched.'