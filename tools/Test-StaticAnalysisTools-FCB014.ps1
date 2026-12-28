[CmdletBinding()]
param(
    [string[]]$AdditionalSearchRoot = @(),
    [string]$ReportDirectory = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Fortnite-Research-Reports')
)

$ErrorActionPreference = 'Stop'
$script:FoundTools = New-Object 'System.Collections.Generic.List[object]'
$script:SearchRoots = New-Object 'System.Collections.Generic.List[object]'
$script:CandidateDirectories = New-Object 'System.Collections.Generic.List[object]'

function ConvertTo-ReportPath([string]$Path) {
    if ([string]::IsNullOrWhiteSpace($Path)) { return $Path }
    $profile = [Environment]::GetFolderPath('UserProfile')
    if ($profile -and $Path.StartsWith($profile,[System.StringComparison]::OrdinalIgnoreCase)) {
        return '%USERPROFILE%' + $Path.Substring($profile.Length)
    }
    return [regex]::Replace($Path,'(?i)\\Users\\[^\\]+','C:\Users\[REDACTED]')
}

function Add-SearchRoot([string]$Label,[string]$Path,[bool]$Required = $false) {
    if ([string]::IsNullOrWhiteSpace($Path)) { return }
    if (!(Test-Path -LiteralPath $Path -PathType Container)) {
        if ($Required) { throw ('Additional search root does not exist: ' + $Path) }
        return
    }
    foreach ($root in $script:SearchRoots) {
        if ($root.Path -eq $Path) { return }
    }
    $script:SearchRoots.Add([pscustomobject]@{Label=$Label;Path=$Path})
}

function Add-ToolRecord([string]$Group,[string]$Tool,[string]$Path,[string]$Discovery) {
    if (!(Test-Path -LiteralPath $Path -PathType Leaf)) { return }
    $resolvedPath = (Resolve-Path -LiteralPath $Path).Path
    foreach ($existing in $script:FoundTools) {
        if ($existing.Path -eq $resolvedPath) { return }
    }
    $version = 'Not available from file metadata'
    try {
        $info = [System.Diagnostics.FileVersionInfo]::GetVersionInfo($resolvedPath)
        if ($info.ProductVersion) { $version = $info.ProductVersion }
        elseif ($info.FileVersion) { $version = $info.FileVersion }
    } catch {}
    $script:FoundTools.Add([pscustomobject]@{
        Group=$Group
        Tool=$Tool
        Path=$resolvedPath
        Discovery=$Discovery
        Version=$version
    })
}

# PATH checks do not execute the discovered applications.
$commandNames = @(
    'ghidraRun','analyzeHeadless',
    'rizin','rz-bin','radare2','rabin2',
    'ida','ida64','idat','idat64',
    'binaryninja','retdec-decompiler',
    'llvm-objdump','llvm-readobj','objdump','dumpbin',
    'java'
)
foreach ($name in $commandNames) {
    $commands = @(Get-Command -Name $name -CommandType Application -ErrorAction SilentlyContinue)
    foreach ($command in $commands) {
        $toolGroup = 'Support'
        if ($name -match '^(ghidraRun|analyzeHeadless)$') { $toolGroup = 'Ghidra' }
        elseif ($name -match '^(rizin|rz-bin|radare2|rabin2)$') { $toolGroup = 'Rizin / radare2' }
        elseif ($name -match '^(ida|ida64|idat|idat64)$') { $toolGroup = 'IDA' }
        elseif ($name -eq 'binaryninja') { $toolGroup = 'Binary Ninja' }
        elseif ($name -eq 'retdec-decompiler') { $toolGroup = 'RetDec' }
        elseif ($name -match '^(llvm-objdump|llvm-readobj)$') { $toolGroup = 'LLVM' }
        elseif ($name -eq 'objdump') { $toolGroup = 'GNU binutils' }
        elseif ($name -eq 'dumpbin') { $toolGroup = 'Microsoft tools' }
        elseif ($name -eq 'java') { $toolGroup = 'Java runtime' }
        $commandPath = $command.Source
        if (!$commandPath) { $commandPath = $command.Path }
        if ($commandPath) { Add-ToolRecord $toolGroup $name $commandPath 'PATH command' }
    }
}

# Known roots: inspect only their immediate child directories. No recursive drive scan.
Add-SearchRoot 'Program Files' $env:ProgramFiles
Add-SearchRoot 'Program Files (x86)' ([Environment]::GetEnvironmentVariable('ProgramFiles(x86)'))
if ($env:LOCALAPPDATA) { Add-SearchRoot 'LocalAppData Programs' (Join-Path $env:LOCALAPPDATA 'Programs') }
if ($env:USERPROFILE) { Add-SearchRoot 'User Tools' (Join-Path $env:USERPROFILE 'Tools') }
Add-SearchRoot 'C:\Tools' 'C:\Tools'
Add-SearchRoot 'C:\Ghidra' 'C:\Ghidra'

$additionalIndex = 0
foreach ($rootPath in $AdditionalSearchRoot) {
    $additionalIndex++
    Add-SearchRoot ('Additional root ' + $additionalIndex) $rootPath $true
}

foreach ($root in $script:SearchRoots) {
    $script:CandidateDirectories.Add([pscustomobject]@{Path=$root.Path;Discovery=($root.Label + ' root')})
    try {
        $children = [System.IO.Directory]::GetDirectories($root.Path)
        foreach ($child in $children) {
            $leaf = Split-Path -Leaf $child
            if ($leaf -match '(?i)^(ghidra|rizin|radare2|ida|binary.?ninja|retdec|llvm|mingw|msys2?)') {
                $script:CandidateDirectories.Add([pscustomobject]@{Path=$child;Discovery=($root.Label + ' immediate child')})
            }
        }
    } catch {}
}

$candidates = @(
    [pscustomobject]@{Group='Ghidra';Tool='Ghidra launcher';Relative='ghidraRun.bat'},
    [pscustomobject]@{Group='Ghidra';Tool='Ghidra headless analyzer';Relative='support\analyzeHeadless.bat'},
    [pscustomobject]@{Group='Rizin / radare2';Tool='rizin';Relative='rizin.exe'},
    [pscustomobject]@{Group='Rizin / radare2';Tool='rizin';Relative='bin\rizin.exe'},
    [pscustomobject]@{Group='Rizin / radare2';Tool='rz-bin';Relative='rz-bin.exe'},
    [pscustomobject]@{Group='Rizin / radare2';Tool='rz-bin';Relative='bin\rz-bin.exe'},
    [pscustomobject]@{Group='Rizin / radare2';Tool='radare2';Relative='radare2.exe'},
    [pscustomobject]@{Group='Rizin / radare2';Tool='radare2';Relative='bin\radare2.exe'},
    [pscustomobject]@{Group='Rizin / radare2';Tool='rabin2';Relative='rabin2.exe'},
    [pscustomobject]@{Group='Rizin / radare2';Tool='rabin2';Relative='bin\rabin2.exe'},
    [pscustomobject]@{Group='IDA';Tool='IDA GUI';Relative='ida.exe'},
    [pscustomobject]@{Group='IDA';Tool='IDA 64-bit GUI';Relative='ida64.exe'},
    [pscustomobject]@{Group='IDA';Tool='IDA text interface';Relative='idat.exe'},
    [pscustomobject]@{Group='IDA';Tool='IDA 64-bit text interface';Relative='idat64.exe'},
    [pscustomobject]@{Group='Binary Ninja';Tool='Binary Ninja';Relative='binaryninja.exe'},
    [pscustomobject]@{Group='RetDec';Tool='RetDec decompiler';Relative='retdec-decompiler.exe'},
    [pscustomobject]@{Group='RetDec';Tool='RetDec decompiler';Relative='bin\retdec-decompiler.exe'},
    [pscustomobject]@{Group='LLVM';Tool='LLVM objdump';Relative='llvm-objdump.exe'},
    [pscustomobject]@{Group='LLVM';Tool='LLVM objdump';Relative='bin\llvm-objdump.exe'},
    [pscustomobject]@{Group='LLVM';Tool='LLVM PE reader';Relative='llvm-readobj.exe'},
    [pscustomobject]@{Group='LLVM';Tool='LLVM PE reader';Relative='bin\llvm-readobj.exe'},
    [pscustomobject]@{Group='GNU binutils';Tool='GNU objdump';Relative='objdump.exe'},
    [pscustomobject]@{Group='GNU binutils';Tool='GNU objdump';Relative='bin\objdump.exe'},
    [pscustomobject]@{Group='GNU binutils';Tool='GNU nm';Relative='nm.exe'},
    [pscustomobject]@{Group='GNU binutils';Tool='GNU nm';Relative='bin\nm.exe'}
)
foreach ($directory in $script:CandidateDirectories) {
    foreach ($candidate in $candidates) {
        $candidatePath = Join-Path $directory.Path $candidate.Relative
        Add-ToolRecord $candidate.Group $candidate.Tool $candidatePath $directory.Discovery
    }
}

$report = New-Object 'System.Collections.Generic.List[string]'
$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$reportPath = Join-Path $ReportDirectory ('Fortnite-Static-Analysis-Tool-Inventory-FCB-014-' + $timestamp + '.md')
$report.Add('# FCB-014 Static-Analysis Tool Inventory')
$report.Add('')
$report.Add('- Timestamp (local, ISO 8601): ' + (Get-Date).ToString('o'))
$report.Add('- PowerShell: ' + $PSVersionTable.PSVersion.ToString())
$report.Add('- Operation: read-only tool discovery for offline analysis of the verified main-root x86 PE.')
$report.Add('- No discovered executable was launched; no game file was opened; no network request was made.')
$report.Add('')
$report.Add('## Search scope')
$report.Add('')
$report.Add('- PATH: checked the command names listed below with Get-Command -CommandType Application.')
$report.Add('- Install roots: checked only immediate child directory names under Program Files, Program Files (x86), LocalAppData Programs, User Tools, C:\Tools, C:\Ghidra, and any explicitly supplied AdditionalSearchRoot.')
$report.Add('- Candidate executable files: checked only known filenames at the candidate directory root or documented one-level subpaths.')
$report.Add('- No recursive directory scan, registry query, package-manager query, installation, PATH change, or version command execution was performed.')
foreach ($root in $script:SearchRoots) {
    $report.Add(('- Search root: {0} | {1}' -f $root.Label,(ConvertTo-ReportPath $root.Path)))
}
$report.Add('')
$report.Add('## PATH command checks')
$report.Add('')
$report.Add('- ' + ($commandNames -join ', '))
$report.Add('')
$report.Add('## Discovered tools')
$report.Add('')
if ($script:FoundTools.Count -eq 0) {
    $report.Add('- No matching command or candidate executable was found in the checked locations.')
} else {
    foreach ($tool in ($script:FoundTools | Sort-Object Group,Tool,Path)) {
        $report.Add(('- {0} | {1} | version metadata: {2} | discovery: {3} | path: {4}' -f $tool.Group,$tool.Tool,$tool.Version,$tool.Discovery,(ConvertTo-ReportPath $tool.Path)))
    }
}
$report.Add('')
$report.Add('## Interpretation')
$report.Add('')
if (@($script:FoundTools | Where-Object { $_.Group -in @('Ghidra','Rizin / radare2','IDA','Binary Ninja','RetDec') }).Count -gt 0) {
    $report.Add('- At least one full disassembly/decompilation tool candidate was found. The next step is to verify the exact tool build and whether it can import the pinned x86 PE, without launching or analyzing it during this inventory.')
} elseif (@($script:FoundTools | Where-Object { $_.Group -in @('LLVM','GNU binutils','Microsoft tools') }).Count -gt 0) {
    $report.Add('- Only lower-level PE inspection/disassembly candidates were found among the detected tools. A suitable full disassembler may still be installed outside the checked locations.')
} else {
    $report.Add('- No full disassembler was identified in the checked locations. This is not proof that none is installed; custom folders outside the search scope were not scanned.')
}
$report.Add('- The main target is a 32-bit x86 PE. Any selected tool must support 32-bit Windows PE input.')
$report.Add('')
$report.Add('## Safety and next step')
$report.Add('')
$report.Add('- This inventory does not inspect the Fortnite executable or any proprietary game data.')
$report.Add('- It does not read registry settings, local saves, logs, credentials, tokens, or process command lines.')
$report.Add('- Review the report before uploading it. User-profile path prefixes are replaced with %USERPROFILE%.')
$report.Add('- Based on the discovered tool inventory, select a suitable disassembler and prepare a separate hash-pinned FCB-014 static-analysis pass for MCP URL property references.')
$report.Add('')
$null = New-Item -ItemType Directory -Path $ReportDirectory -Force
$utf8 = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllLines($reportPath,$report,$utf8)
$reportHash = (Get-FileHash -LiteralPath $reportPath -Algorithm SHA256).Hash
Write-Output 'FCB-014 tool inventory report created.'
Write-Output ('Report: ' + $reportPath)
Write-Output ('Report size: ' + (Get-Item -LiteralPath $reportPath).Length + ' bytes')
Write-Output ('Report SHA-256: ' + $reportHash)
Write-Output ('Discovered tool records: ' + $script:FoundTools.Count)
Write-Output 'No discovered executable was launched; no game file was opened; no network request was made.'
