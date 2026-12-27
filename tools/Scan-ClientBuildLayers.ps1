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

$scanErrors = @()
$files = @(Get-ChildItem -LiteralPath $resolvedRoot -File -Recurse -Force -ErrorAction SilentlyContinue -ErrorVariable +scanErrors)
$directories = @(Get-ChildItem -LiteralPath $resolvedRoot -Directory -Force -ErrorAction SilentlyContinue)

function Get-RelativePath([string]$FullName) {
    return $FullName.Substring($resolvedRoot.Length).TrimStart('\')
}
function Add-ReportLine([string]$Value = '') {
    [void]$script:reportLines.Add($Value)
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
            default { return ('Unknown (0x{0:X4})' -f $machine) }
        }
    } catch {
        return ('Read error: ' + $_.Exception.Message)
    } finally {
        if ($reader) { $reader.Dispose() }
        elseif ($stream) { $stream.Dispose() }
    }
}

$reportLines = New-Object System.Collections.Generic.List[string]
$timestamp = [DateTimeOffset]::Now.ToString('o')
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$reportPath = Join-Path $resolvedOutput "Fortnite-Client-Build-Layers-$stamp.md"

Add-ReportLine '# Fortnite Client Build-Layer and Content-Container Audit'
Add-ReportLine
Add-ReportLine ('- Scan timestamp (local, ISO 8601): ' + $timestamp)
Add-ReportLine ('- PowerShell version: ' + $PSVersionTable.PSVersion.ToString())
Add-ReportLine ('- Client root label: ' + (Split-Path -Leaf $resolvedRoot))
Add-ReportLine '- Scope: recursive discovery of Build.version descriptors, client/launcher executables, PAK/IoStore containers, and INI paths.'
Add-ReportLine '- Build.version files are read and SHA-256 hashed. Large game executables and content containers are not hashed or modified.'
Add-ReportLine '- No binaries are launched; no external services are contacted.'
Add-ReportLine

Add-ReportLine '## 1. Top-level directories'
Add-ReportLine
foreach ($dir in ($directories | Sort-Object Name)) {
    Add-ReportLine ('- ' + $dir.Name)
}
Add-ReportLine

$buildFiles = @($files | Where-Object { $_.Name -ieq 'Build.version' } | Sort-Object FullName)
Add-ReportLine '## 2. Build.version descriptors'
Add-ReportLine
if ($buildFiles.Count -eq 0) {
    Add-ReportLine 'No Build.version files found recursively under the supplied client root.'
} else {
    foreach ($file in $buildFiles) {
        Add-ReportLine ('### ' + (Get-RelativePath $file.FullName))
        Add-ReportLine
        Add-ReportLine ('- Size: ' + $file.Length + ' bytes')
        try {
            $raw = Get-Content -LiteralPath $file.FullName -Raw -ErrorAction Stop
            $json = $raw | ConvertFrom-Json -ErrorAction Stop
            foreach ($name in @('MajorVersion','MinorVersion','PatchVersion','Changelist','CompatibleChangelist','IsLicenseeVersion','BranchName')) {
                $value = $json.$name
                if ($null -ne $value) {
                    Add-ReportLine ('- ' + $name + ': ' + $value)
                }
            }
        } catch {
            Add-ReportLine ('- JSON read/parse error: ' + $_.Exception.Message)
        }
        try {
            $hash = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256 -ErrorAction Stop).Hash
            Add-ReportLine ('- SHA-256: ' + $hash)
        } catch {
            Add-ReportLine ('- SHA-256 error: ' + $_.Exception.Message)
        }
        Add-ReportLine
    }
}

$exeFiles = @($files | Where-Object {
    $_.Extension -ieq '.exe' -and (
        $_.Name -match '(?i)^Fortnite(Client|Launcher|Server)' -or
        $_.Name -match '(?i)^UnrealPak'
    )
} | Sort-Object FullName)
Add-ReportLine '## 3. Fortnite client, launcher, server, and UnrealPak executables'
Add-ReportLine
if ($exeFiles.Count -eq 0) {
    Add-ReportLine 'No executable matching the selected FortniteClient/FortniteLauncher/FortniteServer/UnrealPak names was found.'
} else {
    Add-ReportLine '| Relative path | Bytes | PE architecture | File version | Product version |'
    Add-ReportLine '|---|---:|---|---|---|'
    foreach ($file in $exeFiles) {
        $version = ''
        $productVersion = ''
        try {
            $info = [System.Diagnostics.FileVersionInfo]::GetVersionInfo($file.FullName)
            $version = $info.FileVersion
            $productVersion = $info.ProductVersion
        } catch {}
        $machine = Get-PeMachine -Path $file.FullName
        Add-ReportLine ('| ' + (Get-RelativePath $file.FullName) + ' | ' + $file.Length + ' | ' + $machine + ' | ' + $version + ' | ' + $productVersion + ' |')
    }
}
Add-ReportLine

$containerFiles = @($files | Where-Object { $_.Extension -iin @('.pak','.utoc','.ucas') } | Sort-Object FullName)
Add-ReportLine '## 4. PAK and IoStore containers'
Add-ReportLine
if ($containerFiles.Count -eq 0) {
    Add-ReportLine 'No .pak, .utoc, or .ucas files found anywhere under the supplied client root.'
} else {
    Add-ReportLine '| Relative path | Type | Bytes | Last modified UTC |'
    Add-ReportLine '|---|---|---:|---|'
    foreach ($file in $containerFiles) {
        Add-ReportLine ('| ' + (Get-RelativePath $file.FullName) + ' | ' + $file.Extension + ' | ' + $file.Length + ' | ' + $file.LastWriteTimeUtc.ToString('o') + ' |')
    }
}
Add-ReportLine

$iniFiles = @($files | Where-Object { $_.Extension -ieq '.ini' } | Sort-Object FullName)
Add-ReportLine '## 5. INI configuration paths'
Add-ReportLine
if ($iniFiles.Count -eq 0) {
    Add-ReportLine 'No .ini files found anywhere under the supplied client root.'
} else {
    Add-ReportLine '| Relative path | Bytes |'
    Add-ReportLine '|---|---:|'
    foreach ($file in $iniFiles) {
        Add-ReportLine ('| ' + (Get-RelativePath $file.FullName) + ' | ' + $file.Length + ' |')
    }
}
Add-ReportLine

Add-ReportLine '## 6. Enumeration warnings'
Add-ReportLine
if ($scanErrors.Count -eq 0) {
    Add-ReportLine 'No enumeration warnings/errors were reported by PowerShell.'
} else {
    foreach ($err in $scanErrors) {
        Add-ReportLine ('- ' + $err.Exception.Message)
    }
}
Add-ReportLine

Add-ReportLine '## 7. Limits'
Add-ReportLine
Add-ReportLine '- The presence of a Build.version is evidence about that directory layer, not by itself proof that the corresponding client is launched.'
Add-ReportLine '- PAK/IoStore contents are not read and large containers are not hashed.'
Add-ReportLine '- This scan does not run binaries, inspect command lines, read the Windows registry, or monitor network activity.'
Add-ReportLine '- File paths are relative to the supplied client root; the absolute local path is not written to this report.'
Add-ReportLine '- No client files were modified.'
Add-ReportLine

$utf8 = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($reportPath, ($reportLines -join [Environment]::NewLine), $utf8)
$reportHash = (Get-FileHash -LiteralPath $reportPath -Algorithm SHA256).Hash

Write-Host 'Build-layer inventory completed.'
Write-Host ('Report: ' + $reportPath)
Write-Host ('Report SHA256: ' + $reportHash)
Write-Host ('Build.version files: ' + $buildFiles.Count)
Write-Host ('Selected executables: ' + $exeFiles.Count)
Write-Host ('Content containers: ' + $containerFiles.Count)
Write-Host ('INI files: ' + $iniFiles.Count)
Write-Host ('Enumeration warnings/errors: ' + $scanErrors.Count)
Write-Host 'No game files were modified.'
