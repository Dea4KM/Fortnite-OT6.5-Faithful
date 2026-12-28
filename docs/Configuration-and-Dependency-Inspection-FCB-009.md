# Configuration and Runtime Dependency Inspection — FCB-009

**Record ID:** FCB-009  
**Operation:** Selective extraction of engine/game configuration, project/plugin descriptors, and the configured dedicated map  
**Status:** Passed — executed 2026-12-28T04:19:41.2339243+02:00; see [FCB-009 report](../reports/Fortnite-PAK-Dependency-Extraction-FCB-009-20261228-041941.md).  
**Target:** Main root UE 4.12.0 / CL 2870186 only  
**Extraction scope:** Seven exact entries listed below

## 1. Why FCB-009 follows FCB-008

The owner supplied the complete contents of the extracted `FortniteGame/Config/DedicatedServerEngine.ini`. It sets:
- `ServerDefaultMap=/Game/Maps/FortniteEmptyDedicated`
- `GlobalDefaultServerGameMode="/Script/FortniteGame.FortGameModeEmptyDedicated"`
- verbose `LogBeacon` and `LogNet` logging, plus `LogOnline` and `LogOnlineGame` logging
- `[OnlineSubsystemMcp]` / `bEnableDefaultServiceTracker=false`

The PAK's path inventory independently contains the configured map at `FortniteGame/Content/Maps/FortniteEmptyDedicated.umap`. The earlier UnrealPak listing reports it as 5,938 bytes.

This is evidence of a deliberately configured dedicated-server map/mode, but it does not prove that a runnable server target or the referenced game-mode class is available. The mode reference uses the `FortniteGame` script package; its implementation must be traced through the project/module metadata and binaries.

Epic's Online Beacons documentation identifies `LogBeacon` as the category used for beacon network traffic and `LogNet` as a useful network diagnostic category ([Epic documentation](https://dev.epicgames.com/documentation/unreal-engine/using-online-beacons-in-unreal-engine)). UE4's client/server model describes the server as authoritative over game state and responsible for client connections and gameplay flow ([UE4.27 documentation](https://dev.epicgames.com/documentation/unreal-engine/client-server-model?application_version=4.27)). These references explain the general Unreal concepts, not Fortnite's custom implementation. The exact behavior of `bEnableDefaultServiceTracker` has not yet been established from source; preserve it as an observed MCP-specific setting rather than guessing what tracker it disables.

## 2. Exact extraction set

All seven paths were found in the previously archived main PAK listings. Their expected sizes come from the earlier UnrealPak full listing.

| PAK path | Expected size | Reason |
|---|---:|---|
| `Engine/Config/BaseEngine.ini` | 189,789 bytes | Engine-level defaults, including possible OnlineSubsystem defaults |
| `FortniteGame/Config/DefaultEngine.ini` | 61,636 bytes | Project-level engine, networking and online-subsystem settings |
| `FortniteGame/Config/DefaultGame.ini` | 39,644 bytes | Project-level gameplay configuration |
| `FortniteGame/FortniteGame.uproject` | 3,041 bytes | Project modules and enabled plugins |
| `FortniteGame/Plugins/OnlineGameplayFramework/OnlineGameplayFramework.uplugin` | 512 bytes | Plugin/module declaration |
| `FortniteGame/Plugins/Social/Social.uplugin` | 440 bytes | Plugin/module declaration |
| `FortniteGame/Content/Maps/FortniteEmptyDedicated.umap` | 5,938 bytes | Map referenced by DedicatedServerEngine.ini |

Total expected extracted payload: 301,000 bytes across exactly seven files.

This set is intentionally limited. It does not recursively unpack any plugin, asset, or configuration directory.

## 3. Safety gates

The committed tool `tools/Extract-FortniteDependencies-FCB009.ps1` requires:
1. repak v0.2.3 and the exact executable SHA-256 verified in FCB-007.
2. Main PAK filename and exact size 13,434,345,568 bytes, under `FortniteGame/Content/Paks`.
3. PAK V3 and the known FCB-008 footer/index identity: footer version 3 and stored index SHA-1 `27372249e359120174f79fc56d0ea3719a4dd938`.
4. A matching recomputed index SHA-1, PAK mount point `../../../`, unencrypted index and no used compression methods reported.
5. All seven exact paths present in the PAK index.
6. A new output directory outside the client tree.
7. Exactly seven extracted files, each matching its expected size.

It uses repak v0.2.3's repeated `unpack --include` arguments, so each allow-listed path is selected explicitly. It calculates SHA-256 for each output file. Hashes identify the extracted results; they are not independent reference hashes for the archived payloads.

## 4. Run procedure

Use Windows PowerShell 5.1. Complete all steps in one PowerShell window:

```powershell
$ErrorActionPreference = 'Stop'

$toolRoot = Join-Path $env:USERPROFILE 'Tools\repak-0.2.3'
$repakItem = Get-ChildItem -LiteralPath $toolRoot -Filter 'repak.exe' -File -Recurse |
    Select-Object -First 1

if (!$repakItem) {
    throw "repak.exe not found under $toolRoot. Complete the verified FCB-007 installation first."
}

$script = Join-Path $env:USERPROFILE 'Downloads\Extract-FortniteDependencies-FCB009.ps1'
$scriptUrl = 'https://raw.githubusercontent.com/Dea4KM/Fortnite-OT6.5-Faithful/main/tools/Extract-FortniteDependencies-FCB009.ps1'
Invoke-WebRequest -Uri $scriptUrl -OutFile $script

# This must be the main CL2870186 PAK, not the nested CL3240987 PAK.
$pak = 'C:\Fortnite OT6.5 Faithful\Fortnite (2252016-3240987)\FortniteGame\Content\Paks\FortniteGame-WindowsClient.pak'

# Temporary for this PowerShell process only, if script execution is blocked.
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force

& $script -RepakPath $repakItem.FullName -PakPath $pak
```

The extracted files will be under:
`Documents\Fortnite-OT6.5-Workbench\FCB-009-<timestamp>\`

The generated report will be under:
`Documents\Fortnite-Research-Reports\Fortnite-PAK-Dependency-Extraction-FCB-009-<timestamp>.md`

## 5. Recorded execution result

**Run timestamp:** 2026-12-28T04:19:41.2339243+02:00  
**Result:** SUCCESS  
**Archived report:** [Fortnite-PAK-Dependency-Extraction-FCB-009-20261228-041941.md](../reports/Fortnite-PAK-Dependency-Extraction-FCB-009-20261228-041941.md)  
**Report Git blob SHA:** `e7aeaab4cd06325e9208e8a1c6989cbcac9c50e5`

- Main PAK size: 13,434,345,568 bytes; repak_cli 0.2.3 executable SHA-256 matched the pinned value.
- Footer version: 3; stored and computed index SHA-1 both equal `27372249e359120174f79fc56d0ea3719a4dd938`.
- Index offset: 13,428,379,100; index size: 5,966,424 bytes.
- Metadata: PAK V3; mount point `../../../`; index unencrypted; repak reported no used compression methods.
- repak list and unpack both exited 0.
- Exactly seven allow-listed files were extracted; every output size matched its expected size. Total extracted payload was 301,000 bytes.
- Individual SHA-256 values are recorded in the archived report for BaseEngine.ini, DefaultEngine.ini, DefaultGame.ini, FortniteGame.uproject, both plugin descriptors, and FortniteEmptyDedicated.umap.
- The report does not include the extracted text content. The local output remains in the owner's workbench and was not committed to GitHub.
- The extraction result proves these seven payloads are readable and have the expected sizes. The recorded file hashes identify the extracted outputs; they are not independent reference hashes for the PAK payloads.

## 6. What to archive and inspect

Upload only the generated FCB-009 Markdown report to the repository's `reports/` folder. Do not upload the extracted INIs, JSON descriptors, map asset, PAK, or other game payload.

For content review, provide the extracted text locally in chat:
- `DefaultEngine.ini`
- `DefaultGame.ini`
- `FortniteGame.uproject`
- `OnlineGameplayFramework.uplugin`
- `Social.uplugin`

The `.umap` is binary and should remain in the local workbench. Its extraction result and SHA-256 in the report are sufficient for this stage; do not attempt to open it as text.

## 7. Pass and failure interpretation

**Pass:** footer/index identity matches FCB-008; metadata gates pass; all seven exact paths exist; repak exits 0; exactly seven files are written; each size matches its expected size; SHA-256 values are reported.

**Fail:** the tool writes a report and throws an error. Do not bypass a preflight or broaden the include list. Investigate the report and reconcile any changed PAK identity before proceeding.

Successful extraction verifies only that these seven payloads can be read. It does not establish that the referenced game-mode class is implemented in a runnable target, that plugins can load, or that a dedicated server starts.

## 8. Next decision after FCB-009

The extraction has passed. The next analysis depends on reviewing the extracted text locally: use the extracted project and plugin descriptors to identify declared modules and plugin dependencies. Inspect `DefaultEngine.ini` and `BaseEngine.ini` for actual network-driver and online-subsystem configuration. Review `DefaultGame.ini` for gameplay defaults.

Then create a bounded module/class investigation for:
- whether `FortGameModeEmptyDedicated` is represented in the main client binary or supporting modules;
- whether the packaged client has the runtime modules required for the `OnlineGameplayFramework` and `Social` plugins;
- how the custom `OnlineSubsystemMcp` settings relate to local API/profile services.

Do not infer that the map or configuration alone constitutes a dedicated server. Continue to separate local API/profile emulation from authoritative mission/gameplay server implementation.

## 9. Related records

- [FCB-008 extraction and verification](PAK-Selective-Extraction-FCB-008.md)
- [FCB-008 report](../reports/Fortnite-PAK-Selective-Extraction-FCB-008-20261228-033616.md)
- [FCB-009 extraction tool](../tools/Extract-FortniteDependencies-FCB009.ps1)
- [Chronological scan/build log](Scan-and-Build-Log.md)
