# Configuration and Module Triage — FCB-010

**Record ID:** FCB-010  
**Operation:** Read-only, filtered inspection of the FCB-009 extracted INI files and Unreal project/plugin descriptors  
**Status:** Tool prepared; local execution pending  
**Target:** Main root UE 4.12.0 / CL 2870186 only  
**Inputs:** FCB-009 workbench output; three JSON descriptors and three INI files

## 1. Purpose

The previous console-dump command produced too much text to paste into chat. FCB-010 writes a compact Markdown report directly to the user's Documents folder instead of printing the configuration contents to the console.

The committed tool:
- Parses `FortniteGame.uproject`, `OnlineGameplayFramework.uplugin`, and `Social.uplugin` as JSON and records their structured contents.
- Scans `BaseEngine.ini`, `DefaultEngine.ini`, and `DefaultGame.ini` for relevant networking, OnlineSubsystem, MCP, Beacon, server, game-mode, map, endpoint, and gameplay configuration.
- Records source line numbers and relevant section headers.
- Limits the combined INI matches to 220 by default; the limit can be raised with `-MaxMatches`.
- Records size and SHA-256 for each input file.
- Redacts common credential-like keys and common URL query secrets before writing the report.
- Does not inspect or convert the binary `.umap`, change extracted files, launch the game, or contact any service.

## 2. Run procedure

Use Windows PowerShell 5.1. Run all commands in one window:

```powershell
$ErrorActionPreference = 'Stop'

$script = Join-Path $env:USERPROFILE 'Downloads\Inspect-FortniteConfig-FCB010.ps1'
$url = 'https://raw.githubusercontent.com/Dea4KM/Fortnite-OT6.5-Faithful/main/tools/Inspect-FortniteConfig-FCB010.ps1'

Invoke-WebRequest -Uri $url -OutFile $script

Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force

& $script
```

The default input directory is:

`Documents\Fortnite-OT6.5-Workbench\FCB-009-20261228-041941`

If the workbench folder is in a different location, supply it explicitly:

```powershell
& $script -WorkbenchRoot 'D:\Path\To\FCB-009-20261228-041941'
```

The tool prints only the report path, file size, SHA-256, and match count. It writes the actual report to:

`Documents\Fortnite-Research-Reports\Fortnite-Configuration-Inspection-FCB-010-<timestamp>.md`

## 3. Report handling

Review the generated Markdown report before uploading it. Although common credential-like fields are redacted automatically, manually verify that it contains no credentials, account/session tokens, or other private values.

Upload only the generated Markdown report to the repository's `reports/` directory. Do not upload the extracted INI files, JSON descriptors, map, or other game payloads.

If the report says the match limit was reached, rerun with a higher cap, for example:

```powershell
& $script -MaxMatches 500
```

If the tool reports missing input files, check the FCB-009 workbench path and pass the correct `-WorkbenchRoot`. Do not re-extract or modify the client just to fix a path typo.

## 4. Interpretation limits and next step

This is a keyword/section triage report, not a complete semantic interpretation of every configuration setting. A missing match does not prove a feature or module is absent. The project/plugin descriptors are recorded as parsed JSON, but descriptor declarations do not prove that the declared native modules exist or can load.

After the report is reviewed:
1. Establish the project's declared modules and enabled plugins.
2. Identify network driver definitions and OnlineSubsystem configuration.
3. Identify relevant MCP/service endpoints and server/game-mode defaults.
4. Use those declarations to define a bounded binary/module investigation for `FortGameModeEmptyDedicated`, OnlineGameplayFramework, Social, and any referenced OnlineSubsystemMcp implementation.

Keep API/profile emulation separate from authoritative mission/gameplay server work. Do not infer server readiness from configuration alone.

## 5. Related records

- [FCB-009 extraction dossier](Configuration-and-Dependency-Inspection-FCB-009.md)
- [FCB-009 report](../reports/Fortnite-PAK-Dependency-Extraction-FCB-009-20261228-041941.md)
- [FCB-010 inspection tool](../tools/Inspect-FortniteConfig-FCB010.ps1)
- [Chronological scan/build log](Scan-and-Build-Log.md)
