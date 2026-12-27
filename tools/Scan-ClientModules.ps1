param(
    [Parameter(Mandatory = $true)]
    [string]$ClientRoot,

    [string]$OutputDirectory = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Fortnite-Research-Reports')
)

$ErrorActionPreference = 'Continue'
try {
    $resolvedRoot = (Resolve-Path -LiteralPath $ClientRoot -ErrorAction Stop).Path.TrimEnd('\')
} catch {
    throw "ClientRoot does not exist or cannot be accessed: $ClientRoot"
}
if (!(Test-Path -LiteralPath $OutputDirectory)) {
    New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
}
$resolvedOutput = (Resolve-Path -LiteralPath $OutputDirectory -ErrorAction Stop).Path
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$reportPath = Join-Path $resolvedOutput "Fortnite-Client-Module-Audit-$stamp.md"
$scanErrors = @()
$files = @(Get-ChildItem -LiteralPath $resolvedRoot -File -Recurse -Force -ErrorAction SilentlyContinue -ErrorVariable +scanErrors)

function Add-ReportLine([string]$Value = '') {
    [void]$script:reportLines.Add($Value)
}
function To-MdCell([string]$Value) {
    if ($null -eq $Value) { return '' }
    return (($Value -replace '\|', '\|') -replace '[\r\n]+', ' ')
}
function Get-PeMachine([string]$Path) {
    $stream = $null
    $reader = $null
    try {
        $stream = [System.IO.File]::Open($Path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
        $reader = New-Object System.IO.BinaryReader($stream)
        if ($stream.Length -lt 64) { return 'Not a valid PE header' }
        $stream.Position = 0x3C
        $peOffset = $reader.ReadInt32()
        if ($peOffset -lt 0 -or $peOffset -gt ($stream.Length - 6)) { return 'Invalid PE offset' }
        $stream.Position = $peOffset
        if ($reader.ReadUInt32() -ne 0x00004550) { return 'PE signature not found' }
        $machine = $reader.ReadUInt16()
        switch ($machine) {
            0x014c { return 'x86 (0x014C)' }
            0x8664 { return 'x64 (0x8664)' }
            0xAA64 { return 'ARM64 (0xAA64)' }
            0x01c0 { return 'ARM (0x01C0)' }
            0x01c4 { return 'ARMv7 (0x01C4)' }
            default { return ('Unknown (0x{0:X4})' -f $machine) }
        }
    } catch {
        return ('Read error: ' + $_.Exception.Message)
    } finally {
        if ($reader) { $reader.Dispose() }
        elseif ($stream) { $stream.Dispose() }
    }
}
function Get-RelativePath([string]$FullName) {
    return $FullName.Substring($resolvedRoot.Length).TrimStart('\')
}

$reportLines = New-Object System.Collections.Generic.List[string]
$timestamp = [DateTimeOffset]::Now.ToString('o')
Add-ReportLine '# Fortnite Client Module and Server-Candidate Audit'
Add-ReportLine
Add-ReportLine ('- Scan timestamp (local, ISO 8601): ' + $timestamp)
Add-ReportLine ('- PowerShell version: ' + $PSVersionTable.PSVersion.ToString())
Add-ReportLine ('- Client root label: ' + (Split-Path -Leaf $resolvedRoot))
Add-ReportLine '- Scope: recursive file metadata inventory of the supplied client root; original files are opened read-only.'
Add-ReportLine '- No file contents are extracted except small Unreal module/target/project/plugin descriptor text listed below.'
Add-ReportLine '- No files are hashed, patched, deleted, launched, or sent over the network.'
Add-ReportLine
Add-ReportLine '## 1. Scan totals'
Add-ReportLine
Add-ReportLine ('- Files enumerated: **' + $files.Count + '**')
Add-ReportLine ('- Enumeration errors/warnings: **' + $scanErrors.Count + '**')
Add-ReportLine

$extensions = @('.dll', '.exe', '.modules', '.target', '.uproject', '.uplugin', '.ini')
Add-ReportLine '## 2. File counts by relevant extension'
Add-ReportLine
Add-ReportLine '| Extension | Count |'
Add-ReportLine '|---|---:|'
foreach ($ext in $extensions) {
    $count = @($files | Where-Object { $_.Extension -ieq $ext }).Count
    Add-ReportLine ('| ' + $ext + ' | ' + $count + ' |')
}
Add-ReportLine

$nativeFiles = @($files | Where-Object { $_.Extension -in @('.dll', '.exe') } | Sort-Object FullName)
Add-ReportLine '## 3. Native binaries (.exe and .dll)'
Add-ReportLine
if ($nativeFiles.Count -eq 0) {
    Add-ReportLine 'No .exe or .dll files found anywhere under the supplied client root.'
} else {
    Add-ReportLine '| Relative path | Type | Bytes | PE architecture | File version | Product version |'
    Add-ReportLine '|---|---|---:|---|---|---|'
    foreach ($file in $nativeFiles) {
        $version = ''
        $productVersion = ''
        try {
            $info = [System.Diagnostics.FileVersionInfo]::GetVersionInfo($file.FullName)
            $version = $info.FileVersion
            $productVersion = $info.ProductVersion
        } catch {}
        $machine = Get-PeMachine -Path $file.FullName
        Add-ReportLine ('| ' + (To-MdCell (Get-RelativePath $file.FullName)) + ' | ' + $file.Extension.ToUpperInvariant() + ' | ' + $file.Length + ' | ' + (To-MdCell $machine) + ' | ' + (To-MdCell $version) + ' | ' + (To-MdCell $productVersion) + ' |')
    }
}
Add-ReportLine

$manifestFiles = @($files | Where-Object { $_.Extension -in @('.modules', '.target') } | Sort-Object FullName)
Add-ReportLine '## 4. Unreal module and target manifests'
Add-ReportLine
if ($manifestFiles.Count -eq 0) {
    Add-ReportLine 'No .modules or .target files found anywhere under the supplied client root.'
} else {
    foreach ($file in $manifestFiles) {
        Add-ReportLine ('### ' + (To-MdCell (Get-RelativePath $file.FullName)) + ' (' + $file.Length + ' bytes)')
        Add-ReportLine
        if ($file.Length -le 131072) {
            Add-ReportLine '~~~text'
            try {
                Get-Content -LiteralPath $file.FullName -Raw -ErrorAction Stop |
                    ForEach-Object { Add-ReportLine $_ }
            } catch {
                Add-ReportLine ('Could not read descriptor: ' + $_.Exception.Message)
            }
            Add-ReportLine '~~~'
        } else {
            Add-ReportLine 'Descriptor exceeds 128 KiB; content not included in this report.'
        }
        Add-ReportLine
    }
}

$projectFiles = @($files | Where-Object { $_.Extension -in @('.uproject', '.uplugin') } | Sort-Object FullName)
Add-ReportLine '## 5. Unreal project and plugin descriptors'
Add-ReportLine
if ($projectFiles.Count -eq 0) {
    Add-ReportLine 'No .uproject or .uplugin files found anywhere under the supplied client root.'
} else {
    foreach ($file in $projectFiles) {
        Add-ReportLine ('### ' + (To-MdCell (Get-RelativePath $file.FullName)) + ' (' + $file.Length + ' bytes)')
        Add-ReportLine
        if ($file.Length -le 131072) {
            try {
                $raw = Get-Content -LiteralPath $file.FullName -Raw -ErrorAction Stop
                $json = $raw | ConvertFrom-Json -ErrorAction Stop
                if ($json.Modules) {
                    Add-ReportLine ('Modules: ' + (($json.Modules | ForEach-Object { $_.Name + ' [' + $_.Type + ']' }) -join '; '))
                } else {
                    Add-ReportLine 'Modules: no Modules array found.'
                }
                if ($json.Plugins) {
                    Add-ReportLine ('Plugins: ' + (($json.Plugins | ForEach-Object { $_.Name + ' [Enabled=' + $_.Enabled + ']' }) -join '; '))
                }
            } catch {
                Add-ReportLine ('JSON parse/read error: ' + $_.Exception.Message)
            }
        } else {
            Add-ReportLine 'Descriptor exceeds 128 KiB; content not parsed.'
        }
        Add-ReportLine
    }
}

$candidates = @($files | Where-Object { $_.Name -match '(?i)(server|dedicated|zone)' } | Sort-Object FullName)
Add-ReportLine '## 6. Server/dedicated/zone filename candidates'
Add-ReportLine
if ($candidates.Count -eq 0) {
    Add-ReportLine 'No filenames containing server, dedicated, or zone were found anywhere under the supplied client root.'
} else {
    Add-ReportLine '| Relative path | Bytes | Extension |'
    Add-ReportLine '|---|---:|---|'
    foreach ($file in $candidates) {
        Add-ReportLine ('| ' + (To-MdCell (Get-RelativePath $file.FullName)) + ' | ' + $file.Length + ' | ' + $file.Extension + ' |')
    }
}
Add-ReportLine

Add-ReportLine '## 7. Enumeration warnings'
Add-ReportLine
if ($scanErrors.Count -eq 0) {
    Add-ReportLine 'No enumeration warnings or errors were reported by PowerShell.'
} else {
    foreach ($err in $scanErrors) {
        Add-ReportLine ('- ' + (To-MdCell $err.Exception.Message))
    }
}
Add-ReportLine

Add-ReportLine '## 8. Limits and interpretation'
Add-ReportLine
Add-ReportLine '- A filename match is only a candidate, not proof that the file implements a server.'
Add-ReportLine '- Absence of a server-named executable or manifest does not prove that server functionality is impossible or absent under another name.'
Add-ReportLine '- This audit inventories native binaries and selected Unreal descriptors; it does not inspect PE imports/exports, embedded strings, PAK contents, runtime logs, or network activity.'
Add-ReportLine '- Any files inside a nested install/archive directory are included in this recursive inventory and must be classified by their own metadata before being treated as part of the active client.'
Add-ReportLine '- No game files were modified.'
Add-ReportLine

$utf8 = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($reportPath, ($reportLines -join [Environment]::NewLine), $utf8)
$reportHash = (Get-FileHash -LiteralPath $reportPath -Algorithm SHA256).Hash

Write-Host 'Module/server-candidate audit completed.'
Write-Host ('Report: ' + $reportPath)
Write-Host ('Report SHA256: ' + $reportHash)
Write-Host ('Files enumerated: ' + $files.Count)
Write-Host ('Native binaries: ' + $nativeFiles.Count)
Write-Host ('Manifest files: ' + $manifestFiles.Count)
Write-Host ('Project/plugin descriptors: ' + $projectFiles.Count)
Write-Host ('Server/dedicated/zone filename candidates: ' + $candidates.Count)
Write-Host ('Enumeration warnings/errors: ' + $scanErrors.Count)
Write-Host 'No game files were modified.'
