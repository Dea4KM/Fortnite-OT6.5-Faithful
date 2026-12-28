# Selective PAK Extraction — FCB-008

**Record ID:** FCB-008  
**Operation:** Extract and validate one configuration payload from the main UE4.12 PAK  
**Status:** Passed — corrected footer/index verification and one-file extraction completed  
**Target:** Main root UE 4.12.0 / CL 2870186 only  
**Extraction scope:** `FortniteGame/Config/DedicatedServerEngine.ini` only

## 1. Objective

Perform the first controlled payload read from the 13,434,345,568-byte main Fortnite PAK. The earlier UnrealPak listing reported `FortniteGame/Config/DedicatedServerEngine.ini` as 317 bytes. FCB-008 tests whether the independently evaluated repak reader can extract that one file into a separate workbench and produce a reproducible SHA-256.

This is not a server test. The presence of a configuration file does not establish that a dedicated-server implementation is present or functional.

## 2. Reader and command syntax verification

Pinned reader: [repak v0.2.3](https://github.com/trumank/repak/tree/v0.2.3).

The CLI source at that exact tag defines:
- `unpack` with `--output` and repeatable `--include` arguments.
- Include filters applied to the path after stripping the PAK mount prefix.
- A safety check that prevents output paths escaping the selected output directory.
- `info`, `list`, and `get` commands.

Source references:
- [CLI argument definitions and unpack filter implementation](https://github.com/trumank/repak/blob/v0.2.3/repak_cli/src/main.rs)
- [v0.2.3 usage and PAK-version compatibility table](https://github.com/trumank/repak/blob/v0.2.3/README.md)

The target PAK was reported by FCB-007 as V3, mount point `../../../`, unencrypted index, and no used compression methods. These observations are used as preconditions, but the extraction tool rechecks them locally before it writes anything.

## 3. Safety gates

The committed tool `tools/Extract-FortnitePakFile.ps1` refuses to extract unless all of the following pass:

1. The supplied executable identifies itself as repak 0.2.3 and its SHA-256 matches the repak binary verified in FCB-007 (`FCD538E5994B9BB833622D425AE346F4E0692F02D4B0025114A559F9B6286022`).
2. A legacy PAK V1-V3 footer is present exactly 44 bytes before end-of-file.
3. The index bounds are valid, the index is no larger than 256 MiB, and the computed SHA-1 of the index matches the SHA-1 stored in the footer.
4. repak `info` reports PAK V3, mount point `../../../`, an unencrypted index, and no used compression methods.
5. repak `list` contains the exact required entry.
6. The input is the main PAK named `FortniteGame-WindowsClient.pak`, exactly 13,434,345,568 bytes, under the expected `FortniteGame/Content/Paks` directory structure. This rejects the known nested CL3240987 PAK.
7. The output root is outside the client tree, and the timestamped destination directory for this run does not already exist.

Only then does the tool invoke the equivalent of:

```text
repak unpack --include FortniteGame/Config/DedicatedServerEngine.ini --output <new-workbench-folder> --quiet <main-client-pak>
```

The exact path filter is evaluated relative to the PAK mount point. The output folder is newly created by repak; it is not the client directory. The tool verifies that the output root is outside the inferred client root before creating it. The script verifies that exactly one file was created and that its size is 317 bytes, then calculates its SHA-256.

The script opens the PAK for reading only. It does not patch, rewrite, or replace client files. It does not upload the extracted INI.

## 4. Run procedure

Use Windows PowerShell 5.1. Complete all steps in one PowerShell window. If your policy blocks the final script invocation, set a temporary process-scope bypass in that same window; this does not change the persistent LocalMachine or CurrentUser policy and is discarded when the PowerShell process closes:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
```

Then run the following in that same window:

```powershell
$ErrorActionPreference = 'Stop'

$toolRoot = Join-Path $env:USERPROFILE 'Tools\repak-0.2.3'
$repakItem = Get-ChildItem -LiteralPath $toolRoot -Filter 'repak.exe' -File -Recurse |
    Select-Object -First 1

if (!$repakItem) {
    throw "repak.exe was not found under $toolRoot. Complete the verified FCB-007 installation first."
}

$script = Join-Path $env:USERPROFILE 'Downloads\Extract-FortnitePakFile.ps1'
$scriptUrl = 'https://raw.githubusercontent.com/Dea4KM/Fortnite-OT6.5-Faithful/main/tools/Extract-FortnitePakFile.ps1'
Invoke-WebRequest -Uri $scriptUrl -OutFile $script

# Set this to the main CL2870186 PAK, not the nested CL3240987 PAK.
$pak = 'D:\Path\To\Fortnite\FortniteGame\Content\Paks\FortniteGame-WindowsClient.pak'

& $script -RepakPath $repakItem.FullName -PakPath $pak
```

The script's default destinations are:
- Extracted file: `Documents\Fortnite-OT6.5-Workbench\FCB-008-<timestamp>\FortniteGame\Config\DedicatedServerEngine.ini`
- Sanitized report: `Documents\Fortnite-Research-Reports\Fortnite-PAK-Selective-Extraction-FCB-008-<timestamp>.md`

The timestamped output folder is intentionally unique. If it already exists, the tool stops rather than reusing or overwriting it.

## 4A. Execution result — 2026-12-28 03:36:16 +02:00

The owner ran the committed tool against the main CL2870186 PAK. The generated report is [FCB-008 execution report](../reports/Fortnite-PAK-Selective-Extraction-FCB-008-20261228-033616.md).

Verified results:
- PAK filename: `FortniteGame-WindowsClient.pak`.
- PAK size: 13,434,345,568 bytes, matching the required main-client size.
- repak CLI: 0.2.3; executable SHA-256 matched the pinned FCB-007 binary: `FCD538E5994B9BB833622D425AE346F4E0692F02D4B0025114A559F9B6286022`.
- Footer version: 3.
- Index offset: 13,428,379,100; index size: 5,966,424 bytes.
- Stored and computed index SHA-1 both equal `27372249e359120174f79fc56d0ea3719a4dd938`.
- repak metadata: V3, mount point `../../../`, encrypted index false, used compression methods None.
- Required path was listed and the selective unpack exited 0.
- Exactly one file was extracted; size 317 bytes.
- Extracted file SHA-256: `527EEE35A59F7FCDFFB8BADD27A5CA2CB445346EB3A44E22F863362FDF0E1A2D`.

**Interpretation:** FCB-008 passes. The PAK footer's stored index digest matches the independently computed digest, and repak successfully extracted this specific payload at the expected size. This validates the index and this one payload only; it is not a full PAK payload-integrity test, and it does not prove that the configuration describes an available or functional dedicated server.

## 5. What to archive

Upload only the generated FCB-008 Markdown report to the repository's `reports/` directory, preserving its filename.

Do not upload:
- The extracted `DedicatedServerEngine.ini`.
- The original PAK or any other game payload.
- The repak executable or downloaded Oodle binaries.

The report records the local timestamp, repak version and executable SHA-256, PAK size, footer/index SHA-1 result, PAK metadata, selected path, extraction exit code, output count, extracted size, and SHA-256. It omits absolute local paths.

## 6. Pass and failure interpretation

**Pass:** footer/index SHA-1 matches; metadata gates pass; the exact entry is listed; repak exits 0; exactly one output file exists; its size is 317 bytes; SHA-256 is recorded.

**Fail:** the tool writes a report and exits nonzero. Do not bypass a failed precondition or broaden the extraction. Review the error and report first.

A matching footer/index SHA-1 validates the PAK index only. It does not validate all PAK payloads. A successful one-file extraction establishes that this particular payload can be read; it does not establish that all assets are readable or that a gameplay server exists.

## 7. Next work after FCB-008

After reviewing the extracted configuration locally, identify the configuration sections and referenced runtime systems. Then selectively extract the relevant archived project/plugin descriptors and additional configuration files. Keep the two engineering tracks distinct:
- Local API/profile emulation and persistent player progression.
- Actual mission/gameplay server behavior.

Do not start either implementation solely because a dedicated-server configuration file exists.

## 8. Related records

- [FCB-007 PAK reader evaluation](PAK-Reader-Evaluation-FCB-007.md)
- [FCB-005 PAK listing](PAK-Listing-FCB-005.md)
- [Chronological scan/build log](Scan-and-Build-Log.md)
- [FCB-008 extraction tool](../tools/Extract-FortnitePakFile.ps1)


### PowerShell execution-policy note

An execution-policy error at the final `& $script ...` invocation is a local PowerShell policy block, not a PAK or repak failure. In the same PowerShell window, run:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
& $script -RepakPath $repakItem.FullName -PakPath $pak
```

The `Process` scope applies only to that PowerShell process and goes away when it closes. Do not change the machine-wide or user-wide execution policy for this test. If a Group Policy setting enforces the policy, a process-scope change may not override it; record the effective policy and stop rather than trying to bypass organization policy.


## 4B. Owner-supplied DedicatedServerEngine.ini content review

After FCB-008 passed, the owner pasted the complete extracted 317-byte INI. The payload itself remains local and was not committed.

Observed configuration:

```ini
[/Script/EngineSettings.GameMapsSettings]
ServerDefaultMap=/Game/Maps/FortniteEmptyDedicated
GlobalDefaultServerGameMode="/Script/FortniteGame.FortGameModeEmptyDedicated"

[Core.Log]
LogBeacon=verbose
LogOnline=log
LogOnlineGame=log
LogNet=verbose

[OnlineSubsystemMcp]
bEnableDefaultServiceTracker=false
```

Interpretation and evidence:
- The server's configured default map is `/Game/Maps/FortniteEmptyDedicated`.
- Its configured default server game mode is the script class `FortGameModeEmptyDedicated` in the `FortniteGame` script package. The class implementation has not yet been located or verified.
- The PAK index contains `FortniteGame/Content/Maps/FortniteEmptyDedicated.umap`; the earlier UnrealPak listing reports 5,938 bytes. This establishes that the map asset is in the archive, not that it can be loaded by a server runtime.
- The log settings enable verbose Beacon and network logging, and ordinary logging for online and online-game categories. Epic's [Online Beacons documentation](https://dev.epicgames.com/documentation/unreal-engine/using-online-beacons-in-unreal-engine) describes `LogBeacon` as the category for beacon network traffic and `LogNet` as a useful networking diagnostic category. This is general Unreal documentation, not proof of Fortnite-specific beacon behavior.
- `bEnableDefaultServiceTracker=false` is an observed custom option under `[OnlineSubsystemMcp]`. Its exact implementation and effect remain unknown; do not assume which tracker or endpoint it controls.

**Next evidence target:** FCB-009 extracts the main engine/project configuration, project descriptor, the two indexed plugin descriptors, and the referenced map asset. This can establish declared modules and plugin dependencies and expose the relevant network/online configuration. It still cannot, by itself, prove a runnable server target.
