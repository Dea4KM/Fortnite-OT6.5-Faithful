[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$ClientRoot,
    [string]$ReportDirectory = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Fortnite-Research-Reports'),
    [ValidateRange(1,20)][int]$MaxOffsetsPerTerm = 5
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
$reportPath = Join-Path $ReportDirectory "Fortnite-Server-Binary-Scan-FCB-011-$timestamp.md"
$null = New-Item -ItemType Directory -Path $ReportDirectory -Force
$report = New-Object 'System.Collections.Generic.List[string]'
$report.Add('# FCB-011 FortniteServer Binary and Module Scan')
$report.Add('')
$report.Add('- Timestamp (local, ISO 8601): ' + (Get-Date).ToString('o'))
$report.Add('- PowerShell: ' + $PSVersionTable.PSVersion.ToString())
$report.Add('- Verified build: UE 4.12.0 / CL 2870186 / ' + $build.BranchName)
$report.Add('- Scope: main-root Engine\Binaries\Win32 and FortniteGame\Binaries; manifest/name inventory outside the nested .lysEB layer.')
$report.Add('- Mode: read-only metadata and embedded-string scan. No files are modified or executed.')
$report.Add('- Nested .lysEB build layer is explicitly excluded.')
$report.Add('')

$binaryRoots = @(
    (Join-Path $ClientRoot 'Engine\Binaries\Win32'),
    (Join-Path $ClientRoot 'FortniteGame\Binaries')
)
$binaryFiles = New-Object 'System.Collections.Generic.List[System.IO.FileInfo]'
foreach ($binaryRoot in $binaryRoots) {
    if (Test-Path -LiteralPath $binaryRoot -PathType Container) {
        foreach ($item in (Get-ChildItem -LiteralPath $binaryRoot -File -Recurse -Force -ErrorAction Stop | Where-Object { $_.Extension -in @('.exe','.dll') })) {
            $binaryFiles.Add($item)
        }
    }
}
$binaryFiles = @($binaryFiles | Sort-Object FullName -Unique)

function Get-RelativeClientPath([string]$FullName, [string]$Root) {
    return $FullName.Substring($Root.Length).TrimStart('\').Replace('\','/')
}

function Get-PeMachine([string]$Path) {
    $stream = $null
    $reader = $null
    try {
        $stream = [System.IO.File]::OpenRead($Path)
        $reader = New-Object System.IO.BinaryReader($stream)
        if ($stream.Length -lt 64) { return 'TooSmall' }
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
            default { return ('Unknown (0x{0:X4})' -f $machine) }
        }
    } catch {
        return ('PEReadError: ' + $_.Exception.Message)
    } finally {
        if ($reader) { $reader.Dispose() } elseif ($stream) { $stream.Dispose() }
    }
}

$report.Add('## Main-root binary inventory')
$report.Add('')
if ($binaryFiles.Count -eq 0) {
    $report.Add('- No EXE/DLL files found in the selected main-root binary directories.')
} else {
    foreach ($binary in $binaryFiles) {
        $relative = Get-RelativeClientPath $binary.FullName $ClientRoot
        $machine = Get-PeMachine $binary.FullName
        $hash = (Get-FileHash -LiteralPath $binary.FullName -Algorithm SHA256).Hash
        $report.Add(('- `{0}` | {1} bytes | {2} | SHA-256 `{3}`' -f $relative,$binary.Length,$machine,$hash))
    }
}
$report.Add('')

$allFiles = Get-ChildItem -LiteralPath $ClientRoot -File -Recurse -Force -ErrorAction Stop | Where-Object {
    $relative = Get-RelativeClientPath $_.FullName $ClientRoot
    !$relative.StartsWith('.lysEB/', [System.StringComparison]::OrdinalIgnoreCase)
}
$manifests = @($allFiles | Where-Object { $_.Extension -in @('.modules','.target') })
$namedCandidates = @($allFiles | Where-Object { $_.Name -match '(?i)FortniteServer|FortGameMode|DedicatedServer' })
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

$terms = @(
    'FortniteServer',
    'FortGameModeZone',
    'FortGameModeKeep',
    'FortGameModeManor',
    'FortGameModeOutpost',
    'FortGameModeEmptyDedicated',
    'FortGameModeFrontEnd',
    'FortGamePvPBase',
    'OnlineSubsystemMcp',
    'McpDedicatedServerCommandUrl',
    'McpClientCommandUrl',
    'FortMcpProfileAccount',
    'FortMcpWorlds',
    'FortGameInstance'
)
$report.Add('## Embedded string search')
$report.Add('')
$report.Add('Search targets are the EXE/DLL files listed in the main-root binary inventory above. Each file is read as raw bytes and decoded as ASCII and UTF-16LE for exact case-insensitive identifier matching.')
$report.Add('Offsets are zero-based byte offsets in the original file. At most ' + $MaxOffsetsPerTerm + ' offsets per term and encoding are recorded.')
$report.Add('')
$totalHitFiles = 0

foreach ($binary in $binaryFiles) {
    $relative = Get-RelativeClientPath $binary.FullName $ClientRoot
    $bytes = [System.IO.File]::ReadAllBytes($binary.FullName)
    $ascii = [System.Text.Encoding]::ASCII.GetString($bytes)
    $wide = [System.Text.Encoding]::Unicode.GetString($bytes)
    $fileHits = New-Object 'System.Collections.Generic.List[string]'
    foreach ($term in $terms) {
        foreach ($encoding in @('ASCII','UTF-16LE')) {
            if ($encoding -eq 'ASCII') { $textValue = $ascii; $offsetFactor = 1 }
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
                $fileHits.Add(('- `{0}` [{1}]: {2} occurrence(s); byte offsets: {3}' -f $term,$encoding,$count,($positions -join ', ')))
            }
        }
    }
    if ($fileHits.Count -gt 0) {
        $totalHitFiles++
        $report.Add('### ' + $relative.Replace('`',''))
        $report.Add('')
        foreach ($hit in $fileHits) { $report.Add($hit) }
        $report.Add('')
    }
    $bytes = $null
    $ascii = $null
    $wide = $null
}
if ($binaryFiles.Count -eq 0) { $report.Add('- String search skipped because no target binaries were found.') }
elseif ($totalHitFiles -eq 0) { $report.Add('- No target identifiers were found in any scanned PE image.') }
else { $report.Add('- Target identifiers were found in ' + $totalHitFiles + ' scanned PE image(s).') }

$report.Add('## Interpretation limits')
$report.Add('')
$report.Add('- A positive hit proves only that the identifier bytes occur in that file; it does not prove a class is registered, loadable, or usable by a server target.')
$report.Add('- No hit does not prove the implementation is absent. Names may be stripped, encoded, stored in another representation, or located in files outside this bounded scan.')
$report.Add('- The search excludes the nested `.lysEB` installation and excludes Engine ThirdParty binaries. It does not scan the 13.4 GB PAK payload or attempt disassembly.')
$report.Add('- Project metadata declares FortniteServer as ServerOnly; this scan tests whether relevant identifiers or separately named files are present in the selected main-root binaries.')
$report.Add('- No binary is executed, patched, or uploaded by this script.')
$report.Add('')

$encoding = [System.Text.UTF8Encoding]::new($false)
[System.IO.File]::WriteAllLines($reportPath,$report,$encoding)
$reportHash = (Get-FileHash -LiteralPath $reportPath -Algorithm SHA256).Hash
Write-Output 'FCB-011 scan report created.'
Write-Output ('Report: ' + $reportPath)
Write-Output ('Report size: ' + (Get-Item -LiteralPath $reportPath).Length + ' bytes')
Write-Output ('Report SHA-256: ' + $reportHash)
Write-Output ('Main-root EXE/DLL files scanned: ' + $binaryFiles.Count)
Write-Output ('Main-root .modules/.target manifests: ' + $manifests.Count)
Write-Output 'No game executable was launched.'