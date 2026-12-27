param(
    [Parameter(Mandatory = $true)]
    [string]$UnrealPakPath,

    [Parameter(Mandatory = $true)]
    [string]$PakPath,

    [string]$ClientRoot = '',

    [string]$OutputDirectory = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Fortnite-Research-Reports'),

    [int]$TimeoutMinutes = 30
)

$ErrorActionPreference = 'Stop'

$resolvedPakTool = (Resolve-Path -LiteralPath $UnrealPakPath -ErrorAction Stop).Path
$resolvedPak = (Resolve-Path -LiteralPath $PakPath -ErrorAction Stop).Path

if (!(Test-Path -LiteralPath $resolvedPakTool -PathType Leaf)) {
    throw 'UnrealPakPath must point to an existing file.'
}
if (!(Test-Path -LiteralPath $resolvedPak -PathType Leaf)) {
    throw 'PakPath must point to an existing file.'
}
if ([System.IO.Path]::GetExtension($resolvedPakTool) -ine '.exe') {
    throw 'UnrealPakPath must point to an .exe file.'
}
if ([System.IO.Path]::GetExtension($resolvedPak) -ine '.pak') {
    throw 'PakPath must point to a .pak file.'
}
if ($TimeoutMinutes -lt 1 -or $TimeoutMinutes -gt 120) {
    throw 'TimeoutMinutes must be between 1 and 120.'
}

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

function Get-EngineBuildDescriptor([string]$Path) {
    $dir = [System.IO.DirectoryInfo](Split-Path -Parent $Path)
    while ($null -ne $dir) {
        if ($dir.Name -ieq 'Engine') {
            $candidate = Join-Path $dir.FullName 'Build\Build.version'
            if (Test-Path -LiteralPath $candidate) { return $candidate }
        }
        $dir = $dir.Parent
    }
    return $null
}

$toolFile = Get-Item -LiteralPath $resolvedPakTool
$pakFile = Get-Item -LiteralPath $resolvedPak
$toolVersion = [System.Diagnostics.FileVersionInfo]::GetVersionInfo($resolvedPakTool)
$toolMachine = 'Unknown'
$toolStream = $null
$toolReader = $null
try {
    $toolStream = [System.IO.File]::Open($resolvedPakTool, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
    $toolReader = New-Object System.IO.BinaryReader($toolStream)
    if ($toolStream.Length -ge 64) {
        $toolStream.Position = 0x3C
        $peOffset = $toolReader.ReadInt32()
        if ($peOffset -ge 0 -and $peOffset -le ($toolStream.Length - 6)) {
            $toolStream.Position = $peOffset
            if ($toolReader.ReadUInt32() -eq 0x00004550) {
                $machine = $toolReader.ReadUInt16()
                switch ($machine) {
                    0x014c { $toolMachine = 'x86 (0x014C)' }
                    0x8664 { $toolMachine = 'x64 (0x8664)' }
                    0xAA64 { $toolMachine = 'ARM64 (0xAA64)' }
                    default { $toolMachine = ('Unknown (0x{0:X4})' -f $machine) }
                }
            }
        }
    }
} catch {
    $toolMachine = ('Read error: ' + $_.Exception.Message)
} finally {
    if ($toolReader) { $toolReader.Dispose() }
    elseif ($toolStream) { $toolStream.Dispose() }
}

$toolBuild = $null
$toolBuildPath = Get-EngineBuildDescriptor -Path $resolvedPakTool
if ($toolBuildPath) {
    try { $toolBuild = Get-Content -LiteralPath $toolBuildPath -Raw | ConvertFrom-Json } catch {}
}

$timestamp = [DateTimeOffset]::Now.ToString('o')
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$baseName = "Fortnite-PAK-Listing-$stamp"
$reportPath = Join-Path $resolvedOutput ($baseName + '.md')
$rawPath = Join-Path $resolvedOutput ($baseName + '-full-output.txt')

$process = New-Object System.Diagnostics.Process
$startInfo = New-Object System.Diagnostics.ProcessStartInfo
$startInfo.FileName = $resolvedPakTool
$startInfo.Arguments = '"' + $resolvedPak + '" -List'
$startInfo.WorkingDirectory = Split-Path -Parent $resolvedPakTool
$startInfo.UseShellExecute = $false
$startInfo.CreateNoWindow = $true
$startInfo.RedirectStandardOutput = $true
$startInfo.RedirectStandardError = $true
$process.StartInfo = $startInfo

$runStatus = 'Not started'
$exitCode = ''
$combined = ''
$timedOut = $false

try {
    [void]$process.Start()
    $runStatus = 'Started'
    $stdoutTask = $process.StandardOutput.ReadToEndAsync()
    $stderrTask = $process.StandardError.ReadToEndAsync()
    $finished = $process.WaitForExit($TimeoutMinutes * 60 * 1000)
    if (!$finished) {
        $timedOut = $true
        $runStatus = 'Timed out; process was stopped'
        try { $process.Kill() } catch {}
        try { $process.WaitForExit() } catch {}
    } else {
        $runStatus = 'Completed'
        $exitCode = $process.ExitCode
    }
    $stdout = $stdoutTask.Result
    $stderr = $stderrTask.Result
    $combined = $stdout
    if (![string]::IsNullOrWhiteSpace($stderr)) {
        $combined += [Environment]::NewLine + '--- STDERR ---' + [Environment]::NewLine + $stderr
    }
} catch {
    $runStatus = 'Failed to start'
    $combined = $_.Exception.Message
} finally {
    $process.Dispose()
}

# Avoid embedding absolute local paths in the archived output.
if ($combined) {
    $combined = $combined.Replace($resolvedPakTool, '[UNREALPAK_EXECUTABLE]')
    $combined = $combined.Replace($resolvedPak, '[PAK_FILE]')
    if ($resolvedClientRoot) {
        $combined = $combined.Replace($resolvedClientRoot, '[CLIENT_ROOT]')
    }
}

$utf8 = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($rawPath, $combined, $utf8)
$rawHash = (Get-FileHash -LiteralPath $rawPath -Algorithm SHA256).Hash

$entryMatches = [regex]::Matches($combined, '(?im)LogPakFile:.*?Display:.*?"([^"\r\n]+)"\s+offset:')
$iniEntries = @()
foreach ($match in $entryMatches) {
    $entryPath = $match.Groups[1].Value
    if ($entryPath -match '(?i)\.ini$') {
        $iniEntries += $entryPath
    }
}
$mountMatches = [regex]::Matches($combined, '(?im)Mount point:\s*(.+)')
$errorLines = @($combined -split '\r?\n' | Where-Object { $_ -match '(?i)^\s*(?:Log[^:]+:\s*)?(?:Error|Warning|Fatal)\s*:' })
$elapsedExit = if ($timedOut) { 'Timeout' } else { $exitCode }

$report = New-Object System.Collections.Generic.List[string]
[void]$report.Add('# Fortnite Game PAK Listing Test')
[void]$report.Add('')
[void]$report.Add(('- Scan timestamp (local, ISO 8601): ' + $timestamp))
[void]$report.Add(('- PowerShell version: ' + $PSVersionTable.PSVersion.ToString()))
[void]$report.Add('- Operation: read-only UnrealPak PAK listing using PakFile -List.')
[void]$report.Add('- No extraction, rewrite, patch, or content modification was requested.')
[void]$report.Add('')
[void]$report.Add('## 1. Input metadata')
[void]$report.Add('')
[void]$report.Add(('- UnrealPak file: ' + (Get-RelativeOrLeaf $resolvedPakTool)))
[void]$report.Add(('- UnrealPak size: ' + $toolFile.Length + ' bytes'))
[void]$report.Add(('- UnrealPak PE architecture: ' + $toolMachine))
[void]$report.Add(('- UnrealPak file version: ' + $toolVersion.FileVersion))
[void]$report.Add(('- UnrealPak product version: ' + $toolVersion.ProductVersion))
if ($toolBuild) {
    [void]$report.Add(('- Associated Engine build: ' + $toolBuild.MajorVersion + '.' + $toolBuild.MinorVersion + '.' + $toolBuild.PatchVersion))
    [void]$report.Add(('- Associated Engine changelist: ' + $toolBuild.Changelist))
    [void]$report.Add(('- Associated Engine branch: ' + $toolBuild.BranchName))
    [void]$report.Add(('- Associated Build.version SHA-256: ' + (Get-FileHash -LiteralPath $toolBuildPath -Algorithm SHA256).Hash))
} else {
    [void]$report.Add('- Associated Engine Build.version: not found or not parsed')
}
[void]$report.Add(('- UnrealPak executable SHA-256: ' + (Get-FileHash -LiteralPath $resolvedPakTool -Algorithm SHA256).Hash))
[void]$report.Add('')
[void]$report.Add(('- PAK file: ' + (Get-RelativeOrLeaf $resolvedPak)))
[void]$report.Add(('- PAK size: ' + $pakFile.Length + ' bytes'))
[void]$report.Add('- PAK SHA-256: not calculated by this operation')
[void]$report.Add('')
[void]$report.Add('## 2. Listing execution')
[void]$report.Add('')
[void]$report.Add(('- Status: ' + $runStatus))
[void]$report.Add(('- Exit code: ' + $elapsedExit))
[void]$report.Add(('- Timeout configured: ' + $TimeoutMinutes + ' minutes'))
[void]$report.Add(('- Parsed asset-entry lines: ' + $entryMatches.Count))
[void]$report.Add(('- Parsed INI entries: ' + $iniEntries.Count))
[void]$report.Add(('- Mount-point lines: ' + $mountMatches.Count))
[void]$report.Add('')
if ($mountMatches.Count -gt 0) {
    [void]$report.Add('### Mount points')
    [void]$report.Add('')
    foreach ($match in $mountMatches) {
        [void]$report.Add(('- ' + $match.Groups[1].Value.Trim()))
    }
    [void]$report.Add('')
}
[void]$report.Add('### Packaged INI candidates')
[void]$report.Add('')
if ($iniEntries.Count -eq 0) {
    [void]$report.Add('No .ini entry lines were parsed from the UnrealPak output. Review the full output file and the raw tool messages.')
} else {
    foreach ($entry in ($iniEntries | Sort-Object -Unique)) {
        [void]$report.Add(('- ' + $entry))
    }
}
[void]$report.Add('')
[void]$report.Add('### Log diagnostic severity lines')
[void]$report.Add('')
if ($errorLines.Count -eq 0) {
    [void]$report.Add('No Log Error/Warning/Fatal severity lines were found.')
} else {
    foreach ($line in ($errorLines | Select-Object -First 100)) {
        [void]$report.Add(('- ' + ($line -replace [char]96, '')))
    }
    if ($errorLines.Count -gt 100) {
        [void]$report.Add(('- Additional matching lines omitted from this summary: ' + ($errorLines.Count - 100)))
    }
}
[void]$report.Add('')
[void]$report.Add('## 3. Full tool output')
[void]$report.Add('')
[void]$report.Add(('- Full captured output: ' + [System.IO.Path]::GetFileName($rawPath)))
[void]$report.Add(('- Full output size: ' + (Get-Item -LiteralPath $rawPath).Length + ' bytes'))
[void]$report.Add(('- Full output SHA-256: ' + $rawHash))
[void]$report.Add('')
[void]$report.Add('## 4. Interpretation limits')
[void]$report.Add('')
[void]$report.Add('- A complete non-empty entry listing and final file-count line indicate that the PAK index was enumerated. Record the process exit code separately and review any nonzero result against actual diagnostic output; an enumerated index does not validate every stored asset payload.')
[void]$report.Add('- A failed listing does not by itself prove the PAK is corrupt. Tool version mismatch, encryption, or format differences remain possible causes.')
[void]$report.Add('- This is an index/listing test only. No asset was extracted or written over the client.')
[void]$report.Add('- Absolute local paths were omitted from the report and sanitized full output.')
[void]$report.Add('')

[System.IO.File]::WriteAllText($reportPath, ($report -join [Environment]::NewLine), $utf8)
$reportHash = (Get-FileHash -LiteralPath $reportPath -Algorithm SHA256).Hash

Write-Host 'PAK listing test completed.'
Write-Host ('Report: ' + $reportPath)
Write-Host ('Report SHA256: ' + $reportHash)
Write-Host ('Full output: ' + $rawPath)
Write-Host ('Full output SHA256: ' + $rawHash)
Write-Host ('Status: ' + $runStatus)
Write-Host ('Exit code: ' + $elapsedExit)
Write-Host ('Parsed entries: ' + $entryMatches.Count)
Write-Host ('INI candidates: ' + $iniEntries.Count)
Write-Host 'The PAK was opened read-only; no extraction or modification was performed.'
