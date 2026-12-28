param(
    [Parameter(Mandatory = $true)]
    [string]$RepakPath,
    [Parameter(Mandatory = $true)]
    [string]$PakPath,
    [string]$ClientRoot = '',
    [string]$OutputDirectory = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Fortnite-Research-Reports')
)

$ErrorActionPreference = 'Stop'
$resolvedRepak = (Resolve-Path -LiteralPath $RepakPath -ErrorAction Stop).Path
$resolvedPak = (Resolve-Path -LiteralPath $PakPath -ErrorAction Stop).Path
if (!(Test-Path -LiteralPath $resolvedRepak -PathType Leaf)) { throw 'RepakPath must point to an existing file.' }
if (!(Test-Path -LiteralPath $resolvedPak -PathType Leaf)) { throw 'PakPath must point to an existing file.' }
if ([System.IO.Path]::GetFileName($resolvedRepak) -ine 'repak.exe') { throw 'RepakPath must point to repak.exe.' }
if ([System.IO.Path]::GetExtension($resolvedPak) -ine '.pak') { throw 'PakPath must point to a .pak file.' }

$resolvedClientRoot = $null
if (![string]::IsNullOrWhiteSpace($ClientRoot)) {
    $resolvedClientRoot = (Resolve-Path -LiteralPath $ClientRoot -ErrorAction Stop).Path.TrimEnd('\')
}
if (!(Test-Path -LiteralPath $OutputDirectory)) {
    New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
}
$resolvedOutput = (Resolve-Path -LiteralPath $OutputDirectory -ErrorAction Stop).Path

function Get-RelativeOrLeaf([string]$Path) {
    if ($resolvedClientRoot) {
        $prefix = $resolvedClientRoot.TrimEnd('\') + '\'
        if ($Path.StartsWith($prefix, [System.StringComparison]::OrdinalIgnoreCase)) {
            return $Path.Substring($prefix.Length)
        }
    }
    return [System.IO.Path]::GetFileName($Path)
}

function Invoke-RepakText([string[]]$Arguments) {
    $output = @(& $resolvedRepak @Arguments 2>&1)
    $code = $LASTEXITCODE
    $text = ($output | ForEach-Object { [string]$_ }) -join [Environment]::NewLine
    return [PSCustomObject]@{ ExitCode = $code; Text = $text }
}

$timestamp = [DateTimeOffset]::Now.ToString('o')
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$baseName = "Fortnite-PAK-Reader-Test-$stamp"
$reportPath = Join-Path $resolvedOutput ($baseName + '.md')
$rawPath = Join-Path $resolvedOutput ($baseName + '-full-list.txt')
$utf8 = New-Object System.Text.UTF8Encoding($false)
$pakFile = Get-Item -LiteralPath $resolvedPak
$repakFile = Get-Item -LiteralPath $resolvedRepak
$repakHash = (Get-FileHash -LiteralPath $resolvedRepak -Algorithm SHA256).Hash

# Independently inspect the legacy 44-byte Unreal PAK footer used by format versions 1-3.
$footerStatus = 'Not verified'
$footerDetails = @()
$stream = $null
$reader = $null
try {
    $stream = [System.IO.File]::Open($resolvedPak, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::Read)
    $reader = New-Object System.IO.BinaryReader($stream)
    $fileLength = $stream.Length
    $tailLength = if ($fileLength -ge 256) { 256 } else { [int]$fileLength }
    $tailStart = $fileLength - $tailLength
    $stream.Position = $tailStart
    $tail = $reader.ReadBytes($tailLength)
    $magicMatches = @()
    for ($i = 0; $i -le ($tail.Length - 4); $i++) {
        if ($tail[$i] -eq 0xE1 -and $tail[$i + 1] -eq 0x12 -and $tail[$i + 2] -eq 0x6F -and $tail[$i + 3] -eq 0x5A) {
            $magicMatches += $i
        }
    }
    $footerDetails += ('Magic occurrences in final 256 bytes: ' + $magicMatches.Count)
    $candidate = $null
    foreach ($matchOffset in $magicMatches) {
        if ($matchOffset -le ($tail.Length - 44)) {
            $candidateVersion = [BitConverter]::ToUInt32($tail, $matchOffset + 4)
            $candidateAbsolute = $tailStart + $matchOffset
            if ($candidateVersion -ge 1 -and $candidateVersion -le 3 -and $candidateAbsolute -eq ($fileLength - 44)) {
                $candidate = [PSCustomObject]@{ TailOffset = $matchOffset; AbsoluteOffset = $candidateAbsolute; Version = $candidateVersion }
                break
            }
        }
    }

    if ($null -eq $candidate) {
        $footerStatus = 'No standard version 1-3 footer confirmed at file end'
        if ($magicMatches.Count -gt 0) {
            $footerDetails += ('Magic absolute offsets: ' + (($magicMatches | ForEach-Object { $tailStart + $_ }) -join ', '))
        }
    } else {
        $p = [int]$candidate.TailOffset
        $indexOffset = [BitConverter]::ToUInt64($tail, $p + 8)
        $indexSize = [BitConverter]::ToUInt64($tail, $p + 16)
        $expectedHash = ([BitConverter]::ToString($tail, $p + 24, 20)).Replace('-', '').ToLowerInvariant()
        $footerDetails += ('Footer version: ' + $candidate.Version)
        $footerDetails += ('Footer magic absolute offset: ' + $candidate.AbsoluteOffset)
        $footerDetails += ('Index offset: ' + $indexOffset)
        $footerDetails += ('Index size: ' + $indexSize)
        $footerDetails += ('Footer index SHA-1: ' + $expectedHash)

        $indexEnd = [UInt64]$indexOffset + [UInt64]$indexSize
        if ($indexOffset -gt [UInt64]$fileLength -or $indexEnd -gt [UInt64]$candidate.AbsoluteOffset -or $indexSize -gt 268435456) {
            $footerStatus = 'Footer found, but index bounds or size failed the safety check'
        } else {
            $stream.Position = [Int64]$indexOffset
            $indexBytes = $reader.ReadBytes([Int32]$indexSize)
            if ([UInt64]$indexBytes.Length -ne [UInt64]$indexSize) {
                $footerStatus = 'Footer found, but index read was truncated'
            } else {
                $sha1 = [System.Security.Cryptography.SHA1]::Create()
                try {
                    $actualHash = ([BitConverter]::ToString($sha1.ComputeHash($indexBytes))).Replace('-', '').ToLowerInvariant()
                } finally {
                    $sha1.Dispose()
                }
                $footerDetails += ('Computed index SHA-1: ' + $actualHash)
                if ($actualHash -eq $expectedHash) {
                    $footerStatus = 'Footer version 1-3 confirmed; index SHA-1 MATCH'
                } else {
                    $footerStatus = 'Footer version 1-3 found; index SHA-1 MISMATCH'
                }
            }
        }
    }
} catch {
    $footerStatus = 'Footer inspection error: ' + $_.Exception.Message
} finally {
    if ($reader) { $reader.Dispose() }
    elseif ($stream) { $stream.Dispose() }
}

# repak info reads the footer and index; it does not extract or modify PAK content.
$versionResult = Invoke-RepakText -Arguments @('--version')
$infoResult = Invoke-RepakText -Arguments @('info', $resolvedPak)
$infoLines = @($infoResult.Text -split '\r?\n')
$mountPoint = ''
$versionLabel = ''
$compression = ''
$encryptedIndex = ''
$entryCount = ''
foreach ($line in $infoLines) {
    if ($line -match '^mount point:\s*(.*)$') { $mountPoint = $Matches[1] }
    elseif ($line -match '^version:\s*(.*)$') { $versionLabel = $Matches[1] }
    elseif ($line -match '^compression:\s*(.*)$') { $compression = $Matches[1] }
    elseif ($line -match '^encrypted index:\s*(.*)$') { $encryptedIndex = $Matches[1] }
    elseif ($line -match '^(\d+)\s+file entries$') { $entryCount = $Matches[1] }
}

$listResult = [PSCustomObject]@{ ExitCode = 'Skipped'; Text = 'Skipped because repak info did not return exit code 0 or a mount point.' }
if ($infoResult.ExitCode -eq 0 -and ![string]::IsNullOrWhiteSpace($mountPoint)) {
    $listResult = Invoke-RepakText -Arguments @('list', '--strip-prefix', $mountPoint, $resolvedPak)
}

$listText = $listResult.Text
[System.IO.File]::WriteAllText($rawPath, $listText, $utf8)
$rawHash = (Get-FileHash -LiteralPath $rawPath -Algorithm SHA256).Hash
$listLines = @($listText -split '\r?\n' | Where-Object { ![string]::IsNullOrWhiteSpace($_) -and $_ -notmatch '^(Error:|warning:|error:)' })
$listedCount = $listLines.Count
$selected = @($listLines | Where-Object {
    $_ -match '(?i)(^|/)FortniteGame/Config/(DedicatedServerEngine|DefaultEngine|DefaultGame|DefaultGameUserSettings|DefaultInput|DefaultScalability|DefaultDeviceProfiles)\.ini$' -or
    $_ -match '(?i)(^|/)FortniteGame/Config/Fortnite/AssetMigrations\.ini$' -or
    $_ -match '(?i)(^|/)FortniteGame/Config/LocGatherConfig\.ini$' -or
    $_ -match '(?i)(^|/)FortniteGame/FortniteGame\.uproject$' -or
    $_ -match '(?i)(^|/)FortniteGame/Plugins/(OnlineGameplayFramework/OnlineGameplayFramework|Social/Social)\.uplugin$'
})

$report = New-Object System.Collections.Generic.List[string]
[void]$report.Add('# Fortnite PAK Reader Compatibility Test')
[void]$report.Add('')
[void]$report.Add(('- Scan timestamp (local, ISO 8601): ' + $timestamp))
[void]$report.Add(('- PowerShell version: ' + $PSVersionTable.PSVersion.ToString()))
[void]$report.Add('- Operation: read-only PAK footer/index inspection and repak info/list.')
[void]$report.Add('- No extraction, rewrite, patch, or content modification was performed.')
[void]$report.Add('')
[void]$report.Add('## 1. Input metadata')
[void]$report.Add('')
[void]$report.Add(('- repak executable: ' + [System.IO.Path]::GetFileName($resolvedRepak)))
[void]$report.Add(('- repak size: ' + $repakFile.Length + ' bytes'))
[void]$report.Add(('- repak SHA-256: ' + $repakHash))
[void]$report.Add(('- repak version probe exit code: ' + $versionResult.ExitCode))
[void]$report.Add(('- repak version output: ' + ($versionResult.Text -replace '\r?\n', ' ')))
[void]$report.Add(('- PAK file: ' + (Get-RelativeOrLeaf $resolvedPak)))
[void]$report.Add(('- PAK size: ' + $pakFile.Length + ' bytes'))
[void]$report.Add('')
[void]$report.Add('## 2. Footer inspection')
[void]$report.Add('')
[void]$report.Add(('- Result: ' + $footerStatus))
foreach ($line in $footerDetails) { [void]$report.Add(('- ' + $line)) }
[void]$report.Add('')
[void]$report.Add('## 3. repak info')
[void]$report.Add('')
[void]$report.Add(('- Exit code: ' + $infoResult.ExitCode))
[void]$report.Add(('- Parsed PAK version: ' + $versionLabel))
[void]$report.Add(('- Mount point: ' + $mountPoint))
[void]$report.Add(('- Encrypted index: ' + $encryptedIndex))
[void]$report.Add(('- Used compression methods: ' + $compression))
[void]$report.Add(('- Reported file entries: ' + $entryCount))
[void]$report.Add('')
[void]$report.Add('~~~text')
foreach ($line in $infoLines) { [void]$report.Add($line) }
[void]$report.Add('~~~')
[void]$report.Add('')
[void]$report.Add('## 4. repak list')
[void]$report.Add('')
[void]$report.Add(('- Exit code: ' + $listResult.ExitCode))
[void]$report.Add(('- Non-empty listed lines: ' + $listedCount))
[void]$report.Add(('- Selected configuration/descriptor paths found: ' + $selected.Count))
foreach ($line in $selected) { [void]$report.Add(('- ' + $line)) }
[void]$report.Add('')
[void]$report.Add(('- Full list output: ' + [System.IO.Path]::GetFileName($rawPath)))
[void]$report.Add(('- Full list size: ' + (Get-Item -LiteralPath $rawPath).Length + ' bytes'))
[void]$report.Add(('- Full list SHA-256: ' + $rawHash))
[void]$report.Add('')
[void]$report.Add('## 5. Interpretation limits')
[void]$report.Add('')
[void]$report.Add('- This test reads only the PAK footer and index. No file payload was decompressed or extracted.')
[void]$report.Add('- A successful repak info/list result does not prove that every payload can be decompressed.')
[void]$report.Add('- The footer SHA-1 check applies to the index bytes only. It is not a full PAK or payload integrity check.')
[void]$report.Add('- Used compression methods are reported by the reader; payload extraction is a separate test.')
[void]$report.Add('- Absolute local paths were omitted from the report and list output.')
[void]$report.Add('')

[System.IO.File]::WriteAllText($reportPath, ($report -join [Environment]::NewLine), $utf8)
$reportHash = (Get-FileHash -LiteralPath $reportPath -Algorithm SHA256).Hash

Write-Host 'PAK reader compatibility test completed.'
Write-Host ('Report: ' + $reportPath)
Write-Host ('Report SHA256: ' + $reportHash)
Write-Host ('Full list: ' + $rawPath)
Write-Host ('Full list SHA256: ' + $rawHash)
Write-Host ('Footer: ' + $footerStatus)
Write-Host ('repak info exit code: ' + $infoResult.ExitCode)
Write-Host ('repak list exit code: ' + $listResult.ExitCode)
Write-Host ('Listed entries: ' + $listedCount)
Write-Host 'The PAK was opened read-only; no extraction or modification was performed.'
