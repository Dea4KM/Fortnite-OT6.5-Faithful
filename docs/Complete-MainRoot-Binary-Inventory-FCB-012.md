# Complete Main-Root PE Inventory — FCB-012

**Record ID:** FCB-012  
**Operation:** Enumerate every EXE/DLL in the verified main client root outside `.lysEB`, inventory PE architecture and SHA-256, and search all eligible PE images for FortniteServer, game-mode, and MCP identifiers  
**Status:** Completed — full main-root inventory and bounded PE string scan succeeded; no dedicated-server PE was located in the scanned main root  
**Target:** UE 4.12.0 / CL 2870186 only

## 1. Why FCB-012 follows FCB-011

FCB-011 found four PE files in the standard main-root `Engine/Binaries/Win32` and `FortniteGame/Binaries` directories. The shipping client executable contains MCP identifiers and `FortGameModeEmptyDedicated`, but no `FortniteServer` or Zone/Keep/Manor/Outpost identifiers. No `.modules`/`.target` manifests or server-named files were found in the main root outside `.lysEB`.

FCB-011 explicitly excluded Engine ThirdParty and other nonstandard PE locations from its string search. FCB-012 closes that scope gap by enumerating every `.exe` and `.dll` anywhere under the main root, while continuing to exclude the nested UE4.14 `.lysEB` installation.

## 2. Scope and output

The tool:
- Validates `Engine/Build/Build.version` is UE 4.12.0 / CL 2870186 before scanning.
- Enumerates every main-root file outside `.lysEB`, then identifies `.exe` and `.dll` files in any directory, including Engine ThirdParty and nonstandard locations.
- Records each PE candidate's relative path, byte size, PE architecture, and SHA-256.
- Searches the entire main root outside `.lysEB` for `.modules` and `.target` manifests and names containing `FortniteServer`, `FortGameMode`, or `DedicatedServer`.
- Searches eligible PE files for exact case-insensitive ASCII and UTF-16LE occurrences of FortniteServer, configured game-mode identifiers, OnlineSubsystemMcp, MCP profile/account/world identifiers, and FortniteGameInstance.
- Records zero-based byte offsets, with at most five offsets per term/encoding by default.
- Writes a Markdown report to Documents; it does not dump all results to the console.

Default maximum size for PE string scanning is 96 MiB per file. A larger PE is still inventoried, its PE architecture is read from the small PE header, and its SHA-256 is calculated, but its string scan is skipped with an explicit reason. Raise `-MaxStringScanMiB` only when the report shows a relevant skipped PE and sufficient memory is available; the tool loads each eligible PE into memory and creates decoded strings during the scan.

## 3. Safety limits

- Read-only: no PE is executed, patched, renamed, or modified.
- The PAK is not opened and no cooked assets are extracted.
- The nested `.lysEB` UE4.14 layer is excluded in full.
- The exact string search does not disassemble code or resolve Unreal reflection metadata. A hit is not proof of module registration or class loadability; no hit is not proof of absence.
- PE files above the size cap are not string-scanned. The report records all skipped files and the reason.
- Report contains relative paths, file sizes, PE architecture, and hashes; it does not write the supplied absolute client root.

## 4. Run procedure

Use Windows PowerShell 5.1. Run in one window:

```powershell
$ErrorActionPreference = 'Stop'

$script = Join-Path $env:USERPROFILE 'Downloads\Scan-AllMainRootBinaries-FCB012.ps1'
$url = 'https://raw.githubusercontent.com/Dea4KM/Fortnite-OT6.5-Faithful/main/tools/Scan-AllMainRootBinaries-FCB012.ps1'
Invoke-WebRequest -Uri $url -OutFile $script

Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force

$clientRoot = 'C:\Fortnite OT6.5 Faithful\Fortnite (2252016-3240987)'
& $script -ClientRoot $clientRoot
```

The tool prints the report location, size, SHA-256, total PE count, number string-scanned, number skipped, and manifest count. The report itself is saved under `Documents\Fortnite-Research-Reports`.

To increase the per-file scan limit to 128 MiB (only if a relevant PE was skipped and sufficient memory is available):

```powershell
& $script -ClientRoot $clientRoot -MaxStringScanMiB 128
```

Review the generated Markdown for accidental private information before uploading it. Upload only the report to `reports/`. Do not upload executables, DLLs, PAKs, map assets, or other game payload.

## 5. Decision after FCB-012

The completed scan found no separately named FortniteServer/game-mode PE, no `.modules` or `.target` manifest, and no embedded `FortniteServer`, Zone, Keep, Manor, Outpost, or PvP-base identifier in any of the 64 main-root PE files scanned. The main root therefore contains no identifiable dedicated-server PE/module in the scanned file formats and locations. This is a bounded negative finding: it does not rule out a separate matching server distribution, server code outside the supplied client, identifiers stored in another representation, or server-related content inside the unscanned PAK/cooked assets.

The shipping client PE remains the only scanned image with meaningful Fortnite game/MCP identifiers: it contains `FortGameModeEmptyDedicated`, `FortGameModeFrontEnd`, `McpDedicatedServerCommandUrl`, `McpClientCommandUrl`, and extensive `OnlineSubsystemMcp` strings. A client-side property name referring to a dedicated-server command URL does not establish that a dedicated-server executable or implementation is present. The generic `DedicatedServer` string also occurs once in UTF-16LE in each of CrashReportClient.exe and UnrealCEFSubProcess.exe; those generic support-binary matches are not evidence of Fortnite server code.

The next research task should focus on the client's MCP service contract: identify how its relative API routes obtain a base URL, how local profile/account/session state is represented, and which requests are required for normal client startup. Keep that API/profile work separate from the authoritative mission/gameplay server question. Preserve normal progression and do not activate QA CheatScript grant commands.

## 6. Executed results — 2026-12-28

- **Report:** [Fortnite-All-MainRoot-Binaries-FCB-012-20261228-165446.md](../reports/Fortnite-All-MainRoot-Binaries-FCB-012-20261228-165446.md); Git blob SHA `723282ec2e948b5e6c66811da8731b3a7bad101a`.
- **Run timestamp:** `2026-12-28T16:54:46.4389463+02:00`.
- **Environment/build:** Windows PowerShell 5.1.26100.10248; UE 4.12.0 / CL 2870186 / `++Fortnite+Release-Live`.
- **File scope:** 1,484 total files under the supplied root; 224 files belonging to nested `.lysEB` excluded; 1,260 main-root files considered.
- **PE inventory:** 64 EXE/DLL files (5 EXE and 59 DLL); 63 x86 and one x64. The x64 item is `Engine/Binaries/ThirdParty/CEF3/Win32/wow_helper.exe`.
- **String scan:** all 64 PE files scanned under the default 96 MiB per-file limit; zero skipped.
- **Manifest/name search:** zero `.modules` / `.target` manifests and zero main-root filenames matching FortniteServer, FortGameMode, or DedicatedServer.
- **Embedded hits:** 3 PE images contained at least one searched term. The client shipping EXE contained `FortGameModeEmptyDedicated` (3 UTF-16LE), `FortGameModeFrontEnd` (3 UTF-16LE), `DedicatedServer` (4 ASCII and 20 UTF-16LE), `OnlineSubsystemMcp` (1,760 ASCII and 75 UTF-16LE), `McpDedicatedServerCommandUrl` (1 UTF-16LE), `McpClientCommandUrl` (1 UTF-16LE), `FortMcpProfileAccount` (3 UTF-16LE), `FortMcpWorlds` (42 ASCII and 5 UTF-16LE), and `FortGameInstance` (16 ASCII and 7 UTF-16LE). CrashReportClient.exe and UnrealCEFSubProcess.exe each contained one UTF-16LE `DedicatedServer` occurrence only.
- **Not found in any scanned PE:** `FortniteServer`, `FortGameModeZone`, `FortGameModeKeep`, `FortGameModeManor`, `FortGameModeOutpost`, and `FortGamePvPBase`.
- **Tool:** [Scan-AllMainRootBinaries-FCB012.ps1](../tools/Scan-AllMainRootBinaries-FCB012.ps1); blob SHA `09565adddbe7221d56a713adba164c49e4a7cf0f`.

The report inventories and hashes the PE files but does not publish proprietary binaries. The scan does not execute or modify any PE and does not open the 13.4 GB PAK. Exact string matches do not establish class registration, module loadability, or runtime service behavior.

## 7. Related records

- [FCB-011 investigation](FortniteServer-Binary-Investigation-FCB-011.md)
- [FCB-011 report](../reports/Fortnite-Server-Binary-Scan-FCB-011-20261228-142618.md)
- [FCB-010 complete configuration report](../reports/Fortnite-Configuration-Inspection-FCB-010-20261228-043218.md)
- [FCB-012 scan tool](../tools/Scan-AllMainRootBinaries-FCB012.ps1)
- [Chronological scan/build log](Scan-and-Build-Log.md)