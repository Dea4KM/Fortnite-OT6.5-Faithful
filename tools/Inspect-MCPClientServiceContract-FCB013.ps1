[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$ClientRoot,
    [string]$WorkbenchRoot,
    [string]$ReportDirectory = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Fortnite-Research-Reports'),
    [ValidateRange(32,256)][int]$MaxStringScanMiB = 96,
    [ValidateRange(50,1000)][int]$MaxConfigLines = 350,
    [ValidateRange(50,600)][int]$MaxBinaryStrings = 300
)
$ErrorActionPreference = 'Stop'
$ClientRoot = (Resolve-Path -LiteralPath $ClientRoot).Path.TrimEnd('\')
$versionPath = Join-Path $ClientRoot 'Engine\Build\Build.version'
if (!(Test-Path -LiteralPath $versionPath -PathType Leaf)) { throw 'Build.version not found. ClientRoot must be the main client root.' }
$build = Get-Content -LiteralPath $versionPath -Raw | ConvertFrom-Json
if ($build.MajorVersion -ne 4 -or $build.MinorVersion -ne 12 -or $build.PatchVersion -ne 0 -or $build.Changelist -ne 2870186) { throw 'Wrong build layer. Expected UE 4.12.0 / CL 2870186.' }

$binaryRelative = 'FortniteGame\Binaries\Win32\FortniteClient-Win64-Shipping.exe'
$binaryPath = Join-Path $ClientRoot $binaryRelative
if (!(Test-Path -LiteralPath $binaryPath -PathType Leaf)) { throw 'Main shipping client executable not found.' }
$binaryItem = Get-Item -LiteralPath $binaryPath
$binaryHash = (Get-FileHash -LiteralPath $binaryPath -Algorithm SHA256).Hash
if ($binaryItem.Length -ne [int64]50140608 -or $binaryHash -ne 'FF41A6CFEB4FD6E72959D9FDF3BA9E031259832432713E12B21CF3F2E4C528A6') {
    throw 'Shipping client identity mismatch; expected the FCB-011/012 verified CL2870186 executable.'
}
if ($binaryItem.Length -gt ([int64]$MaxStringScanMiB * 1MB)) { throw 'Client PE exceeds the configured string-scan cap. Increase the cap only after checking available memory.' }

$expectedInputs = @(
    [pscustomobject]@{ Path='Engine\Config\BaseEngine.ini'; Length=189789; Hash='8EDBD741D76296E5E83574EB35C4B2F2466941E4AEED2C8515E792436381F205' },
    [pscustomobject]@{ Path='FortniteGame\Config\DefaultEngine.ini'; Length=61636; Hash='F2345F536903BB8CB0D8400B66589427F9534D5D15740C3F7BABED69DB012D40' },
    [pscustomobject]@{ Path='FortniteGame\Config\DefaultGame.ini'; Length=39644; Hash='47D36F34B513F12F328D8CF575506DB4C394D3B4F793D92A39B7176C7453DAC8' }
)
$configFiles = @()
$configStatus = 'Not scanned: original FCB-009 workbench was not found or was not supplied.'
if ([string]::IsNullOrWhiteSpace($WorkbenchRoot)) {
    $defaultWorkbench = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Fortnite-OT6.5-Workbench\FCB-009-20261228-041941'
    if (Test-Path -LiteralPath $defaultWorkbench -PathType Container) { $WorkbenchRoot = $defaultWorkbench }
}
if (![string]::IsNullOrWhiteSpace($WorkbenchRoot)) {
    if (!(Test-Path -LiteralPath $WorkbenchRoot -PathType Container)) {
        throw ('The explicitly supplied WorkbenchRoot does not exist: ' + $WorkbenchRoot)
    }
    $WorkbenchRoot = (Resolve-Path -LiteralPath $WorkbenchRoot).Path.TrimEnd('\')
    foreach ($expected in $expectedInputs) {
        $path = Join-Path $WorkbenchRoot $expected.Path
        if (!(Test-Path -LiteralPath $path -PathType Leaf)) { throw ('Missing FCB-009 input: ' + $expected.Path) }
        $item = Get-Item -LiteralPath $path
        $hash = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
        if ($item.Length -ne [int64]$expected.Length -or $hash -ne $expected.Hash) {
            throw ('FCB-009 input identity mismatch: ' + $expected.Path)
        }
        $configFiles += [pscustomobject]@{ RelativePath=$expected.Path.Replace('\','/'); FullPath=$path; Length=$item.Length; Hash=$hash }
    }
    $configStatus = 'Scanned: all three FCB-009 INI inputs passed their recorded size and SHA-256 identity checks.'
}

$report = New-Object 'System.Collections.Generic.List[string]'
$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$reportPath = Join-Path $ReportDirectory ('Fortnite-MCP-Service-Contract-FCB-013-' + $timestamp + '.md')
$report.Add('# FCB-013 MCP Client Service-Contract Investigation')
$report.Add('')
$report.Add('- Timestamp (local, ISO 8601): ' + (Get-Date).ToString('o'))
$report.Add('- PowerShell: ' + $PSVersionTable.PSVersion.ToString())
$report.Add('- Verified build: UE 4.12.0 / CL 2870186 / ' + $build.BranchName)
$report.Add('- Client PE: ' + $binaryRelative.Replace('\','/') + ' | ' + $binaryItem.Length + ' bytes | SHA-256 ' + $binaryHash)
$report.Add('- Scope: pinned client PE; FCB-009 INI inputs are optional and are scanned only when the original workbench is available.')
$report.Add('- Read-only. No executable launched, no network request, no PAK opened, no file modified.')
$report.Add('')
$report.Add('## Configuration input identity')
$report.Add('')
$report.Add('- FCB-009 config status: ' + $configStatus)
foreach ($file in $configFiles) { $report.Add(('- {0} | {1} bytes | SHA-256 {2}' -f $file.RelativePath,$file.Length,$file.Hash)) }
if ($configFiles.Count -eq 0) { $report.Add('- No config files were re-read in this run; refer to the archived FCB-010 report for previously verified settings.') }
$report.Add('')

function Protect-ConfigLine([string]$Value) {
    $safe = $Value.Trim()
    if ($safe -match '(?i)^\s*[^=]*(password|passwd|secret|token|api[_-]?key|private[_-]?key|authorization)[^=]*=') { $safe = ($safe -replace '=.*$','= [REDACTED]') }
    $safe = [regex]::Replace($safe,'(?i)([?&](?:access_token|token|api_key|key|secret|password|authorization|code)=)[^&\s]+','$1[REDACTED]')
    $safe = [regex]::Replace($safe,'(?i)(bearer\s+)[A-Za-z0-9._~+/-]+=*','$1[REDACTED]')
    $safe = [regex]::Replace($safe,'(?i)(https?://)[^/@\s]+@','$1[REDACTED]@')
    if ($safe.Length -gt 500) { $safe = $safe.Substring(0,500) + ' [TRUNCATED]' }
    return $safe
}
$sectionPattern = '(?i)(OnlineSubsystem|Mcp|HTTP|URL|Analytics|PurchaseFlow|GameInstance|GameSession|Matchmaking|Party|Beacon|GameMapsSettings)'
$keyPattern = '(?i)(Mcp|OnlineSubsystem|Url|Uri|Host|Domain|Server|Service|Endpoint|Auth|Login|Identity|Session|Profile|Account|Matchmaking|Xmpp|Notification|Catalog|Store|Http|BuildId|Version|Redirect|Beacon|Listen|Port|Travel|Command|Backend|Platform|APIServer|WebURL|(?:^|\s)(?:CI|GameDev|Stage|Prod)=)'
$report.Add('## Relevant configuration lines')
$report.Add('')
if ($configFiles.Count -eq 0) { $report.Add('- Skipped because the FCB-009 workbench was unavailable. Existing configuration evidence remains in reports/Fortnite-Configuration-Inspection-FCB-010-20261228-043218.md.') }
$configCount = 0
$configTruncated = $false
foreach ($file in $configFiles) {
    $lines = [System.IO.File]::ReadAllLines($file.FullPath)
    $section = ''
    for ($i=0; $i -lt $lines.Length; $i++) {
        $line = $lines[$i]
        if ($line -match '^\s*\[(.+?)\]\s*$') { $section = $Matches[1]; continue }
        $trim = $line.Trim()
        if (!$trim -or $trim.StartsWith(';') -or $trim.StartsWith('#')) { continue }
        if (($section -match $sectionPattern) -or ($trim -match $keyPattern)) {
            if ($configCount -ge $MaxConfigLines) { $configTruncated = $true; break }
            $report.Add(('- {0}:L{1} [{2}] {3}' -f $file.RelativePath,($i+1),$section,(Protect-ConfigLine $trim)))
            $configCount++
        }
    }
    if ($configTruncated) { break }
}
if ($configTruncated) { $report.Add(('Output capped at {0} configuration lines.' -f $MaxConfigLines)) }
$report.Add('')
$report.Add('## Binary string candidates')
$report.Add('')
$script:FCB013Pattern = '(?i)(https?://|/api/|\bmcp|onlineidentity|onlinesession|onlinegameaccess|onlinestore|profile|account|catalog|storefront|matchmaking|xmpp|notification|base.?url|service.?url|endpoint|oauth|authorization|login|clientcommand|dedicatedservercommand|service.?tracker|backend|FortGameInstance|FortMcp|[a-z0-9-]+(?:\.[a-z0-9-]+)+\.(?:com|net|org|io|gg)\b)'
$script:FCB013Records = @{}
function Add-FCB013String([string]$Value,[long]$Offset,[string]$EncodingName) {
    $safe = $Value -replace '[\x00-\x1F]+',' '
    $safe = [regex]::Replace($safe,'(?i)\b[A-Z]:\\(?:[^\\\s]+\\)+([^\\\s]+)','[REDACTED_PATH]\$1')
    $safe = [regex]::Replace($safe,'(?i)(https?://)[^/@\s]+@','$1[REDACTED]@')
    $safe = [regex]::Replace($safe,'(?i)(https?://[^\s?#]+)\?[^\s#]*','$1?[QUERY REDACTED]')
    $safe = [regex]::Replace($safe,'(?i)(\?)[^\s]*','$1[QUERY REDACTED]')
    $safe = [regex]::Replace($safe,'(?i)(bearer\s+)[A-Za-z0-9._~+/-]+=*','$1[REDACTED]')
    $safe = [regex]::Replace($safe,'\beyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\b','[JWT REDACTED]')
    $safe = $safe.Replace('|','/')
    $safe = $safe.Trim()
    if (!$safe -or $safe -notmatch $script:FCB013Pattern) { return }
    if ($safe.Length -gt 300) { $safe = $safe.Substring(0,300) + ' [TRUNCATED]' }
    $key = $safe.ToLowerInvariant()
    if (!$script:FCB013Records.ContainsKey($key)) {
        $priority = 3
        if ($safe -match '(?i)https?://') { $priority = 0 }
        elseif ($safe -match '(?i)/api/') { $priority = 1 }
        elseif ($safe -match '(?i)(base.?url|service.?url|endpoint|commandurl|auth|oauth|login)') { $priority = 2 }
        $script:FCB013Records[$key] = [pscustomobject]@{ Value=$safe; Count=0; Encodings=@{}; Offsets=(New-Object 'System.Collections.Generic.List[string]'); Priority=$priority }
    }
    $record = $script:FCB013Records[$key]
    $record.Count = [int]$record.Count + 1
    $record.Encodings[$EncodingName] = $true
    if ($record.Offsets.Count -lt 5) { $record.Offsets.Add(('{0}:{1}' -f $EncodingName,$Offset)) }
}
$bytes = [System.IO.File]::ReadAllBytes($binaryPath)
$ascii = [System.Text.Encoding]::ASCII.GetString($bytes)
foreach ($match in [regex]::Matches($ascii,'[\x20-\x7E]{6,}')) {
    Add-FCB013String $match.Value ([int64]$match.Index) 'ASCII'
}
$wide = [System.Text.Encoding]::Unicode.GetString($bytes)
$zero = [string][char]0
foreach ($match in [regex]::Matches($wide,'(?:[\x20-\x7E]\x00){6,}')) {
    Add-FCB013String ($match.Value.Replace($zero,'')) ([int64]($match.Index * 2)) 'UTF-16LE'
}
$bytes = $null
$ascii = $null
$wide = $null
$records = @($script:FCB013Records.Values | Sort-Object -Property Priority,@{Expression='Count';Descending=$true},Value)
$report.Add(('- Unique matching strings: {0}; emitted maximum: {1}.' -f $records.Count,$MaxBinaryStrings))
if ($records.Count -eq 0) { $report.Add('- No strings matched the configured patterns.') }
else {
    $shown = 0
    foreach ($record in ($records | Select-Object -First $MaxBinaryStrings)) {
        $encodings = @($record.Encodings.Keys | Sort-Object) -join ', '
        $report.Add(('- {0} | occurrences: {1} | encoding(s): {2} | offsets: {3}' -f $record.Value,$record.Count,$encodings,($record.Offsets -join ', ')))
        $shown++
    }
    if ($records.Count -gt $shown) { $report.Add(('Output capped; {0} additional unique strings omitted.' -f ($records.Count-$shown))) }
}
$report.Add('')
$report.Add('## Interpretation limits')
$report.Add('')
$report.Add('- PE strings are printable ASCII/UTF-16LE runs only; no disassembly, call-site resolution, reflection lookup, or runtime tracing is performed.')
$report.Add('- An absolute URL string may belong to analytics, purchasing, platform integrations, diagnostics, or another unrelated subsystem. It is not labelled as the MCP base without code-path evidence.')
$report.Add('- Config status: ' + $configStatus + ' The report uses relative paths and does not print the absolute client/workbench roots.')
$report.Add('- The tool does not inspect process command lines, registry, environment variables, launcher state, local saves, logs, credentials, tokens, PAKs, or cooked assets.')
$report.Add('- No executable is launched, no service is contacted, and no API implementation is performed.')
$report.Add('')
$null = New-Item -ItemType Directory -Path $ReportDirectory -Force
$utf8 = [System.Text.UTF8Encoding]::new($false)
[System.IO.File]::WriteAllLines($reportPath,$report,$utf8)
$reportHash = (Get-FileHash -LiteralPath $reportPath -Algorithm SHA256).Hash
Write-Output 'FCB-013 report created.'
Write-Output ('Report: ' + $reportPath)
Write-Output ('Report size: ' + (Get-Item -LiteralPath $reportPath).Length + ' bytes')
Write-Output ('Report SHA-256: ' + $reportHash)
Write-Output ('Unique matching binary strings: ' + $records.Count)
Write-Output ('Configuration inputs: ' + $configStatus)
Write-Output ('Configuration candidate lines: ' + $configCount + $(if ($configTruncated) { ' (truncated)' } else { '' }))
Write-Output 'No executable was launched and no network request was made.'
