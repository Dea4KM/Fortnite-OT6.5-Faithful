param(
    [Parameter(Mandatory = $true)]
    [string]$RepakPath,

    [Parameter(Mandatory = $true)]
    [string]$PakPath,

    [string]$OutputRoot = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Fortnite-OT6.5-Workbench'),

    [string]$ReportDirectory = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Fortnite-Research-Reports')
)

$ErrorActionPreference = 'Stop'

$timestamp = [DateTimeOffset]::Now.ToString('o')
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$expectedPakSize = [Int64]13434345568
$expectedRepakExeHash = 'FCD538E5994B9BB833622D425AE346F4E0692F02D4B0025114A559F9B6286022'
$expectedFooterHash = '27372249e359120174f79fc56d0ea3719a4dd938'
$expectedFooterVersion = '3'
$repakExeHash = ''
$repakVersion = ''
$pakName = ''
$pakSize = ''
$footerStatus = 'Not checked'
$footerVersion = ''
$indexOffset = ''
$indexSize = ''
$footerHash = ''
$computedHash = ''
$infoVersion = ''
$mountPoint = ''
$encryptedIndex = ''
$compression = ''
$listExitCode = 'Not run'
$unpackExitCode = 'Not run'
$outputRelative = ''
$errorText = ''
$status = 'FAILED'
$resolvedRepak = $null
$resolvedPak = $null
$runDirectory = $null
$allFiles = @()

$targets = @(
    [PSCustomObject]@{ Path = 'Engine/Config/BaseEngine.ini'; Size = [Int64]189789 },
    [PSCustomObject]@{ Path = 'FortniteGame/Config/DefaultEngine.ini'; Size = [Int64]61636 },
    [PSCustomObject]@{ Path = 'FortniteGame/Config/DefaultGame.ini'; Size = [Int64]39644 },
    [PSCustomObject]@{ Path = 'FortniteGame/FortniteGame.uproject'; Size = [Int64]3041 },
    [PSCustomObject]@{ Path = 'FortniteGame/Plugins/OnlineGameplayFramework/OnlineGameplayFramework.uplugin'; Size = [Int64]512 },
    [PSCustomObject]@{ Path = 'FortniteGame/Plugins/Social/Social.uplugin'; Size = [Int64]440 },
    [PSCustomObject]@{ Path = 'FortniteGame/Content/Maps/FortniteEmptyDedicated.umap'; Size = [Int64]5938 }
)

function Invoke-RepakText([string[]]$Arguments) {
    $items = @(& $resolvedRepak @Arguments 2>&1)
    $code = $LASTEXITCODE
    $text = ($items | ForEach-Object { [string]$_ }) -join [Environment]::NewLine
    return [PSCustomObject]@{ ExitCode = $code; Text = $text }
}

function Get-PakFooterIndexCheck([string]$Path) {
    $stream = $null
    $reader = $null
    try {
        $stream = [System.IO.File]::Open(
            $Path,
            [System.IO.FileMode]::Open,
            [System.IO.FileAccess]::Read,
            [System.IO.FileShare]::Read
        )
        $reader = New-Object System.IO.BinaryReader($stream)
        $fileLength = $stream.Length
        if ($fileLength -lt 44) { throw 'PAK is too small to contain a legacy footer.' }

        $tailLength = if ($fileLength -ge 256) { 256 } else { [int]$fileLength }
        $tailStart = $fileLength - $tailLength
        $stream.Position = $tailStart
        $tail = $reader.ReadBytes($tailLength)

        $candidate = $null
        for ($i = 0; $i -le ($tail.Length - 44); $i++) {
            if (
                $tail[$i] -eq 0xE1 -and $tail[$i + 1] -eq 0x12 -and
                $tail[$i + 2] -eq 0x6F -and $tail[$i + 3] -eq 0x5A
            ) {
                $candidateVersion = [BitConverter]::ToUInt32($tail, $i + 4)
                $absoluteOffset = $tailStart + $i
                if ($candidateVersion -ge 1 -and $candidateVersion -le 3 -and $absoluteOffset -eq ($fileLength - 44)) {
                    $candidate = [PSCustomObject]@{ TailOffset = $i; Version = $candidateVersion; AbsoluteOffset = $absoluteOffset }
                    break
                }
            }
        }
        if ($null -eq $candidate) { throw 'No standard version 1-3 footer was confirmed exactly at end-of-file.' }

        $p = [int]$candidate.TailOffset
        $readIndexOffset = [BitConverter]::ToUInt64($tail, $p + 8)
        $readIndexSize = [BitConverter]::ToUInt64($tail, $p + 16)
        $readExpectedHash = ([BitConverter]::ToString($tail, $p + 24, 20)).Replace('-', '').ToLowerInvariant()

        if ($readIndexOffset -gt [UInt64]$candidate.AbsoluteOffset) { throw 'Index offset is beyond footer.' }
        if ($readIndexSize -gt ([UInt64]$candidate.AbsoluteOffset - $readIndexOffset)) { throw 'Index bounds extend into footer.' }
        if ($readIndexSize -gt 268435456) { throw 'Index exceeds the 256 MiB safety limit.' }

        $stream.Position = [Int64]$readIndexOffset
        $indexBytes = $reader.ReadBytes([Int32]$readIndexSize)
        if ([UInt64]$indexBytes.Length -ne $readIndexSize) { throw 'Index read was truncated.' }

        $sha1 = [System.Security.Cryptography.SHA1]::Create()
        try {
            $readComputedHash = ([BitConverter]::ToString($sha1.ComputeHash($indexBytes))).Replace('-', '').ToLowerInvariant()
        } finally {
            $sha1.Dispose()
        }

        return [PSCustomObject]@{
            Version = [string]$candidate.Version
            IndexOffset = [string]$readIndexOffset
            IndexSize = [string]$readIndexSize
            FooterHash = $readExpectedHash
            ComputedHash = $readComputedHash
            Match = ($readComputedHash -eq $readExpectedHash)
        }
    } finally {
        if ($reader) { $reader.Dispose() } elseif ($stream) { $stream.Dispose() }
    }
}

try {
    $resolvedRepak = (Resolve-Path -LiteralPath $RepakPath -ErrorAction Stop).Path
    $resolvedPak = (Resolve-Path -LiteralPath $PakPath -ErrorAction Stop).Path
    if ([System.IO.Path]::GetFileName($resolvedRepak) -ine 'repak.exe') { throw 'RepakPath must point to repak.exe.' }
    if ([System.IO.Path]::GetExtension($resolvedPak) -ine '.pak') { throw 'PakPath must point to a .pak file.' }

    $repakExeHash = (Get-FileHash -LiteralPath $resolvedRepak -Algorithm SHA256).Hash.ToUpperInvariant()
    if ($repakExeHash -ne $expectedRepakExeHash) { throw 'repak.exe SHA-256 does not match the previously verified FCB-007 binary.' }

    $pakItem = Get-Item -LiteralPath $resolvedPak
    $pakName = [System.IO.Path]::GetFileName($resolvedPak)
    $pakSize = [string]$pakItem.Length
    if ($pakName -ine 'FortniteGame-WindowsClient.pak') { throw ('Unexpected PAK filename: ' + $pakName) }
    if ($pakItem.Length -ne $expectedPakSize) { throw ('Expected main CL2870186 PAK size ' + $expectedPakSize + '; found ' + $pakItem.Length + '.') }

    $pakDirectory = Split-Path -Parent $resolvedPak
    $contentDirectory = Split-Path -Parent $pakDirectory
    $gameDirectory = Split-Path -Parent $contentDirectory
    if (
        [System.IO.Path]::GetFileName($pakDirectory) -ine 'Paks' -or
        [System.IO.Path]::GetFileName($contentDirectory) -ine 'Content' -or
        [System.IO.Path]::GetFileName($gameDirectory) -ine 'FortniteGame'
    ) { throw 'PAK is not in the expected FortniteGame/Content/Paks directory structure.' }
    $clientRootGuess = Split-Path -Parent $gameDirectory

    $versionResult = Invoke-RepakText -Arguments @('--version')
    if ($versionResult.ExitCode -ne 0 -or $versionResult.Text -notmatch '(?i)\b0\.2\.3\b') {
        throw ('Expected repak 0.2.3; got: ' + $versionResult.Text)
    }
    $repakVersion = $versionResult.Text.Trim()

    $footer = Get-PakFooterIndexCheck -Path $resolvedPak
    $footerVersion = $footer.Version
    $indexOffset = $footer.IndexOffset
    $indexSize = $footer.IndexSize
    $footerHash = $footer.FooterHash
    $computedHash = $footer.ComputedHash
    if (!$footer.Match) {
        $footerStatus = 'MISMATCH'
        throw 'Stored footer index SHA-1 does not match computed index SHA-1.'
    }
    if ($footer.Version -ne $expectedFooterVersion -or $footer.FooterHash -ne $expectedFooterHash) {
        throw 'Footer version or index SHA-1 differs from the verified FCB-008 result; stop and reconcile the changed PAK.'
    }
    $footerStatus = 'MATCH'

    $info = Invoke-RepakText -Arguments @('info', $resolvedPak)
    if ($info.ExitCode -ne 0) { throw ('repak info failed: ' + $info.Text) }
    foreach ($line in ($info.Text -split '\r?\n')) {
        if ($line -match '^mount point:\s*(.*)$') { $mountPoint = $Matches[1] }
        elseif ($line -match '^version:\s*(.*)$') { $infoVersion = $Matches[1] }
        elseif ($line -match '^encrypted index:\s*(.*)$') { $encryptedIndex = $Matches[1] }
        elseif ($line -match '^compression:\s*(.*)$') { $compression = $Matches[1] }
    }
    if ($infoVersion -notmatch '(?i)^V?3$') { throw ('Expected PAK V3; got ' + $infoVersion) }
    if ($mountPoint -ne '../../../') { throw ('Unexpected mount point: ' + $mountPoint) }
    if ($encryptedIndex -notmatch '^(?i:false)$') { throw ('Expected unencrypted index; got ' + $encryptedIndex) }
    if ($compression -notmatch '^(?i:None)$') { throw ('Expected no reported compression methods; got ' + $compression) }

    $list = Invoke-RepakText -Arguments @('list', '--strip-prefix', $mountPoint, $resolvedPak)
    $listExitCode = $list.ExitCode
    if ($list.ExitCode -ne 0) { throw ('repak list failed: ' + $list.Text) }
    $listedPaths = @($list.Text -split '\r?\n')
    foreach ($target in $targets) {
        if ($listedPaths -cnotcontains $target.Path) {
            throw ('Required path missing from PAK index: ' + $target.Path)
        }
    }

    $outputRootFull = [System.IO.Path]::GetFullPath($OutputRoot).TrimEnd([char[]]@('\', '/'))
    $clientRootFull = [System.IO.Path]::GetFullPath($clientRootGuess).TrimEnd([char[]]@('\', '/'))
    $clientPrefix = $clientRootFull + [System.IO.Path]::DirectorySeparatorChar
    if (
        $outputRootFull.Equals($clientRootFull, [System.StringComparison]::OrdinalIgnoreCase) -or
        $outputRootFull.StartsWith($clientPrefix, [System.StringComparison]::OrdinalIgnoreCase)
    ) { throw 'OutputRoot must be outside the client tree.' }

    if (!(Test-Path -LiteralPath $outputRootFull)) { New-Item -ItemType Directory -Path $outputRootFull -Force | Out-Null }
    $resolvedOutputRoot = (Resolve-Path -LiteralPath $outputRootFull).Path
    $runDirectory = Join-Path $resolvedOutputRoot ('FCB-009-' + $stamp)
    if (Test-Path -LiteralPath $runDirectory) { throw ('Refusing to reuse existing output directory: ' + $runDirectory) }

    $unpackArgs = New-Object System.Collections.Generic.List[string]
    [void]$unpackArgs.Add('unpack')
    foreach ($target in $targets) {
        [void]$unpackArgs.Add('--include')
        [void]$unpackArgs.Add($target.Path)
    }
    [void]$unpackArgs.Add('--output')
    [void]$unpackArgs.Add($runDirectory)
    [void]$unpackArgs.Add('--quiet')
    [void]$unpackArgs.Add($resolvedPak)

    $unpack = Invoke-RepakText -Arguments $unpackArgs.ToArray()
    $unpackExitCode = $unpack.ExitCode
    if ($unpack.ExitCode -ne 0) { throw ('repak selective unpack failed: ' + $unpack.Text) }

    $resolvedRunDirectory = (Resolve-Path -LiteralPath $runDirectory).Path
    $allFiles = @(Get-ChildItem -LiteralPath $resolvedRunDirectory -File -Recurse)
    if ($allFiles.Count -ne $targets.Count) {
        throw ('Expected exactly ' + $targets.Count + ' extracted files; found ' + $allFiles.Count + '.')
    }

    $results = @()
    foreach ($target in $targets) {
        $file = Join-Path $resolvedRunDirectory ($target.Path.Replace('/', '\'))
        if (!(Test-Path -LiteralPath $file -PathType Leaf)) { throw ('Expected output missing: ' + $target.Path) }
        $item = Get-Item -LiteralPath $file
        if ($item.Length -ne $target.Size) {
            throw ('Size mismatch for ' + $target.Path + ': expected ' + $target.Size + ', got ' + $item.Length)
        }
        $hash = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash
        $results += [PSCustomObject]@{
            Path = $target.Path
            Size = [string]$item.Length
            SHA256 = $hash
        }
    }
    $outputRelative = 'FCB-009-' + $stamp
    $status = 'SUCCESS'
} catch {
    $errorText = $_.Exception.Message
}

if (!(Test-Path -LiteralPath $ReportDirectory)) { New-Item -ItemType Directory -Path $ReportDirectory -Force | Out-Null }
$resolvedReportDirectory = (Resolve-Path -LiteralPath $ReportDirectory).Path
$reportPath = Join-Path $resolvedReportDirectory ('Fortnite-PAK-Dependency-Extraction-FCB-009-' + $stamp + '.md')
$utf8 = New-Object System.Text.UTF8Encoding($false)
$report = New-Object System.Collections.Generic.List[string]
[void]$report.Add('# Fortnite PAK Configuration and Descriptor Extraction — FCB-009')
[void]$report.Add('')
[void]$report.Add(('- Timestamp (local, ISO 8601): ' + $timestamp))
[void]$report.Add(('- Status: ' + $status))
[void]$report.Add('- Target: main Fortnite UE 4.12.0 / CL 2870186 PAK only.')
[void]$report.Add(('- PAK filename: ' + $pakName))
[void]$report.Add(('- PAK size: ' + $pakSize + ' bytes'))
[void]$report.Add(('- repak: ' + $repakVersion))
[void]$report.Add(('- repak.exe SHA-256: ' + $repakExeHash))
[void]$report.Add('')
[void]$report.Add('## Footer and index verification')
[void]$report.Add('')
[void]$report.Add(('- Footer version: ' + $footerVersion))
[void]$report.Add(('- Footer index SHA-1: ' + $footerHash))
[void]$report.Add(('- Computed index SHA-1: ' + $computedHash))
[void]$report.Add(('- Footer/index result: ' + $footerStatus))
[void]$report.Add(('- Index offset: ' + $indexOffset))
[void]$report.Add(('- Index size: ' + $indexSize))
[void]$report.Add('')
[void]$report.Add('## PAK metadata')
[void]$report.Add('')
[void]$report.Add(('- PAK version: ' + $infoVersion))
[void]$report.Add(('- Mount point: ' + $mountPoint))
[void]$report.Add(('- Encrypted index: ' + $encryptedIndex))
[void]$report.Add(('- Reported compression methods: ' + $compression))
[void]$report.Add(('- repak list exit code: ' + $listExitCode))
[void]$report.Add('')
[void]$report.Add('## Extracted files')
[void]$report.Add('')
[void]$report.Add(('- repak unpack exit code: ' + $unpackExitCode))
[void]$report.Add(('- Extracted file count: ' + $allFiles.Count))
[void]$report.Add(('- Output directory (relative): ' + $outputRelative))
foreach ($target in $targets) {
    [void]$report.Add(('- Expected: ' + $target.Path + ' | ' + $target.Size + ' bytes'))
}
foreach ($result in $results) {
    [void]$report.Add(('- Extracted: ' + $result.Path + ' | ' + $result.Size + ' bytes | SHA-256: ' + $result.SHA256))
}
[void]$report.Add('')
[void]$report.Add('## Scope and limitations')
[void]$report.Add('')
[void]$report.Add('- Only the seven explicitly listed paths are included; the output is checked to contain exactly seven files.')
[void]$report.Add('- Expected sizes are cross-checked against the earlier UnrealPak listing.')
[void]$report.Add('- The original PAK is opened read-only; no client files are patched or rewritten.')
[void]$report.Add('- The .umap is extracted as a binary asset for local inspection only; it is not uploaded.')
[void]$report.Add('- Upload only this Markdown report. Do not upload extracted INI, JSON descriptors, map assets, PAKs, or other game payload.')
[void]$report.Add('- Footer/index SHA-1 validates the PAK index only. The recorded SHA-256 values identify the extracted files but are not independent reference hashes.')
if (![string]::IsNullOrWhiteSpace($errorText)) {
    [void]$report.Add('')
    [void]$report.Add('## Error')
    [void]$report.Add('')
    [void]$report.Add($errorText)
}
[System.IO.File]::WriteAllText($reportPath, ($report -join [Environment]::NewLine), $utf8)
$reportHash = (Get-FileHash -LiteralPath $reportPath -Algorithm SHA256).Hash

Write-Host ('FCB-009 status: ' + $status)
Write-Host ('Report: ' + $reportPath)
Write-Host ('Report SHA-256: ' + $reportHash)
if ($status -eq 'SUCCESS') {
    Write-Host ('Extracted directory: ' + $runDirectory)
    Write-Host 'Seven expected files passed exact count and size checks.'
} else {
    throw ('FCB-009 did not pass: ' + $errorText)
}
