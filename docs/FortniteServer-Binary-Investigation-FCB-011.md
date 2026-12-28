# FortniteServer Binary and Module Investigation — FCB-011

**Record ID:** FCB-011  
**Operation:** Read-only PE inventory and embedded identifier search for the main UE 4.12.0 / CL 2870186 client  
**Status:** Tool prepared; local execution pending  
**Question:** Does the supplied main client root contain a separate FortniteServer binary/module, or do its shipped PE images contain registration strings for the configured server-only module/classes?

## 1. Evidence prompting this scan

FCB-010 established that `FortniteGame.uproject` declares `FortniteServer` as a `ServerOnly` module. `DefaultEngine.ini` and `DefaultGame.ini` reference `FortniteServer.FortGameModeZone`, `FortGameModeKeep`, `FortGameModeManor`, and `FortGameModeOutpost`. The server-default mode is `FortniteGame.FortGameModeEmptyDedicated`.

FCB-002 previously found no `.modules` or `.target` manifests anywhere in the supplied client tree and no separately named dedicated/server executable. Its main-root native inventory listed the client shipping executable in `FortniteGame/Binaries/Win32` and engine support executables in `Engine/Binaries/Win32`.

FCB-011 narrows the next test to the main-root native binary directories. It does not mix in the nested `.lysEB/Install` UE4.14 layer.

## 2. Scope

The tool examines:
- All `.exe` and `.dll` files recursively under main-root `Engine/Binaries/Win32` and `FortniteGame/Binaries`.
- PE machine architecture, file size, and SHA-256 for each discovered binary.
- `.modules` and `.target` manifests across the main client root, excluding the nested `.lysEB` installation.
- Main-root file names containing `FortniteServer`, `FortGameMode`, or `DedicatedServer`, excluding `.lysEB`.
- Exact ASCII and UTF-16LE occurrences of selected module/class/MCP identifiers inside the discovered main-root PE files.

Search identifiers include `FortniteServer`, `FortGameModeZone`, `FortGameModeKeep`, `FortGameModeManor`, `FortGameModeOutpost`, `FortGameModeEmptyDedicated`, `FortGameModeFrontEnd`, `FortGamePvPBase`, `OnlineSubsystemMcp`, `McpDedicatedServerCommandUrl`, `McpClientCommandUrl`, `FortMcpProfileAccount`, `FortMcpWorlds`, and `FortGameInstance`.

The tool validates the root's `Engine/Build/Build.version` and refuses to run unless it is UE 4.12.0 / CL 2870186.

## 3. Safety and limits

- Read-only. It does not launch, patch, rename, or modify any game binary.
- It does not read the 13.4 GB PAK or extract additional game payloads.
- It excludes the nested `.lysEB` UE4.14 layer and Engine ThirdParty binary tree.
- It decodes the target PE files as ASCII and UTF-16LE and records bounded byte offsets; no disassembly or code execution is performed.
- A positive string hit proves only that bytes occur in that file. It does not prove a module is registered, loadable, or usable by a server target.
- No hit cannot prove absence. Names may be stripped, encoded, stored in another representation, or located in files outside this bounded scan.
- A file-name or manifest search result is an inventory lead, not proof of executable server functionality.

## 4. Run procedure

Use Windows PowerShell 5.1. Run the following in one PowerShell window; set `ClientRoot` to the verified main root, not `.lysEB/Install`:

```powershell
$ErrorActionPreference = 'Stop'

$script = Join-Path $env:USERPROFILE 'Downloads\Scan-FortniteServerBinaries-FCB011.ps1'
$url = 'https://raw.githubusercontent.com/Dea4KM/Fortnite-OT6.5-Faithful/main/tools/Scan-FortniteServerBinaries-FCB011.ps1'
Invoke-WebRequest -Uri $url -OutFile $script

Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force

$clientRoot = 'C:\Fortnite OT6.5 Faithful\Fortnite (2252016-3240987)'
& $script -ClientRoot $clientRoot
```

The script prints only the report path, report size, report SHA-256, number of PE files scanned, and manifest count. The full report is written under `Documents\Fortnite-Research-Reports`.

Review the generated Markdown for accidental private information before uploading it. Upload only the report to the repository `reports/` folder. Do not upload executable files, DLLs, PAKs, map assets, or other game payload.

## 5. Decision after FCB-011

If a dedicated server binary or module manifest is found, verify its build identity, architecture, and module dependencies before considering any execution test. Do not mix it with the nested UE4.14 build.

If only client-side PE files are present, use the embedded-string findings to guide a more specific Unreal package/asset registry or binary metadata investigation. Do not conclude that the server-only module is unavailable solely because its identifiers are not found in client binaries.

Keep API/profile service emulation separate from authoritative mission/gameplay server implementation. No backend implementation should be based solely on project metadata or configuration references.

## 6. Related records

- [FCB-010 complete configuration triage](Configuration-and-Module-Triage-FCB-010.md)
- [FCB-010 complete report](../reports/Fortnite-Configuration-Inspection-FCB-010-20261228-043218.md)
- [FCB-002 recursive module audit](Client-Module-Audit-FCB-002.md)
- [FCB-011 scan tool](../tools/Scan-FortniteServerBinaries-FCB011.ps1)
- [Chronological scan/build log](Scan-and-Build-Log.md)