[CmdletBinding()]
param(
    [string]$BuildRoot = 'C:\Fortnite OT6.5 Faithful',

    [string]$UnrealPakPath,

    [string]$RootUnrealPakPath,

    [string]$LysebUnrealPakPath,

    [string]$OutputDirectory = (Join-Path $PSScriptRoot "..\pak-index"),

    [switch]$KeepRawLogs
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"


function Find-UnrealPak {
    param(
        [Parameter(Mandatory = $true)]
        [string]$EngineVersion,
        [string]$ExplicitPath
    )

    if ($ExplicitPath) {
        if (Test-Path -LiteralPath $ExplicitPath -PathType Leaf) {
            return (Resolve-Path -LiteralPath $ExplicitPath).Path
        }
        return $null
    }

    $installLocations = New-Object System.Collections.Generic.List[string]
    $manifestPath = Join-Path $env:ProgramData "Epic\UnrealEngineLauncher\LauncherInstalled.dat"

    if (Test-Path -LiteralPath $manifestPath -PathType Leaf) {
        try {
            $manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
            foreach ($installation in $manifest.InstallationList) {
                $versionText = "$($installation.AppName) $($installation.AppVersion) $($installation.ArtifactId)"
                if ($versionText -match [regex]::Escape($EngineVersion)) {
                    if ($installation.InstallLocation -and
                        -not $installLocations.Contains([string]$installation.InstallLocation)) {
                        $installLocations.Add([string]$installation.InstallLocation)
                    }
                }
            }
        }
        catch {
            Write-Warning "Could not read Epic Engine install manifest: $manifestPath"
        }
    }

    # Also check common default install directories in case the Launcher manifest is absent.
    # Confirmed local Epic Engine locations supplied for this machine.
    $userEpicLocation = Join-Path "C:\Users\Dea4KM\Epic Games" ("UE_" + $EngineVersion)
    if (-not $installLocations.Contains($userEpicLocation)) {
        $installLocations.Add($userEpicLocation)
    }

    # Also check the standard all-users install location.
    $defaultLocation = Join-Path "C:\Program Files\Epic Games" ("UE_" + $EngineVersion)
    if (-not $installLocations.Contains($defaultLocation)) {
        $installLocations.Add($defaultLocation)
    }

    foreach ($installLocation in $installLocations) {
        if (-not (Test-Path -LiteralPath $installLocation -PathType Container)) {
            continue
        }

        $expectedPath = Join-Path $installLocation "Engine\Binaries\Win64\UnrealPak.exe"
        if (Test-Path -LiteralPath $expectedPath -PathType Leaf) {
            return (Resolve-Path -LiteralPath $expectedPath).Path
        }

        # Some custom/older layouts may place the executable elsewhere under Engine.
        $found = Get-ChildItem -LiteralPath $installLocation -Filter "UnrealPak.exe" -File -Recurse -ErrorAction SilentlyContinue |
            Select-Object -First 1
        if ($found) {
            return $found.FullName
        }
    }

    return $null
}

# Lists archive contents only; it does not extract or modify PAK files.
# The supplied machine's build root is C:\Fortnite OT6.5 Faithful.
$resolvedBuildRoot = (Resolve-Path -LiteralPath $BuildRoot).Path

# Unreal versions differ between the root build and .lysEB/Install.
# Use a per-archive UnrealPak by default; -UnrealPakPath overrides both.


$outputFullPath = [System.IO.Path]::GetFullPath($OutputDirectory)
[System.IO.Directory]::CreateDirectory($outputFullPath) | Out-Null
$logsDirectory = Join-Path $outputFullPath "logs"

# Both archives are deliberately included. Do not remove the .lysEB target.
$pakTargets = @(
    [PSCustomObject]@{
        SourcePak = "root"
        RelativePath = "FortniteGame\Content\Paks\FortniteGame-WindowsClient.pak"
    },
    [PSCustomObject]@{
        SourcePak = "lyseb-install"
        RelativePath = ".lysEB\Install\FortniteGame\Content\Paks\FortniteGame-WindowsClient.pak"
    }
)

$assetRows = New-Object System.Collections.Generic.List[object]
$summaryRows = New-Object System.Collections.Generic.List[object]
$overallFailure = $false

foreach ($target in $pakTargets) {
    $relativeNativePath = $target.RelativePath.Replace('\', [System.IO.Path]::DirectorySeparatorChar)
    $pakFullPath = Join-Path $resolvedBuildRoot $relativeNativePath

    Write-Host ""
    Write-Host "Indexing [$($target.SourcePak)] $($target.RelativePath)"

    if (-not (Test-Path -LiteralPath $pakFullPath -PathType Leaf)) {
        Write-Warning "Archive not found: $pakFullPath"
        $summaryRows.Add([PSCustomObject]@{
            SourcePak = $target.SourcePak
            PakRelativePath = $target.RelativePath
            Status = "MISSING"
            ArchiveSizeBytes = $null
            IndexedEntries = 0
            MountPoint = ""
            ExitCode = $null
            Notes = "Archive file was not found under BuildRoot."
        })
        $overallFailure = $true
        continue
    }

    $archiveInfo = Get-Item -LiteralPath $pakFullPath

    $engineVersion = if ($target.SourcePak -eq 'root') { '4.12' } else { '4.14' }
    $explicitToolPath = if ($UnrealPakPath) { $UnrealPakPath } elseif ($target.SourcePak -eq 'root') { $RootUnrealPakPath } else { $LysebUnrealPakPath }
    $resolvedUnrealPak = Find-UnrealPak -EngineVersion $engineVersion -ExplicitPath $explicitToolPath
    if (-not $resolvedUnrealPak) {
        Write-Warning "UnrealPak.exe for UE $engineVersion was not found. Check the Epic Launcher manifest or pass its path explicitly."
        $summaryRows.Add([PSCustomObject]@{
            SourcePak = $target.SourcePak
            PakRelativePath = $target.RelativePath
            Status = "UNREALPAK_MISSING"
            ArchiveSizeBytes = [long]$archiveInfo.Length
            IndexedEntries = 0
            MountPoint = ""
            ExitCode = $null
            Notes = "Could not locate UnrealPak.exe for UE $engineVersion in the Epic Launcher manifest or default install path."
        })
        $overallFailure = $true
        continue
    }
    Write-Host "  Tool (UE $engineVersion): $resolvedUnrealPak"

    $process = New-Object System.Diagnostics.Process
    $startInfo = New-Object System.Diagnostics.ProcessStartInfo
    $startInfo.FileName = $resolvedUnrealPak
    $startInfo.Arguments = '"' + $pakFullPath + '" -List'
    $startInfo.UseShellExecute = $false
    $startInfo.CreateNoWindow = $true
    $startInfo.RedirectStandardOutput = $true
    $startInfo.RedirectStandardError = $true
    $process.StartInfo = $startInfo

    $toolOutput = ""
    $toolError = ""
    $exitCode = $null
    $mountPoint = ""
    $entryCount = 0
    $status = "FAILED"
    $notes = ""

    try {
        if (-not $process.Start()) {
            throw "Windows could not start UnrealPak."
        }

        # Read both streams asynchronously to avoid blocking if either pipe fills.
        $stdoutTask = $process.StandardOutput.ReadToEndAsync()
        $stderrTask = $process.StandardError.ReadToEndAsync()
        $process.WaitForExit()
        $toolOutput = $stdoutTask.Result
        $toolError = $stderrTask.Result
        $exitCode = $process.ExitCode
        $combinedOutput = $toolOutput + [Environment]::NewLine + $toolError

        $mountMatch = [regex]::Match(
            $combinedOutput,
            '(?im)LogPakFile:\s*Display:\s*Mount point\s+(?<mount>.+?)\s*$'
        )
        if ($mountMatch.Success) {
            $mountPoint = $mountMatch.Groups["mount"].Value.Trim()
        }

        foreach ($line in ($combinedOutput -split "\r?\n")) {
            # Common UnrealPak -List entry format:
            # LogPakFile: Display: "path" offset: N, size: N bytes, sha1: HASH
            $pathMatch = [regex]::Match(
                $line,
                '^\s*LogPakFile:\s*Display:\s*"(?<path>[^"]+)"'
            )
            if (-not $pathMatch.Success) {
                continue
            }

            $internalPath = $pathMatch.Groups["path"].Value.Trim()
            $normalizedPath = $internalPath.Replace('\', '/')
            $filename = ($normalizedPath.TrimEnd('/') -split '/')[-1]

            $offsetMatch = [regex]::Match($line, '\boffset:\s*(?<value>\d+)')
            $sizeMatch = [regex]::Match($line, '\bsize:\s*(?<value>\d+)\s+bytes')
            $compressedMatch = [regex]::Match($line, '\bcompressed:\s*(?<value>\d+)\s+bytes')
            $shaMatch = [regex]::Match($line, '\bsha1:\s*(?<value>[A-Fa-f0-9]+)')

            $offsetValue = $null
            $sizeValue = $null
            $compressedValue = $null
            $shaValue = ""

            if ($offsetMatch.Success) { $offsetValue = [long]$offsetMatch.Groups["value"].Value }
            if ($sizeMatch.Success) { $sizeValue = [long]$sizeMatch.Groups["value"].Value }
            if ($compressedMatch.Success) { $compressedValue = [long]$compressedMatch.Groups["value"].Value }
            if ($shaMatch.Success) { $shaValue = $shaMatch.Groups["value"].Value }

            $extension = [System.IO.Path]::GetExtension($filename).ToLowerInvariant()

            $assetRows.Add([PSCustomObject]@{
                SourcePak = $target.SourcePak
                PakRelativePath = $target.RelativePath
                MountPoint = $mountPoint
                InternalPath = $normalizedPath
                Filename = $filename
                Extension = $extension
                Offset = $offsetValue
                SizeBytes = $sizeValue
                CompressedSizeBytes = $compressedValue
                Sha1 = $shaValue
            })
            $entryCount++
        }

        $reportedFileCount = $null
        $countMatch = [regex]::Match(
            $combinedOutput,
            '(?im)LogPakFile:\s*Display:\s*(?<count>\d+)\s+files\s*\('
        )
        if ($countMatch.Success) {
            $reportedFileCount = [int]$countMatch.Groups["count"].Value
        }

        if ($exitCode -eq 0 -and $entryCount -gt 0) {
            $status = "OK"
            $notes = "Listed successfully."
        }
        elseif ($exitCode -ne 0 -and $entryCount -gt 0 -and
                $null -ne $reportedFileCount -and $reportedFileCount -eq $entryCount) {
            $status = "OK_WITH_WARNING"
            $notes = "UnrealPak returned exit code $exitCode, but its final summary reports $reportedFileCount files and the parser captured the same number. The listing count is complete; review raw logs for the nonzero exit."
        }
        elseif ($exitCode -eq 0 -and $entryCount -eq 0) {
            $status = "NO_ENTRIES_PARSED"
            $notes = "UnrealPak exited successfully, but no entry lines matched the parser."
            $overallFailure = $true
        }
        else {
            if ($entryCount -gt 0) {
                $status = "PARTIAL"
                $notes = "UnrealPak returned exit code $exitCode after listing $entryCount entries; its final summary did not verify that count. Treat this index as incomplete."
            }
            else {
                $status = "TOOL_ERROR"
                $notes = "UnrealPak exited with code $exitCode before any entries were parsed."
            }
            if ($toolError.Trim()) {
                $notes += " stderr: " + ($toolError.Trim() -replace '\s+', ' ')
            }
            $overallFailure = $true
        }
    }
    catch {
        $status = "EXCEPTION"
        $notes = $_.Exception.Message
        $overallFailure = $true
    }
    finally {
        if ($process) { $process.Dispose() }
    }

    $saveRaw = $KeepRawLogs -or $status -ne "OK"
    if ($saveRaw) {
        [System.IO.Directory]::CreateDirectory($logsDirectory) | Out-Null
        $rawPath = Join-Path $logsDirectory ($target.SourcePak + "-unrealpak-list.txt")
        $errorPath = Join-Path $logsDirectory ($target.SourcePak + "-unrealpak-stderr.txt")
        [System.IO.File]::WriteAllText($rawPath, $toolOutput, [System.Text.UTF8Encoding]::new($false))
        [System.IO.File]::WriteAllText($errorPath, $toolError, [System.Text.UTF8Encoding]::new($false))
        if ($status -ne "OK") { $notes += " Raw output saved under logs/." }
    }

    $summaryRows.Add([PSCustomObject]@{
        SourcePak = $target.SourcePak
        PakRelativePath = $target.RelativePath
        Status = $status
        ArchiveSizeBytes = [long]$archiveInfo.Length
        IndexedEntries = $entryCount
        MountPoint = $mountPoint
        ExitCode = $exitCode
        Notes = $notes
    })

    Write-Host "  Status: $status; indexed entries: $entryCount; exit code: $exitCode"
}

$csvPath = Join-Path $outputFullPath "fortnite-pak-assets.csv"
$summaryPath = Join-Path $outputFullPath "README.md"

if ($assetRows.Count -gt 0) {
    $assetRows |
        Sort-Object SourcePak, InternalPath |
        Export-Csv -LiteralPath $csvPath -NoTypeInformation -Encoding UTF8
}
else {
    "SourcePak,PakRelativePath,MountPoint,InternalPath,Filename,Extension,Offset,SizeBytes,CompressedSizeBytes,Sha1" |
        Set-Content -LiteralPath $csvPath -Encoding UTF8
}

$summaryLines = New-Object System.Collections.Generic.List[string]
$summaryLines.Add("# Fortnite OT 6.5 PAK asset index")
$summaryLines.Add("")
$summaryLines.Add("Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz')")
$summaryLines.Add("")
$summaryLines.Add("This index lists archive entries only. It does not extract, modify, or redistribute game assets.")
$summaryLines.Add("")
$summaryLines.Add("## Archive results")
$summaryLines.Add("")
$summaryLines.Add("| Source | PAK path (relative to build root) | Status | Archive bytes | Indexed entries | Mount point |")
$summaryLines.Add("|---|---|---|---:|---:|---|")
foreach ($row in $summaryRows) {
    $safeMount = $row.MountPoint -replace '\|', '\|'
    $summaryLines.Add("| $($row.SourcePak) | $($row.PakRelativePath) | $($row.Status) | $($row.ArchiveSizeBytes) | $($row.IndexedEntries) | $safeMount |")
}
$summaryLines.Add("")
$summaryLines.Add("## Files")
$summaryLines.Add("")
$summaryLines.Add("- fortnite-pak-assets.csv contains the combined entry list for both archives.")
if (Test-Path -LiteralPath $logsDirectory) {
    $summaryLines.Add("- logs/ contains raw UnrealPak output for archives that failed, produced no parsed entries, or were requested with -KeepRawLogs.")
}
else {
    $summaryLines.Add("- Raw tool logs were not retained because both archives completed successfully. Use -KeepRawLogs to retain them on the next run.")
}
$summaryLines.Add("")
$summaryLines.Add("## Important interpretation notes")
$summaryLines.Add("")
$summaryLines.Add("- root refers to FortniteGame/Content/Paks/FortniteGame-WindowsClient.pak.")
$summaryLines.Add("- lyseb-install refers to .lysEB/Install/FortniteGame/Content/Paks/FortniteGame-WindowsClient.pak.")
$summaryLines.Add("- Both archives are indexed separately. Do not remove or ignore the .lysEB archive.")
$summaryLines.Add("- Internal paths are the paths reported by UnrealPak, normalized to forward slashes. The mount point is recorded separately.")
$summaryLines.Add("- A successful listing is not the same as extracting or validating every asset.")
$summaryLines.Add("- If an archive is encrypted, UnrealPak may require an authorized key configuration for this build. This script does not attempt to bypass encryption.")
$summaryLines.Add("")
$summaryLines.Add("## Totals")
$summaryLines.Add("")
$completedCount = @($summaryRows | Where-Object { $_.Status -in @('OK', 'OK_WITH_WARNING') }).Count
$warningCount = @($summaryRows | Where-Object { $_.Status -eq 'OK_WITH_WARNING' }).Count
$partialCount = @($summaryRows | Where-Object { $_.Status -eq 'PARTIAL' }).Count
$failedCount = @($summaryRows | Where-Object { $_.Status -notin @('OK', 'OK_WITH_WARNING', 'PARTIAL') }).Count
$summaryLines.Add("- Parsed entries: **$($assetRows.Count)**")
$summaryLines.Add("- Archives completed (including verified listings with warnings): **$completedCount / $($summaryRows.Count)**")
$summaryLines.Add("- Completed with warnings: **$warningCount**")
$summaryLines.Add("- Archives partial: **$partialCount**")
$summaryLines.Add("- Archives failed: **$failedCount**")
$summaryLines.Add("")

[System.IO.File]::WriteAllLines($summaryPath, $summaryLines, [System.Text.UTF8Encoding]::new($false))

Write-Host ""
Write-Host "PAK index written to: $outputFullPath"
Write-Host "Combined CSV: $csvPath"
Write-Host "Summary: $summaryPath"
Write-Host "Total parsed entries: $($assetRows.Count)"

if ($overallFailure) {
    Write-Warning "One or more archives could not be indexed completely. Review pak-index\README.md and pak-index\logs\."
}
