# Complete Main-Root PE Inventory — FCB-012

**Record ID:** FCB-012  
**Operation:** Enumerate every EXE/DLL in the verified main client root outside `.lysEB`, inventory PE architecture and SHA-256, and search all eligible PE images for FortniteServer, game-mode, and MCP identifiers  
**Status:** Tool prepared; local execution pending  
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

If a separate FortniteServer PE or candidate module is found, verify its Build.version relationship, architecture, and required modules. Do not mix it with the nested UE4.14 installation.

If the full main-root scan finds only the client binary plus third-party support DLLs and no server module/target, record that the supplied main client root does not contain a server PE in the scanned formats/locations. That still does not rule out a separate matching server distribution or server code supplied outside the client.

If MCP identifiers are only in the client binary, the next engineering work should focus on understanding the client's MCP HTTP/service contract and its local profile/session expectations, separately from any authoritative gameplay server. Preserve ordinary progression; do not enable QA CheatScript grant commands.

## 6. Related records

- [FCB-011 investigation](FortniteServer-Binary-Investigation-FCB-011.md)
- [FCB-011 report](../reports/Fortnite-Server-Binary-Scan-FCB-011-20261228-142618.md)
- [FCB-010 complete configuration report](../reports/Fortnite-Configuration-Inspection-FCB-010-20261228-043218.md)
- [FCB-012 scan tool](../tools/Scan-AllMainRootBinaries-FCB012.ps1)
- [Chronological scan/build log](Scan-and-Build-Log.md)