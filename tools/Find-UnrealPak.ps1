param(
    [string[]]$SearchRoots = @(),
    [string]$OutputDirectory = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Fortnite-Research-Reports'),
    [int]$HelpTimeoutSeconds = 20
)

$ErrorActionPreference = 'Continue'
$defaultRoots = @()
$programFiles = [Environment]::GetFolderPath('ProgramFiles')
$programFilesX86 = [Environment]::GetFolderPath('ProgramFilesX86')
$userProfile = [Environment]::GetFolderPath('UserProfile')
$localAppData = [Environment]::GetFolderPath('LocalApplicationData')
$documents = [Environment]::GetFolderPath('MyDocuments')

if ($programFiles) { $defaultRoots += (Join-Path $programFiles 'Epic Games') }
if ($programFilesX86) { $defaultRoots += (Join-Path $programFilesX86 'Epic Games') }
if ($env:SystemDrive) { $defaultRoots += (Join-Path $env:SystemDrive 'Epic Games') }
if ($userProfile) { $defaultRoots += (Join-Path $userProfile 'Epic Games') }
if ($localAppData) { $defaultRoots += (Join-Path $localAppData 'Programs\Epic Games') }
if ($documents) { $defaultRoots += (Join-Path $documents 'Unreal Projects') }

$allRoots = @($defaultRoots + $SearchRoots)
$uniqueRoots = @()
$seenRoots = @{}
foreach ($root in $allRoots) {
    if ([string]::IsNullOrWhiteSpace($root)) { continue }
    try {
        $resolved = (Resolve-Path -LiteralPath $root -ErrorAction Stop).Path.TrimEnd('\')
        $key = $resolved.ToLowerInvariant()
        if (!$seenRoots.ContainsKey($key)) {
            $seenRoots[$key] = $true
            $uniqueRoots += [PSCustomObject]@{ Path = $resolved; Label = (Split-Path -Leaf $resolved) }
        }
    } catch {}
}

$noRootsFound = ($uniqueRoots.Count -eq 0)
if (!(Test-Path -LiteralPath $OutputDirectory)) {
    New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
}
$resolvedOutput = (Resolve-Path -LiteralPath $OutputDirectory -ErrorAction Stop).Path

function Get-PeMachine([string]$Path) {
    $stream = $null
    $reader = $null
    try {
        $stream = [System.IO.File]::Open($Path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
        $reader = New-Object System.IO.BinaryReader($stream)
        if ($stream.Length -lt 64) { return 'Not a valid PE header' }
        $stream.Position = 0x3C
        $offset = $reader.ReadInt32()
        if ($offset -lt 0 -or $offset -gt ($stream.Length - 6)) { return 'Invalid PE offset' }
        $stream.Position = $offset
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

function Get-EngineDescriptor([string]$FilePath) {
    $dir = [System.IO.DirectoryInfo](Split-Path -Parent $FilePath)
    while ($null -ne $dir) {
        if ($dir.Name -ieq 'Engine') {
            $candidate = Join-Path $dir.FullName 'Build\Build.version'
            if (Test-Path -LiteralPath $candidate) { return $candidate }
        }
        $dir = $dir.Parent
    }
    return $null
}

function Invoke-HelpProbe([string]$FilePath, [int]$TimeoutSeconds) {
    $process = New-Object System.Diagnostics.Process
    $startInfo = New-Object System.Diagnostics.ProcessStartInfo
    $startInfo.FileName = $FilePath
    $startInfo.Arguments = ''
    $startInfo.WorkingDirectory = Split-Path -Parent $FilePath
    $startInfo.UseShellExecute = $false
    $startInfo.CreateNoWindow = $true
    $startInfo.RedirectStandardOutput = $true
    $startInfo.RedirectStandardError = $true
    $process.StartInfo = $startInfo

    try {
        [void]$process.Start()
        $stdoutTask = $process.StandardOutput.ReadToEndAsync()
        $stderrTask = $process.StandardError.ReadToEndAsync()
        $finished = $process.WaitForExit($TimeoutSeconds * 1000)
        if (!$finished) {
            try { $process.Kill() } catch {}
            try { $process.WaitForExit() } catch {}
            return [PSCustomObject]@{ Status = 'Timed out; process was stopped'; ExitCode = 'Timeout'; Output = '' }
        }
        $stdout = $stdoutTask.Result
        $stderr = $stderrTask.Result
        $combined = ($stdout + [Environment]::NewLine + $stderr).Trim()
        if ($combined.Length -gt 6000) { $combined = $combined.Substring(0,6000) + [Environment]::NewLine + '[Output truncated]' }
        return [PSCustomObject]@{ Status = 'Completed'; ExitCode = $process.ExitCode; Output = $combined }
    } catch {
        return [PSCustomObject]@{ Status = 'Failed to start'; ExitCode = ''; Output = $_.Exception.Message }
    } finally {
        $process.Dispose()
    }
}

$report = New-Object System.Collections.Generic.List[string]
$timestamp = [DateTimeOffset]::Now.ToString('o')
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$reportPath = Join-Path $resolvedOutput "Fortnite-UnrealPak-Discovery-$stamp.md"
$foundTools = @()
$rootWarnings = @()

[void]$report.Add('# UnrealPak Discovery and Compatibility Probe')
[void]$report.Add('')
[void]$report.Add(('- Scan timestamp (local, ISO 8601): ' + $timestamp))
[void]$report.Add(('- PowerShell version: ' + $PSVersionTable.PSVersion.ToString()))
[void]$report.Add('- Scope: selected common Unreal/Epic installation folders plus any additional paths supplied by the user.')
[void]$report.Add('- The only execution test runs each candidate with no arguments to capture its command-line usage. No PAK file is opened, read, listed, extracted, or changed.')
[void]$report.Add('- Absolute search paths are not written to this report; paths are relative to a named search root.')
[void]$report.Add('')
[void]$report.Add('## 1. Search roots')
[void]$report.Add('')
if ($noRootsFound) {
    [void]$report.Add('No default search roots exist and no additional -SearchRoots paths were supplied.')
}
$rootIndex = 0
foreach ($root in $uniqueRoots) {
    $rootIndex++
    [void]$report.Add(('- Root ' + $rootIndex + ': ' + $root.Label + ' — exists and was searched recursively'))
    $errors = @()
    $hits = @(Get-ChildItem -LiteralPath $root.Path -Filter 'UnrealPak.exe' -File -Recurse -Force -ErrorAction SilentlyContinue -ErrorVariable +errors)
    if ($errors.Count -gt 0) { $rootWarnings += ('Root ' + $rootIndex + ' (' + $root.Label + '): ' + $errors.Count + ' enumeration warning(s)') }
    foreach ($hit in $hits) {
        $relative = $hit.FullName.Substring($root.Path.Length).TrimStart('\')
        $foundTools += [PSCustomObject]@{
            RootIndex = $rootIndex
            RootLabel = $root.Label
            RelativePath = $relative
            FullPath = $hit.FullName
            File = $hit
        }
    }
}
[void]$report.Add('')
[void]$report.Add('## 2. UnrealPak candidates')
[void]$report.Add('')
if ($foundTools.Count -eq 0) {
    [void]$report.Add('No UnrealPak.exe was found in the searched roots. This does not rule out an installation in another folder; rerun with additional -SearchRoots values.')
} else {
    $toolIndex = 0
    foreach ($tool in $foundTools) {
        $toolIndex++
        $file = $tool.File
        $machine = Get-PeMachine -Path $file.FullName
        $versionInfo = [System.Diagnostics.FileVersionInfo]::GetVersionInfo($file.FullName)
        [void]$report.Add(('### Candidate ' + $toolIndex))
        [void]$report.Add('')
        [void]$report.Add(('- Search root: ' + $tool.RootLabel))
        [void]$report.Add(('- Relative path: ' + $tool.RelativePath))
        [void]$report.Add(('- Size: ' + $file.Length + ' bytes'))
        [void]$report.Add(('- PE architecture: ' + $machine))
        [void]$report.Add(('- File version: ' + $versionInfo.FileVersion))
        [void]$report.Add(('- Product version: ' + $versionInfo.ProductVersion))

        $buildPath = Get-EngineDescriptor -FilePath $file.FullName
        if ($buildPath) {
            try {
                $build = Get-Content -LiteralPath $buildPath -Raw | ConvertFrom-Json
                [void]$report.Add('- Associated Engine Build.version: found')
                [void]$report.Add(('- Engine version: ' + $build.MajorVersion + '.' + $build.MinorVersion + '.' + $build.PatchVersion))
                [void]$report.Add(('- Changelist: ' + $build.Changelist))
                [void]$report.Add(('- Branch: ' + $build.BranchName))
                [void]$report.Add(('- Build.version SHA-256: ' + (Get-FileHash -LiteralPath $buildPath -Algorithm SHA256).Hash))
            } catch {
                [void]$report.Add(('- Associated Build.version found but could not be parsed: ' + $_.Exception.Message))
            }
        } else {
            [void]$report.Add('- Associated Engine/Build/Build.version: not found by parent-directory search')
        }

        [void]$report.Add('')
        [void]$report.Add('#### No-argument usage probe')
        [void]$report.Add('')
        $probe = Invoke-HelpProbe -FilePath $file.FullName -TimeoutSeconds $HelpTimeoutSeconds
        [void]$report.Add(('- Status: ' + $probe.Status))
        [void]$report.Add(('- Exit code: ' + $probe.ExitCode))
        if ($probe.Output) {
            [void]$report.Add('')
            [void]$report.Add('~~~text')
            [void]$report.Add($probe.Output)
            [void]$report.Add('~~~')
        }
        [void]$report.Add('')
    }
}

[void]$report.Add('## 3. Search warnings')
[void]$report.Add('')
if ($rootWarnings.Count -eq 0) {
    [void]$report.Add('No recursive search warnings were recorded.')
} else {
    foreach ($warning in $rootWarnings) { [void]$report.Add(('- ' + $warning)) }
}
[void]$report.Add('')
[void]$report.Add('## 4. Limits')
[void]$report.Add('')
[void]$report.Add('- Default roots cover common Epic/Unreal installation locations only. They are not a full-disk search.')
[void]$report.Add('- Supply extra -SearchRoots paths if UnrealPak may be installed elsewhere.')
[void]$report.Add('- A successful no-argument usage probe only confirms the executable starts and emits CLI usage; it does not prove PAK compatibility.')
[void]$report.Add('- This tool does not open or modify game PAK files.')
[void]$report.Add('- No client files were modified.')
[void]$report.Add('')

$utf8 = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($reportPath, ($report -join [Environment]::NewLine), $utf8)
$hash = (Get-FileHash -LiteralPath $reportPath -Algorithm SHA256).Hash

Write-Host 'UnrealPak discovery completed.'
Write-Host ('Report: ' + $reportPath)
Write-Host ('Report SHA256: ' + $hash)
Write-Host ('Search roots: ' + $uniqueRoots.Count)
Write-Host ('UnrealPak candidates: ' + $foundTools.Count)
Write-Host ('Search warning groups: ' + $rootWarnings.Count)
Write-Host 'No game PAK files were opened or modified.'
