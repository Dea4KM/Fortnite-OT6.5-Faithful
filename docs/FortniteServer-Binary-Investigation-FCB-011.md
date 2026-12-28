# FortniteServer Binary and Module Investigation — FCB-011

**Record ID:** FCB-011  
**Operation:** Read-only PE inventory and embedded identifier search for the main UE 4.12.0 / CL 2870186 client  
**Status:** Executed and reviewed — no dedicated-server executable or module manifest identified in the scanned main-root scope; positive MCP/client class strings found. See [FCB-011 report](../reports/Fortnite-Server-Binary-Scan-FCB-011-20261228-142618.md).  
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

## 5. Recorded execution result

**Run timestamp:** 2026-12-28T14:26:18.6724131+02:00  
**Environment:** Windows PowerShell 5.1.26100.10248  
**Report:** [Fortnite-Server-Binary-Scan-FCB-011-20261228-142618.md](../reports/Fortnite-Server-Binary-Scan-FCB-011-20261228-142618.md)  
**Report Git blob SHA:** `08a8540f185a362090ef50b7929cc9d4a1ea3f39`

### Binary inventory
- Four PE files found under the selected main-root directories: Engine CrashReportClient.exe, Engine UnrealCEFSubProcess.exe, FortniteClient-Win64-Shipping.exe, and FortniteLauncher.exe. All four report x86 PE architecture.
- No `.modules` or `.target` manifests were found outside the nested `.lysEB` layer.
- No main-root file names matched FortniteServer, FortGameMode, or DedicatedServer outside `.lysEB`.

### Embedded identifiers in the main shipping client
- `FortGameModeEmptyDedicated`: 3 UTF-16LE occurrences.
- `FortGameModeFrontEnd`: 3 UTF-16LE occurrences.
- `OnlineSubsystemMcp`: 1,760 ASCII and 75 UTF-16LE occurrences.
- `McpDedicatedServerCommandUrl`: 1 UTF-16LE occurrence.
- `McpClientCommandUrl`: 1 UTF-16LE occurrence.
- `FortMcpProfileAccount`: 3 UTF-16LE occurrences.
- `FortMcpWorlds`: 42 ASCII and 5 UTF-16LE occurrences.
- `FortGameInstance`: 16 ASCII and 7 UTF-16LE occurrences.
- The only PE image with any target identifier hits was `FortniteGame/Binaries/Win32/FortniteClient-Win64-Shipping.exe`.
- No hit was reported for `FortniteServer`, `FortGameModeZone`, `FortGameModeKeep`, `FortGameModeManor`, `FortGameModeOutpost`, or `FortGamePvPBase` in the four scanned PE images.

### Interpretation
- The main shipping client contains substantial MCP-related identifiers, including both client and dedicated-server profile command URL property names. This is consistent with the MCP implementation being part of the client binary; it does not reveal the service base hostname or prove any API is operational.
- The client binary contains a reference string for `FortGameModeEmptyDedicated`, but that alone does not establish that it is registered for an actual server target or that the client executable can host a dedicated gameplay session.
- The project declares a `FortniteServer` ServerOnly module and server game modes, but this run did not locate a separately named server binary, module manifest, or embedded FortniteServer/server-mode class strings in the selected main PE set.
- This is bounded evidence, not proof that the server implementation is absent from every file, another distribution, a nonstandard module location, or another build.

**Important scope limitation:** The embedded-string pass covered PE files under `Engine/Binaries/Win32` and `FortniteGame/Binaries`, not every PE file elsewhere in the main root. Engine ThirdParty binaries were explicitly excluded. A full main-root PE inventory/string pass is the appropriate next bounded check before a stronger absence conclusion.

## 6. Decision after FCB-011

No dedicated server binary or module manifest was identified in the FCB-011 scope. Before concluding that the supplied main root lacks a server implementation, perform FCB-012: enumerate every PE image in the main root outside `.lysEB`, including Engine ThirdParty, and search those images for the server/module identifiers. Do not mix the nested UE4.14 build.

If FCB-012 finds only client-side code and no separate server PE/module, treat the server module as not present in the supplied main root within the scanned formats and locations; keep the limitation explicit. The positive MCP and `FortGameModeEmptyDedicated` strings still identify useful client-side implementation leads.

Keep API/profile service emulation separate from authoritative mission/gameplay server implementation. No backend implementation should be based solely on project metadata or configuration references.

## 7. Related records

- [FCB-010 complete configuration triage](Configuration-and-Module-Triage-FCB-010.md)
- [FCB-010 complete report](../reports/Fortnite-Configuration-Inspection-FCB-010-20261228-043218.md)
- [FCB-002 recursive module audit](Client-Module-Audit-FCB-002.md)
- [FCB-011 scan tool](../tools/Scan-FortniteServerBinaries-FCB011.ps1)
- [Chronological scan/build log](Scan-and-Build-Log.md)