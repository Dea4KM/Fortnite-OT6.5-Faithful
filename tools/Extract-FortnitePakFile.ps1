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
$entryPath = 'FortniteGame/Config/DedicatedServerEngine.ini'
$expectedSize = [Int64]317
$expectedPakSize = [Int64]13434345568
$expectedRepakExeHash = 'FCD538E5994B9BB833622D425AE346F4E0692F02D4B0025114A559F9B6286022'
$repakExeHash = ''
$footerStatus = 'Not checked'
$footerVersion = ''
$indexOffset = ''
$indexSize = ''
$footerHash = ''
$computedHash = ''
$repakVersion = ''
$pakSize = ''
$pakName = ''
$infoVersion = ''
$mountPoint = ''
$encryptedIndex = ''
$compression = ''
$listedEntry = $false
$unpackExitCode = 'Not run'
$outputRelative = ''
$extractedSize = ''
$extractedHash = ''
$outputFileCount = ''
$errorText = ''
$status = 'FAILED'
$resolvedRepak = $null
$resolvedPak = $null
$runDirectory = $null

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
        if ($fileLength -lt 44) {
            throw 'PAK is too small to contain a legacy 44-byte footer.'
        }

        $tailLength = if ($fileLength -ge 256) { 256 } else { [int]$fileLength }
        $tailStart = $fileLength - $tailLength
        $stream.Position = $tailStart
        $tail = $reader.ReadBytes($tailLength)

        $candidate = $null
        for ($i = 0; $i -le ($tail.Length - 44); $i++) {
            if (
                $tail[$i] -eq 0xE1 -and
                $tail[$i + 1] -eq 0x12 -and
                $tail[$i + 2] -eq 0x6F -and
                $tail[$i + 3] -eq 0x5A
            ) {
                $candidateVersion = [BitConverter]::ToUInt32($tail, $i + 4)
                $absoluteOffset = $tailStart + $i
                if (
                    $candidateVersion -ge 1 -and
                    $candidateVersion -le 3 -and
                    $absoluteOffset -eq ($fileLength - 44)
                ) {
                    $candidate = [PSCustomObject]@{
                        TailOffset = $i
                        AbsoluteOffset = $absoluteOffset
                        Version = $candidateVersion
                    }
                    break
                }
            }
        }

        if ($null -eq $candidate) {
            throw 'No standard version 1-3 footer was confirmed exactly at end-of-file.'
        }

        $p = [int]$candidate.TailOffset
        $readIndexOffset = [BitConverter]::ToUInt64($tail, $p + 8)
        $readIndexSize = [BitConverter]::ToUInt64($tail, $p + 16)
        $readExpectedHash = ([BitConverter]::ToString($tail, $p + 24, 20)).Replace('-', '').ToLowerInvariant()

        if ($readIndexOffset -gt [UInt64]$candidate.AbsoluteOffset) {
            throw 'PAK index offset is beyond the beginning of the footer.'
        }
        if ($readIndexSize -gt ([UInt64]$candidate.AbsoluteOffset - $readIndexOffset)) {
            throw 'PAK index extends into or beyond the footer.'
        }
        if ($readIndexSize -gt 268435456) {
            throw 'PAK index exceeds the 256 MiB safety limit.'
        }

        $stream.Position = [Int64]$readIndexOffset
        $indexBytes = $reader.ReadBytes([Int32]$readIndexSize)
        if ([UInt64]$indexBytes.Length -ne $readIndexSize) {
            throw 'PAK index read was truncated.'
        }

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
        if ($reader) {
            $reader.Dispose()
        } elseif ($stream) {
            $stream.Dispose()
        }
    }
}

try {
    $resolvedRepak = (Resolve-Path -LiteralPath $RepakPath -ErrorAction Stop).Path
    $resolvedPak = (Resolve-Path -LiteralPath $PakPath -ErrorAction Stop).Path

    if (!(Test-Path -LiteralPath $resolvedRepak -PathType Leaf)) {
        throw 'RepakPath must point to an existing file.'
    }
    if ([System.IO.Path]::GetFileName($resolvedRepak) -ine 'repak.exe') {
        throw 'RepakPath must point to repak.exe.'
    }
    $repakExeHash = (Get-FileHash -LiteralPath $resolvedRepak -Algorithm SHA256).Hash.ToUpperInvariant()
    if ($repakExeHash -ne $expectedRepakExeHash) {
        throw ('repak.exe SHA-256 mismatch. Expected the previously verified v0.2.3 binary: ' + $expectedRepakExeHash)
    }
    if (!(Test-Path -LiteralPath $resolvedPak -PathType Leaf)) {
        throw 'PakPath must point to an existing file.'
    }
    if ([System.IO.Path]::GetExtension($resolvedPak) -ine '.pak') {
        throw 'PakPath must point to a .pak file.'
    }

    $pakItem = Get-Item -LiteralPath $resolvedPak
    $pakSize = [string]$pakItem.Length
    $pakName = [System.IO.Path]::GetFileName($resolvedPak)
    if ($pakName -ine 'FortniteGame-WindowsClient.pak') {
        throw ('Unexpected PAK filename: ' + $pakName)
    }
    if ($pakItem.Length -ne $expectedPakSize) {
        throw ('Expected the main CL2870186 PAK size of ' + $expectedPakSize + ' bytes; found ' + $pakItem.Length + '. This may be the nested CL3240987 PAK or a changed file.')
    }

    $pakDirectory = Split-Path -Parent $resolvedPak
    $contentDirectory = Split-Path -Parent $pakDirectory
    $gameDirectory = Split-Path -Parent $contentDirectory
    if (
        [System.IO.Path]::GetFileName($pakDirectory) -ine 'Paks' -or
        [System.IO.Path]::GetFileName($contentDirectory) -ine 'Content' -or
        [System.IO.Path]::GetFileName($gameDirectory) -ine 'FortniteGame'
    ) {
        throw 'PAK is not in the expected FortniteGame/Content/Paks directory structure.'
    }
    $clientRootGuess = Split-Path -Parent $gameDirectory

    $versionResult = Invoke-RepakText -Arguments @('--version')
    if ($versionResult.ExitCode -ne 0) {
        throw ('repak --version failed: ' + $versionResult.Text)
    }
    $repakVersion = $versionResult.Text.Trim()
    if ($repakVersion -notmatch '(?i)\b0\.2\.3\b') {
        throw ('Expected repak 0.2.3, but found: ' + $repakVersion)
    }

    $footer = Get-PakFooterIndexCheck -Path $resolvedPak
    $footerVersion = $footer.Version
    $indexOffset = $footer.IndexOffset
    $indexSize = $footer.IndexSize
    $footerHash = $footer.FooterHash
    $computedHash = $footer.ComputedHash
    if (!$footer.Match) {
        $footerStatus = 'MISMATCH'
        throw 'PAK footer index SHA-1 did not match the computed index SHA-1.'
    }
    $footerStatus = 'MATCH'

    $infoResult = Invoke-RepakText -Arguments @('info', $resolvedPak)
    if ($infoResult.ExitCode -ne 0) {
        throw ('repak info failed: ' + $infoResult.Text)
    }

    foreach ($line in ($infoResult.Text -split '\r?\n')) {
        if ($line -match '^mount point:\s*(.*)$') { $mountPoint = $Matches[1] }
        elseif ($line -match '^version:\s*(.*)$') { $infoVersion = $Matches[1] }
        elseif ($line -match '^encrypted index:\s*(.*)$') { $encryptedIndex = $Matches[1] }
        elseif ($line -match '^compression:\s*(.*)$') { $compression = $Matches[1] }
    }

    if ($infoVersion -notmatch '(?i)^V?3$') {
        throw ('Expected PAK version V3, but repak reported: ' + $infoVersion)
    }
    if ($mountPoint -ne '../../../') {
        throw ('Unexpected PAK mount point: ' + $mountPoint)
    }
    if ($encryptedIndex -notmatch '^(?i:false)$') {
        throw ('Expected an unencrypted PAK index, but repak reported: ' + $encryptedIndex)
    }
    if ($compression -notmatch '^(?i:None)$') {
        throw ('Expected no reported compression methods, but repak reported: ' + $compression)
    }

    $listResult = Invoke-RepakText -Arguments @('list', '--strip-prefix', $mountPoint, $resolvedPak)
    if ($listResult.ExitCode -ne 0) {
        throw ('repak list failed: ' + $listResult.Text)
    }
    $listedEntry = (@($listResult.Text -split '\r?\n') -ccontains $entryPath)
    if (!$listedEntry) {
        throw ('Required entry was not present in the PAK index: ' + $entryPath)
    }

    $outputRootFull = [System.IO.Path]::GetFullPath($OutputRoot).TrimEnd([char[]]@('\', '/'))
    $clientRootFull = [System.IO.Path]::GetFullPath($clientRootGuess).TrimEnd([char[]]@('\', '/'))
    $clientRootPrefix = $clientRootFull + [System.IO.Path]::DirectorySeparatorChar
    if (
        $outputRootFull.Equals($clientRootFull, [System.StringComparison]::OrdinalIgnoreCase) -or
        $outputRootFull.StartsWith($clientRootPrefix, [System.StringComparison]::OrdinalIgnoreCase)
    ) {
        throw 'OutputRoot must be outside the Fortnite client directory. Use the default Documents workbench location.'
    }
    if (!(Test-Path -LiteralPath $outputRootFull)) {
        New-Item -ItemType Directory -Path $outputRootFull -Force | Out-Null
    }
    $resolvedOutputRoot = (Resolve-Path -LiteralPath $outputRootFull -ErrorAction Stop).Path
    $runDirectory = Join-Path $resolvedOutputRoot ('FCB-008-' + $stamp)
    if (Test-Path -LiteralPath $runDirectory) {
        throw ('Output directory already exists; refusing to reuse or overwrite it: FCB-008-' + $stamp)
    }

    $unpackResult = Invoke-RepakText -Arguments @(
        'unpack',
        '--include', $entryPath,
        '--output', $runDirectory,
        '--quiet',
        $resolvedPak
    )
    $unpackExitCode = $unpackResult.ExitCode
    if ($unpackResult.ExitCode -ne 0) {
        throw ('repak selective unpack failed: ' + $unpackResult.Text)
    }

    $expectedOutputFile = Join-Path $runDirectory ($entryPath.Replace('/', '\'))
    if (!(Test-Path -LiteralPath $expectedOutputFile -PathType Leaf)) {
        throw 'repak returned exit code 0, but the expected extracted file was not created.'
    }

    $allFiles = @(Get-ChildItem -LiteralPath $runDirectory -File -Recurse)
    $outputFileCount = [string]$allFiles.Count
    if ($allFiles.Count -ne 1) {
        throw ('Expected exactly one extracted file, but found ' + $allFiles.Count + '.')
    }

    $extractedItem = Get-Item -LiteralPath $expectedOutputFile
    $extractedSize = [string]$extractedItem.Length
    $extractedHash = (Get-FileHash -LiteralPath $expectedOutputFile -Algorithm SHA256).Hash

    if ($extractedItem.Length -ne $expectedSize) {
        throw ('Extracted file size mismatch: expected ' + $expectedSize + ', found ' + $extractedItem.Length + '.')
    }

    $outputRelative = 'FCB-008-' + $stamp + '/' + $entryPath
    $status = 'SUCCESS'
} catch {
    $errorText = $_.Exception.Message
}

if (!(Test-Path -LiteralPath $ReportDirectory)) {
    New-Item -ItemType Directory -Path $ReportDirectory -Force | Out-Null
}
$resolvedReportDirectory = (Resolve-Path -LiteralPath $ReportDirectory -ErrorAction Stop).Path
$reportPath = Join-Path $resolvedReportDirectory ('Fortnite-PAK-Selective-Extraction-FCB-008-' + $stamp + '.md')
$utf8 = New-Object System.Text.UTF8Encoding($false)

$report = New-Object System.Collections.Generic.List[string]
[void]$report.Add('# Fortnite PAK Selective Extraction — FCB-008')
[void]$report.Add('')
[void]$report.Add(('- Timestamp (local, ISO 8601): ' + $timestamp))
[void]$report.Add(('- Status: ' + $status))
[void]$report.Add('- Target: main Fortnite UE 4.12.0 / CL 2870186 PAK only.')
[void]$report.Add(('- PAK filename: ' + $pakName))
[void]$report.Add(('- PAK size: ' + $pakSize + ' bytes'))
[void]$report.Add(('- Required main-client PAK size: ' + $expectedPakSize + ' bytes'))
[void]$report.Add(('- repak: ' + $repakVersion))
[void]$report.Add(('- repak.exe SHA-256: ' + $repakExeHash))
[void]$report.Add(('- Expected repak.exe SHA-256: ' + $expectedRepakExeHash))
[void]$report.Add('')
[void]$report.Add('## Footer and index preflight')
[void]$report.Add('')
[void]$report.Add(('- Footer version: ' + $footerVersion))
[void]$report.Add(('- Footer index SHA-1 status: ' + $footerStatus))
[void]$report.Add(('- Index offset: ' + $indexOffset))
[void]$report.Add(('- Index size: ' + $indexSize))
[void]$report.Add(('- Stored index SHA-1: ' + $footerHash))
[void]$report.Add(('- Computed index SHA-1: ' + $computedHash))
[void]$report.Add('')
[void]$report.Add('## repak metadata')
[void]$report.Add('')
[void]$report.Add(('- PAK version: ' + $infoVersion))
[void]$report.Add(('- Mount point: ' + $mountPoint))
[void]$report.Add(('- Encrypted index: ' + $encryptedIndex))
[void]$report.Add(('- Reported compression methods: ' + $compression))
[void]$report.Add(('- Required entry listed: ' + $listedEntry))
[void]$report.Add('')
[void]$report.Add('## Extraction')
[void]$report.Add('')
[void]$report.Add(('- Requested entry: ' + $entryPath))
[void]$report.Add(('- Expected uncompressed size from the earlier UnrealPak listing: ' + $expectedSize + ' bytes'))
[void]$report.Add(('- repak unpack exit code: ' + $unpackExitCode))
[void]$report.Add(('- Extracted output path (relative): ' + $outputRelative))
[void]$report.Add(('- Extracted file count: ' + $outputFileCount))
[void]$report.Add(('- Extracted file size: ' + $extractedSize + ' bytes'))
[void]$report.Add(('- Extracted file SHA-256: ' + $extractedHash))
[void]$report.Add('')
[void]$report.Add('## Scope and limitations')
[void]$report.Add('')
[void]$report.Add('- The script verifies the legacy PAK footer and index SHA-1 before extraction.')
[void]$report.Add('- It requires repak 0.2.3, PAK V3, mount point ../../../, an unencrypted index, and no reported compression methods.')
[void]$report.Add('- It uses repak unpack with one exact --include path and a new, non-existing output directory.')
[void]$report.Add('- It refuses to overwrite an existing FCB-008 output directory and checks that exactly one file was extracted.')
[void]$report.Add('- The original PAK is opened by readers only; the script does not patch or rewrite the client.')
[void]$report.Add('- The extracted game configuration file is local research material. Upload only this Markdown report, not the extracted INI.')
[void]$report.Add('- The footer SHA-1 validates the PAK index only. It does not validate every PAK payload.')
if (![string]::IsNullOrWhiteSpace($errorText)) {
    [void]$report.Add('')
    [void]$report.Add('## Error')
    [void]$report.Add('')
    [void]$report.Add($errorText)
}
[System.IO.File]::WriteAllText($reportPath, ($report -join [Environment]::NewLine), $utf8)
$reportHash = (Get-FileHash -LiteralPath $reportPath -Algorithm SHA256).Hash

Write-Host ('FCB-008 status: ' + $status)
Write-Host ('Report: ' + $reportPath)
Write-Host ('Report SHA-256: ' + $reportHash)
if ($status -eq 'SUCCESS') {
    Write-Host ('Extracted file: ' + $outputRelative)
    Write-Host ('Extracted size: ' + $extractedSize + ' bytes')
    Write-Host ('Extracted SHA-256: ' + $extractedHash)
} else {
    throw ('FCB-008 did not pass: ' + $errorText)
}
