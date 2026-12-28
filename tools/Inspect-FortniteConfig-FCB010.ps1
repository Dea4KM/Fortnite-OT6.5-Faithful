[CmdletBinding()]
param(
    [string]$WorkbenchRoot = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Fortnite-OT6.5-Workbench\FCB-009-20261228-041941'),
    [string]$ReportDirectory = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Fortnite-Research-Reports'),
    [ValidateRange(20,1000)][int]$MaxMatches = 220
)

$ErrorActionPreference = 'Stop'
$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$reportPath = Join-Path $ReportDirectory "Fortnite-Configuration-Inspection-FCB-010-$timestamp.md"
$null = New-Item -ItemType Directory -Path $ReportDirectory -Force

$inputs = @(
    [pscustomobject]@{ RelativePath = 'FortniteGame\FortniteGame.uproject'; Kind = 'JSON' },
    [pscustomobject]@{ RelativePath = 'FortniteGame\Plugins\OnlineGameplayFramework\OnlineGameplayFramework.uplugin'; Kind = 'JSON' },
    [pscustomobject]@{ RelativePath = 'FortniteGame\Plugins\Social\Social.uplugin'; Kind = 'JSON' },
    [pscustomobject]@{ RelativePath = 'Engine\Config\BaseEngine.ini'; Kind = 'INI' },
    [pscustomobject]@{ RelativePath = 'FortniteGame\Config\DefaultEngine.ini'; Kind = 'INI' },
    [pscustomobject]@{ RelativePath = 'FortniteGame\Config\DefaultGame.ini'; Kind = 'INI' }
)

$sectionPattern = '(?i)(OnlineSubsystem|Mcp|NetDriver|Network|Beacon|GameMapsSettings|GameEngine|GameSession|GameMode|GameInstance|URL|Server|Http|Party|Matchmaking)'
$keyPattern = '(?i)(NetDriver|NetConnection|Beacon|OnlineSubsystem|Mcp|Service|Tracker|GameMode|GameInstance|GameSession|DefaultServer|DefaultMap|ServerDefaultMap|Listen|Port|Matchmaking|Party|Backend|Http|Url|Travel|Connection|Driver|Endpoint|Address|Login|Auth|bIsServer|Dedicated|Athena|Zone|Playlist|BuildId|Version)'
$secretPattern = '(?i)([^=]*(?:password|passwd|secret|token|api[_-]?key|private[_-]?key|authorization)[^=]*)='
$report = New-Object 'System.Collections.Generic.List[string]'
$report.Add('# FCB-010 Configuration and Module Triage')
$report.Add('')
$report.Add('- Timestamp (local, ISO 8601): ' + (Get-Date).ToString('o'))
$report.Add('- PowerShell: ' + $PSVersionTable.PSVersion.ToString())
$report.Add('- Scope: three JSON descriptors and three INI files from the verified FCB-009 workbench.')
$report.Add('- Mode: read-only inspection; no game files are modified.')
$report.Add('- Match limit: ' + $MaxMatches + ' configuration lines across all INI files.')
$report.Add('')

$missing = @()
foreach ($sourceFile in $inputs) {
    $fullPath = Join-Path $WorkbenchRoot $sourceFile.RelativePath
    if (!(Test-Path -LiteralPath $fullPath -PathType Leaf)) { $missing += $sourceFile.RelativePath }
}
if ($missing.Count -gt 0) {
    throw ('Missing expected FCB-009 extracted file(s): ' + ($missing -join ', ') + '. Check -WorkbenchRoot.')
}

$report.Add('## Input file identity')
$report.Add('')
foreach ($sourceFile in $inputs) {
    $fullPath = Join-Path $WorkbenchRoot $sourceFile.RelativePath
    $item = Get-Item -LiteralPath $fullPath
    $hash = (Get-FileHash -LiteralPath $fullPath -Algorithm SHA256).Hash
    $report.Add(('- {0} | {1} bytes | SHA-256 `{2}`' -f $sourceFile.RelativePath.Replace('\','/'), $item.Length, $hash))
}
$report.Add('')

foreach ($sourceFile in ($inputs | Where-Object { $_.Kind -eq 'JSON' })) {
    $fullPath = Join-Path $WorkbenchRoot $sourceFile.RelativePath
    $report.Add('## Descriptor: ' + $sourceFile.RelativePath.Replace('\','/'))
    $report.Add('')
    try {
        $raw = [System.IO.File]::ReadAllText($fullPath)
        $safeRaw = [regex]::Replace($raw, '(?i)("[^"]*(?:password|passwd|secret|token|api[_-]?key|private[_-]?key|authorization)[^"]*"\s*:\s*)("[^"]*"|[^,}\r\n]+)', '$1"[REDACTED]"')
        $safeRaw = [regex]::Replace($safeRaw, '(?i)([?&](?:access_token|token|api_key|key|secret|password)=)[^&"\s]+', '$1[REDACTED]')
        $parsed = ConvertFrom-Json -InputObject $safeRaw
        $json = ConvertTo-Json -InputObject $parsed -Depth 20
        $report.Add('```json')
        foreach ($line in ($json -split "`r?`n")) { $report.Add($line) }
        $report.Add('```')
    } catch {
        $report.Add('JSON parse failed: ' + $_.Exception.Message)
    }
    $report.Add('')
}

$matchCount = 0
$matchCounts = @()
$truncated = $false
foreach ($sourceFile in ($inputs | Where-Object { $_.Kind -eq 'INI' })) {
    $fullPath = Join-Path $WorkbenchRoot $sourceFile.RelativePath
    $lines = [System.IO.File]::ReadAllLines($fullPath)
    $section = ''
    $fileMatches = 0
    $report.Add('## INI candidates: ' + $sourceFile.RelativePath.Replace('\','/'))
    $report.Add('')
    $report.Add('Relevant section headers:')
    $sections = New-Object 'System.Collections.Generic.List[string]'
    foreach ($line in $lines) {
        if ($line -match '^\s*\[(.+?)\]\s*$') {
            $name = $Matches[1]
            if ($name -match $sectionPattern -and !$sections.Contains($name)) { $sections.Add($name) }
        }
    }
    if ($sections.Count -eq 0) { $report.Add('- (none matched)') }
    else { foreach ($name in $sections) { $report.Add('- [' + $name + ']') } }
    $report.Add('')
    $report.Add('Matching settings with source line numbers:')
    $report.Add('')
    for ($i = 0; $i -lt $lines.Length; $i++) {
        $line = $lines[$i]
        if ($line -match '^\s*\[(.+?)\]\s*$') { $section = $Matches[1]; continue }
        $trimmed = $line.Trim()
        if (!$trimmed -or $trimmed.StartsWith(';') -or $trimmed.StartsWith('#')) { continue }
        $inRelevantSection = ($section -match $sectionPattern)
        $relevantKey = ($line -match $keyPattern)
        if ($inRelevantSection -or $relevantKey) {
            if ($matchCount -ge $MaxMatches) { $truncated = $true; break }
            $safeLine = $line.Trim()
            if ($safeLine -match $secretPattern) { $safeLine = ($safeLine -replace '=.*$', '= [REDACTED]') }
            $safeLine = [regex]::Replace($safeLine, '(?i)([?&](?:access_token|token|api_key|key|secret|password)=)[^&\s]+', '$1[REDACTED]')
            if ($safeLine.Length -gt 500) { $safeLine = $safeLine.Substring(0,500) + ' [TRUNCATED]' }
            $report.Add(('- L{0} [{1}] {2}' -f ($i + 1), $section, $safeLine))
            $matchCount++
            $fileMatches++
        }
    }
    $matchCounts += ('- {0}: {1} matching line(s)' -f $sourceFile.RelativePath.Replace('\','/'), $fileMatches)
    $report.Add('')
    if ($truncated) { $report.Add('Global line limit reached; remaining INI candidates were not emitted. Increase -MaxMatches and rerun if this truncation matters.'); $report.Add(''); break }
}

$report.Add('## Match counts')
$report.Add('')
foreach ($entry in $matchCounts) { $report.Add($entry) }
$report.Add('')
$report.Add('## Interpretation limits')
$report.Add('')
$report.Add('- This is a keyword/section triage report, not a complete semantic interpretation of every setting.')
$report.Add('- Absence of a matching line does not prove a feature or module is absent.')
$report.Add('- URL values are retained where useful; common credential-like keys and URL query secrets are redacted. Review the report before uploading it.')
$report.Add('- The binary dedicated map asset is intentionally excluded.')
$report.Add('')

$encoding = [System.Text.UTF8Encoding]::new($false)
[System.IO.File]::WriteAllLines($reportPath, $report, $encoding)
$reportHash = (Get-FileHash -LiteralPath $reportPath -Algorithm SHA256).Hash
Write-Output 'FCB-010 inspection report created.'
Write-Output ('Report: ' + $reportPath)
Write-Output ('Report size: ' + (Get-Item -LiteralPath $reportPath).Length + ' bytes')
Write-Output ('Report SHA-256: ' + $reportHash)
Write-Output ('INI candidate lines: ' + $matchCount + ($(if ($truncated) { ' (truncated at configured limit)' } else { '' })))
Write-Output 'The report was saved to disk; no long configuration dump was written to the console.'