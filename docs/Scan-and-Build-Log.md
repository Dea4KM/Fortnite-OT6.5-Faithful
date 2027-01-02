# Scan and Build Log

This file defines the record format for meaningful project scans, inventories, builds, tests, and verification steps. Add dated entries as work is completed. Link related source files or commits when practical.

## Recording rules

- Record the actual date and time (including timezone), not an estimated date.
- State the goal and exact scope. Identify the client/build only when it has been verified.
- Record tool names and versions, commands or repeatable procedures, and relevant environment prerequisites.
- Summarize results, including negative results and errors. Do not convert an absence of evidence into proof that something cannot exist.
- Separate direct observations from interpretations, assumptions, and unresolved questions.
- Record output paths relative to the project or as generic placeholders. Do not commit personal absolute paths.
- Include SHA-256 hashes and file sizes for important generated outputs when appropriate.
- Never commit proprietary game files, executables, PAKs, DLLs, cooked assets, personal saves, credentials, or private account data.
- When a new scan or build supersedes an earlier result, preserve the earlier entry and add a correction/update explaining what changed.

## Entry template

Copy this section for each meaningful scan or build:

### YYYY-MM-DD — Short operation name

**Type:** Scan / Inventory / Build / Test / Verification  
**Status:** Successful / Partial / Failed  
**Goal:**  
**Client/build identity:** Pending / verified details  
**Scope:**  
**Tools and versions:**  

**Procedure**
```text
Exact commands or repeatable steps
```

**Results**
- Observed:
- Not found / failed:
- Output files and hashes:

**Interpretation:**  
**Unresolved questions / next step:**  
**Related commit or files:**  

---

## Entries

### 2026-12-27 — FCB-001 baseline scanner prepared

**Type:** Tool preparation (not a client scan)  
**Status:** Successful  
**Goal:** Prepare a repeatable, read-only first-pass inventory for a fresh client copy.  
**Client/build identity:** Unknown at preparation time; discovery delegated to the scanner.  
**Scope:** Supplied client root; expected Engine/game binary roots, build metadata, PAK directory, config directories, and root/binary launcher batch files.  
**Tools and versions:** Windows PowerShell; exact version captured by the scan report.

**Procedure**

The scanner was committed at `tools/Scan-ClientBaseline.ps1`. Its command accepts the client root as a parameter. The resulting report is written under Documents.

**Results**
- Scanner was prepared and committed.
- It records build descriptor, executable metadata, module/target manifests, PAK names and sizes, INI locations, and root/binary launcher batch files.
- It hashes only the small `Engine/Build/Build.version` file.
- It does not hash large PAKs or executables, extract content, change client files, alter launch configuration, or contact network services.
- At the time this preparation entry was written, no fresh client scan had yet been reviewed.

**Interpretation:** This was the initial evidence-collection instrument. FCB-001 below records its first completed run.

**Related commit or files:** [Baseline scanner](../tools/Scan-ClientBaseline.ps1).

---

### 2026-12-27 — FCB-001: First fresh client baseline scan

**Type:** Scan / Inventory / Verification  
**Status:** Completed; baseline partially established  
**Goal:** Identify the fresh client's build descriptor, executable set, PAKs, loose configuration paths, and module/target manifests before any backend work.  
**Client/build identity:** Build descriptor reports UE 4.12.0, CL 2870186, branch `++Fortnite+Release-Live`. The enclosing directory label is `Fortnite (2252016-3240987)`; this discrepancy is unresolved.  
**Scope:** Supplied client root; expected Engine/FortniteGame binary roots, `Engine/Build/Build.version`, `FortniteGame/Content/Paks`, expected Engine/FortniteGame Config directories, and root/FortniteGame-Binaries batch files.  
**Tools and versions:** Windows PowerShell 5.1.26100.10248; repository scanner `tools/Scan-ClientBaseline.ps1`.  
**Scan timestamp:** 2026-12-27T23:10:18.3009932+02:00.

**Procedure**

The user ran the committed read-only scanner against the fresh client root and supplied its text report. The report did not include the exact command line, so the exact historical invocation is not reconstructed or claimed.

**Results**
- Top-level directories: `.lysEB`, `Engine`, `FortniteGame`.
- `Engine/Build/Build.version` reports UE 4.12.0, CL 2870186, `++Fortnite+Release-Live`; its SHA-256 is `3AB3B0FBED28F9E28587605B6DE43DBC8B9D7EE791AFA1A22C6EAB837AB88B3C`.
- Five executables found under the expected binary roots: `wow_helper.exe` (67,072 bytes), `CrashReportClient.exe` (11,168,768), `UnrealCEFSubProcess.exe` (7,363,584), `FortniteClient-Win64-Shipping.exe` (50,140,608), and `FortniteLauncher.exe` (147,968; file version 1.0.0.0).
- No `.modules` or `.target` manifests found under those binary roots.
- One PAK found: `FortniteGame-WindowsClient.pak`, 13,434,345,568 bytes; last modified 2026-12-27T20:32:34.5977115Z. PAK hash and contents not examined.
- No loose `.ini` files found under the expected `FortniteGame/Config` and `Engine/Config` paths.
- No `.bat` files found at the client root or directly under `FortniteGame/Binaries`.
- Original evidence report: 1,868 bytes, SHA-256 `21632736c82bb0d247b462c4b3ea02e16b145462784d6806b9f042e0cfc50158`.
- Sanitized GitHub archive: [`reports/Fortnite-Client-Baseline-20261227-231018.txt`](../reports/Fortnite-Client-Baseline-20261227-231018.txt), 1,854 bytes, SHA-256 `89e778210b50526a37366f104faf524b195ca6c7c86e8bb7fe253e3161964a30`. Only the absolute local root path was redacted.

**Interpretation:** Build descriptor is the verified build identity at this stage. Directory suffix `2252016-3240987` is not treated as build proof. No obvious separate server executable appeared in the scanned binary roots, but server code elsewhere or under another filename has not been ruled out. Missing loose INI files do not establish that the packaged client has no configuration.

**Unresolved questions / next step:** Explain or corroborate the directory-label/build-descriptor discrepancy; inspect the PAK listing and extract only necessary config metadata into a separate work area; run a full-tree DLL/module inventory; later perform a controlled launch test. The scan did not inspect binary strings, network traffic, all DLLs, or runtime behavior.

**Related commit or files:** [Baseline dossier](Client-Baseline-2026-12-27.md); [baseline scanner](../tools/Scan-ClientBaseline.ps1); [sanitized report](../reports/Fortnite-Client-Baseline-20261227-231018.txt).

---

### 2026-12-27 — FCB-002 audit tool prepared

**Type:** Tool preparation (not a completed client scan)  
**Status:** Successful  
**Goal:** Prepare a recursive, read-only audit of native binaries and Unreal module/project descriptors across the entire supplied client root.  
**Client/build identity:** FCB-001 build descriptor: UE 4.12.0 / CL 2870186; the folder label mismatch remains unresolved.  
**Scope:** Entire supplied client directory tree, including nested folders.  
**Tools and versions:** Windows PowerShell 5.1 or later; exact version will be captured in the report.

**Procedure**

Download and run the committed tool against the same client root used for FCB-001, or a newly verified root if the client has changed:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\Downloads\Scan-ClientModules.ps1" -ClientRoot "D:\Path\To\FortniteClient"
```

By default, the report is saved under Documents\\Fortnite-Research-Reports. Upload the generated Markdown report to the repository's `reports/` directory, preserving its filename.

**Results**
- Added `tools/Scan-ClientModules.ps1`.
- The tool enumerates EXE/DLL files recursively, records file and product version metadata and PE architecture, finds Unreal .modules/.target manifests, parses .uproject/.uplugin module/plugin lists, and reports filenames containing server/dedicated/zone.
- It does not hash game binaries, extract PAKs, patch files, launch the game, or contact network services.
- No FCB-002 scan result is claimed yet.

**Interpretation:** This scan broadens the previous search from two expected binary roots to the entire supplied client tree. It can identify promising files, but filename matches alone cannot prove server implementation.

**Unresolved questions / next step:** Run the tool and upload the report to `reports/`. Review nested install content separately from the active root build and classify candidate server modules by metadata before drawing conclusions.

**Related commit or files:** [FCB-002 scanner](../tools/Scan-ClientModules.ps1); [report archive instructions](../reports/README.md).

---

### 2026-12-27 — FCB-002: Recursive module and server-candidate audit

**Type:** Scan / Inventory / Verification  
**Status:** Completed; no dedicated server artifact identified by this scan  
**Goal:** Search the entire client directory for native binaries, Unreal manifests, project/plugin descriptors, and filenames associated with server/dedicated/zone functionality.  
**Client/build identity:** FCB-001 root descriptor reports UE 4.12.0 / CL 2870186; nested install identity still unknown.  
**Scope:** Recursive full-tree scan, including `.lysEB/Install`.  
**Tools and versions:** Windows PowerShell 5.1.26100.10248; [`tools/Scan-ClientModules.ps1`](../tools/Scan-ClientModules.ps1).  
**Scan timestamp:** 2026-12-27T23:26:03.4241265+02:00.

**Procedure**

The user ran the committed scanner on the same client root. The generated Markdown report was uploaded to the repository.

**Results**
- 1,484 files enumerated; 0 enumeration warnings/errors.
- 166 DLLs and 9 EXEs.
- No `.modules`, `.target`, `.uproject`, or `.uplugin` files.
- Four INI files counted; this scanner version did not emit their individual paths.
- Main client executable `FortniteGame/Binaries/Win32/FortniteClient-Win64-Shipping.exe`: 50,140,608 bytes, PE machine x86.
- Nested `.lysEB/Install/FortniteGame/Binaries/Win64/FortniteClient-Win64-Shipping.exe`: 70,151,104 bytes, PE machine x64.
- Nested install also includes its own Win64 engine binaries and runtime DLLs.
- Server/dedicated/zone filename filter found only unrelated timezone/ICU/Slate asset false positives; no obvious server-named executable or module.
- Report: [`Fortnite-Client-Module-Audit-20261227-232603.md`](../reports/Fortnite-Client-Module-Audit-20261227-232603.md).

**Interpretation:** The directory contains two distinct binary trees, with the main game's client PE header reporting x86 and the nested install's client PE header reporting x64. Filename suffix `Win64` in the main client path is not a reliable architecture indicator. The nested install may explain the folder suffix `2252016-3240987`, but its own Build.version has not yet been checked. Absence of server-named binaries/manifests does not prove that server code is absent under another name or embedded in a client binary.

**Unresolved questions / next step:** FCB-003 will recursively inventory every Build.version, PAK container, and client/launcher executable. It will establish the nested build identity and whether it has its own PAK payload. Follow-up will list the exact paths of the four INI files.

**Related commit or files:** [FCB-002 dossier](Client-Module-Audit-FCB-002.md); [generated report](../reports/Fortnite-Client-Module-Audit-20261227-232603.md); [scanner](../tools/Scan-ClientModules.ps1).

---


### 2026-12-27 — FCB-003 build-layer scan prepared

**Type:** Tool preparation (not a completed client scan)  
**Status:** Successful  
**Goal:** Resolve the distinction between the main binary tree and nested `.lysEB/Install` by identifying all build descriptors, game executables, content containers, and INI files.  
**Client/build identity:** Main-tree descriptor FCB-001: UE 4.12.0 / CL 2870186; nested layer not yet identified.  
**Scope:** Recursive full-tree search of the supplied client root.  
**Tools and versions:** Windows PowerShell 5.1 or later; exact version will be captured in the report.

**Procedure**

Run the committed scanner on the same client root:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\Downloads\Scan-ClientBuildLayers.ps1" -ClientRoot "D:\Path\To\FortniteClient"
```

The report is saved under Documents\\Fortnite-Research-Reports. Upload it to `reports/` in GitHub, preserving its filename.

**Results**
- Added `tools/Scan-ClientBuildLayers.ps1`.
- The tool finds every `Build.version`, reports and hashes those small descriptors, inventories Fortnite client/launcher/server and UnrealPak executables with PE architecture and version metadata, lists all PAK/UTOC/UCAS paths and sizes, and lists every INI path and size.
- It does not hash large containers or executables, inspect container contents, run game binaries, or contact external services.
- No FCB-003 scan result is claimed yet.

**Interpretation:** This is a focused follow-up to FCB-002. It is intended to identify the nested installation's own build descriptor and establish whether both binary trees have corresponding content containers and config sets.

**Unresolved questions / next step:** Run the scanner and upload the Markdown report to `reports/`. Compare descriptor values and PAK paths by relative directory layer before selecting a target.

**Related commit or files:** [FCB-003 scanner](../tools/Scan-ClientBuildLayers.ps1); [report archive](../reports/README.md).

---


### 2026-12-27 — FCB-003: Build-layer and content-container inventory

**Type:** Scan / Inventory / Verification  
**Status:** Completed; two separate engine/client layers established  
**Goal:** Identify all build descriptors, client/launcher executables, game-content PAKs, and INI paths across the supplied client tree.  
**Client/build identity:** Main root UE 4.12.0 / CL 2870186; nested `.lysEB/Install` UE 4.14.0 / CL 3240987.  
**Scope:** Recursive full-tree search of the supplied client directory, including nested installation and CEF resource directories.  
**Tools and versions:** Windows PowerShell 5.1.26100.10248; [`tools/Scan-ClientBuildLayers.ps1`](../tools/Scan-ClientBuildLayers.ps1).  
**Scan timestamp:** 2026-12-27T23:35:18.3052470+02:00.

**Procedure**

The user ran the committed read-only scanner against the client root. The generated Markdown report was uploaded to GitHub.

**Results**
- Two Build.version descriptors:
  - Main `Engine/Build/Build.version`: UE 4.12.0 / CL 2870186; SHA-256 `3AB3B0FBED28F9E28587605B6DE43DBC8B9D7EE791AFA1A22C6EAB837AB88B3C`.
  - Nested `.lysEB/Install/Engine/Build/Build.version`: UE 4.14.0 / CL 3240987; CompatibleChangelist 0; SHA-256 `1DD23C8B628577012610C5E74E56FDA530C97379DB01D1B2A469597293DC2D1C`.
- Main client executable: 50,140,608 bytes, PE x86.
- Nested client executable: 70,151,104 bytes, PE x64.
- Both launchers are 147,968 bytes, PE x86, file/product version 1.0.0.0.
- Two Fortnite game-content PAKs:
  - Main: `FortniteGame/Content/Paks/FortniteGame-WindowsClient.pak`, 13,434,345,568 bytes.
  - Nested: `.lysEB/Install/FortniteGame/Content/Paks/FortniteGame-WindowsClient.pak`, 864,813,522 bytes.
- Numerous additional PAK files are Chromium Embedded Framework resource/locale packs; they are not Fortnite game-content containers.
- No `.utoc` or `.ucas` files reported.
- Four INI files exist; all are under Engine/Programs/CrashReportClient/Config, two in the main layer and two in the nested layer. No FortniteGame gameplay INI appeared in the path list.
- No matching FortniteServer or UnrealPak executable was found under the scanned client root. This does not establish that UnrealPak is not installed elsewhere.
- Report: [`Fortnite-Client-Build-Layers-20261227-233518.md`](../reports/Fortnite-Client-Build-Layers-20261227-233518.md).

**Interpretation:** The folder contains two distinct build layers. The main CL2870186 client is UE4.12 and x86; the nested CL3240987 client is UE4.14 and x64. The top-level folder suffix ends in 3240987, matching the nested descriptor, but the leading value 2252016 is not explained by either descriptor. The OT6.5 project target remains the main UE4.12 / CL2870186 layer; do not mix the nested layer's binaries or game PAK into it. The four loose INIs are CrashReportClient configs, so game config is likely packaged or generated, but this has not yet been verified.

**Unresolved questions / next step:** FCB-004 will locate and version-check UnrealPak outside the client root, verify it can list the main CL2870186 PAK, and then extract only selected runtime config entries to a separate work area. No full PAK extraction or modification is planned.

**Related commit or files:** [FCB-003 dossier](Client-Build-Layer-Audit-FCB-003.md); [generated report](../reports/Fortnite-Client-Build-Layers-20261227-233518.md); [scanner](../tools/Scan-ClientBuildLayers.ps1).

---


### 2026-12-27 — FCB-004 tool prepared: UnrealPak discovery and help probe

**Type:** Tool preparation (not a completed tool scan)  
**Status:** Successful  
**Goal:** Discover UnrealPak installations outside the client folder, associate each candidate with its engine Build.version where possible, and test its command-line help without opening the game PAK.  
**Client/build identity:** Target is main root UE 4.12.0 / CL 2870186; nested UE 4.14.0 / CL 3240987 remains separate.  
**Scope:** Common Epic/Unreal install folders plus any additional directories explicitly supplied to the tool. This is not a full-disk search.  
**Tools and versions:** Windows PowerShell 5.1 or later; exact version will be captured in the report.

**Procedure**

Run the committed tool:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\Downloads\Find-UnrealPak.ps1"
```

If UnrealPak may be installed in another folder, add one or more search roots:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\Downloads\Find-UnrealPak.ps1" -SearchRoots "D:\Tools" "E:\Unreal"
```

The report is saved under Documents\\Fortnite-Research-Reports. Upload the Markdown report to `reports/` in GitHub.

**Results**
- Added `tools/Find-UnrealPak.ps1`.
- The tool searches common Epic/Unreal locations and optional user-supplied roots for `UnrealPak.exe`.
- For each candidate, it records relative location, size, PE architecture, file/product version, and associated Engine Build.version metadata where discoverable.
- It executes only `UnrealPak.exe -Help` with a timeout to capture CLI help. It does not open, list, extract, hash, or modify any PAK.
- No FCB-004 scan result is claimed yet.

**Interpretation:** A candidate with an associated UE 4.12 build descriptor is the preferred tool to test first against the main CL2870186 PAK. A successful help probe is not proof of PAK compatibility; actual listing will be a separate, logged verification.

**Unresolved questions / next step:** Run the tool, inspect its report, and determine whether an appropriate UnrealPak build is already installed. If no candidate is found in the default roots, rerun with additional search paths.

**Related commit or files:** [FCB-004 tool](../tools/Find-UnrealPak.ps1); [report archive instructions](../reports/README.md).

---


### 2026-12-28 — FCB-004: UnrealPak discovery and startup probe

**Type:** Tool discovery / Verification  
**Status:** Completed with limitation; two candidates found, no PAK tested  
**Goal:** Locate UnrealPak binaries outside the client folder and record their associated engine builds.  
**Client/build target:** Main client UE 4.12.0 / CL 2870186; nested UE 4.14.0 / CL 3240987 remains separate.  
**Scope:** Two existing common search roots: Epic Games installations and Unreal Projects. Not a full-disk search.  
**Tools and versions:** Windows PowerShell 5.1.26100.10248; [`tools/Find-UnrealPak.ps1`](../tools/Find-UnrealPak.ps1).  
**Scan timestamp:** 2026-12-28T00:02:09.0709903+02:00.

**Results**
- Two UnrealPak candidates discovered:
  - UE 4.12.5 / CL 3039270, branch `++UE4+Release-4.12`, PE x64, 6,216,640 bytes.
  - UE 4.14.3 / CL 3249277, branch `++UE4+Release-4.14`, PE x64, 6,272,448 bytes.
- The UE 4.12.5 candidate is the closest installed toolchain candidate for the main UE4.12.0 / CL2870186 client, but it is not an exact engine changelist/branch match.
- Both tools were invoked with `-Help`; each exited with code 1 and logged `No files specified to add to pak file`. This was not a successful help display. It only confirms that the process started and emitted UnrealPak logs.
- No PAK file was opened, listed, tested, extracted, or modified.
- Generated report: [`Fortnite-UnrealPak-Discovery-20261228-000209.md`](../reports/Fortnite-UnrealPak-Discovery-20261228-000209.md).

**Interpretation:** Use the UE4.12.5 UnrealPak candidate first for a read-only listing test against the main CL2870186 game PAK. Exact package compatibility remains unknown.

**Related commit or files:** [FCB-004 dossier](UnrealPak-Discovery-FCB-004.md); [generated report](../reports/Fortnite-UnrealPak-Discovery-20261228-000209.md); [discovery tool](../tools/Find-UnrealPak.ps1).

---

### 2026-12-28 — FCB-005 tool prepared: read-only main PAK listing

**Type:** Tool preparation (not a completed PAK test)  
**Status:** Successful  
**Goal:** Test whether the closest installed UnrealPak candidate can parse/list the main CL2870186 Fortnite game PAK and identify packaged INI configuration candidates.  
**Client/build target:** Main root UE 4.12.0 / CL 2870186 only. Do not select the nested UE4.14 PAK for this test.  
**Scope:** One explicitly selected UnrealPak executable and one explicitly selected PAK file.  
**Tools and versions:** Windows PowerShell 5.1 or later; exact version will be captured in the report.

**Procedure**

Download [`tools/List-FortnitePak.ps1`](../tools/List-FortnitePak.ps1) to Downloads. Run it with the UE4.12.5 UnrealPak path discovered by FCB-004 and the main root FortniteGame PAK path:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\Downloads\List-FortnitePak.ps1" -UnrealPakPath "D:\Path\To\UE_4.12\Engine\Binaries\Win64\UnrealPak.exe" -PakPath "D:\Path\To\FortniteClient\FortniteGame\Content\Paks\FortniteGame-WindowsClient.pak" -ClientRoot "D:\Path\To\FortniteClient"
```

The paths above are placeholders; replace them with the actual locations. The script runs only `UnrealPak.exe "<PakPath>" -List`. It creates a Markdown summary and a sanitized full-output text file under Documents\\Fortnite-Research-Reports.

Upload both generated files to the repository's `reports/` folder. Do not upload the game PAK itself.

**Results**
- Added `tools/List-FortnitePak.ps1`.
- The tool records UnrealPak PE architecture, version metadata, associated engine Build.version where discoverable, executable SHA-256, PAK size, process exit code, parsed mount points, parsed entry count, INI candidates, error/warning lines, and the full output file SHA-256.
- The tool does not extract or rewrite PAK contents. It does not hash the PAK.
- No FCB-005 PAK result is claimed yet.

**Interpretation:** Exit code 0 with a non-empty parsed entry list would demonstrate that this tool can read the PAK index. It would not prove every payload can be decompressed or that the game can load all assets.

**Unresolved questions / next step:** Run the listing test on the main CL2870186 PAK. If listing succeeds, review the INI candidates and selectively extract only the necessary configuration files to a separate workbench. If it fails, preserve the raw error output and evaluate tool-version mismatch, encryption, or PAK-format incompatibility before trying the UE4.14.3 candidate.

**Related commit or files:** [FCB-005 listing tool](../tools/List-FortnitePak.ps1); [report archive instructions](../reports/README.md).

---


### 2026-12-28 — FCB-004 tool correction

**Type:** Tool revision  
**Status:** Completed  
**Goal:** Correct the UnrealPak command-line usage probe after the first FCB-004 run showed that `-Help` did not display usage.  
**Change:** Updated `tools/Find-UnrealPak.ps1` so its usage probe invokes UnrealPak with no arguments, rather than passing `-Help`.  
**Reason:** The FCB-004 report showed exit code 1 and `No files specified to add to pak file` for `-Help`. UnrealPak's documented usage is displayed when it is run without arguments. The revised tool aligns with that behavior.  
**Evidence handling:** The original FCB-004 generated report is preserved unchanged; this is a source-tool correction, not a new scan result.  
**Related files:** [Revised discovery tool](../tools/Find-UnrealPak.ps1); [FCB-004 dossier](UnrealPak-Discovery-FCB-004.md).

---



---

### 2026-12-28 — FCB-005: main CL2870186 PAK index listing

**Type:** Read-only package inventory / compatibility verification  
**Status:** Index enumeration completed; nonzero exit code unexplained; no extraction performed  
**Goal:** Determine whether the closest installed UnrealPak can enumerate the main target PAK and identify packaged configuration and project metadata.  
**Client/build target:** Main root UE 4.12.0 / CL 2870186 only. The nested UE 4.14.0 / CL 3240987 PAK was not used.  
**Scan timestamp:** 2026-12-28T01:09:25.2331823+02:00.  
**Environment:** Windows PowerShell 5.1.26100.10248; 30-minute timeout.  
**Tool:** UE 4.12.5 / CL 3039270 UnrealPak, x64, 6,216,640 bytes; executable SHA-256 0C6D323224CA5661D3D21EBD4CFCBD5863C2CC019B139EEE9D7B4F81C01A70BC.  
**Input:** Main FortniteGame-WindowsClient.pak, 13,434,345,568 bytes. PAK hash was not calculated.

**Procedure**

The tool invoked the read-only listing operation:

~~~text
UnrealPak.exe "<main FortniteGame-WindowsClient.pak>" -List
~~~

No extraction, rewrite, patch, or content modification was performed.

**Results**
- Process status: Completed; exit code: **1**.
- 42,280 file-entry lines parsed; the raw output ends with UnrealPak's own 42280 files (13426138260 bytes), (13426138260 filtered bytes) summary.
- 47 INI entries found.
- No explicit Mount point: message was present.
- The raw output size is 6,183,472 bytes; SHA-256: 86AA98564030996FA18A778BFFA63D4A8A71C9D1E1F8064F8BCD15FD0F1B7B54.
- The raw output has no separate --- STDERR --- section and strict severity-prefix review found no Error/Warning/Fatal log lines.

**Important packaged metadata discovery**

The PAK index includes:
- FortniteGame/FortniteGame.uproject — 3,041 bytes.
- FortniteGame/Plugins/OnlineGameplayFramework/OnlineGameplayFramework.uplugin — 512 bytes.
- FortniteGame/Plugins/Social/Social.uplugin — 440 bytes.

FCB-002's no-descriptor finding applied to the loose filesystem scan. FCB-005 extends the scope to packaged PAK entries; the results do not contradict the earlier report.

Selected non-empty game configuration entries include DedicatedServerEngine.ini (317 bytes), DefaultEngine.ini (61,636), DefaultGame.ini (39,644), DefaultGameUserSettings.ini (328), DefaultInput.ini (11,710), Fortnite/AssetMigrations.ini (5,880), and LocGatherConfig.ini (1,574). Two listed files, DefaultDeviceProfiles.ini and DefaultScalability.ini, have size 0.

**Interpretation**

The main PAK index was enumerated to a complete file-count summary. The nonzero process exit remains unexplained and is recorded separately; it must not be represented as a clean process pass or interpreted as proof of corruption. Index enumeration does not establish payload integrity, decompression success, or game playability. The missing explicit mount-point log line is also recorded without inferring an error.

**Report archive**
- [Generated summary](../reports/Fortnite-PAK-Listing-20261228-010925.md)
- [Full raw output](../reports/Fortnite-PAK-Listing-20261228-010925-full-output.txt)
- Raw output SHA-256: 86AA98564030996FA18A778BFFA63D4A8A71C9D1E1F8064F8BCD15FD0F1B7B54.

**Report-tool correction**

The generated summary's broad error/warning filter matched ordinary asset filenames containing words such as Error and Warning. Strict review of the raw file found no log lines with Error/Warning/Fatal severity prefixes and no separate stderr section. The archived report remains unchanged as the original generated evidence. tools/List-FortnitePak.ps1 has been corrected to filter on log severity prefixes and its interpretation has been updated so a non-empty complete listing is considered separately from the process exit code.

**Unresolved questions / next step — FCB-006**

Rerun the revised tools/Find-UnrealPak.ps1 to capture the UE4.12.5 command-line usage by launching it with no arguments. Inspect the exact version-specific usage for a path-filter option. Only then prepare a selective extraction of the non-empty gameplay INIs and the project/plugin descriptors to a separate workbench. Do not full-extract the PAK.

**Related files:** [FCB-005 dossier](PAK-Listing-FCB-005.md); [generated summary](../reports/Fortnite-PAK-Listing-20261228-010925.md); [raw output](../reports/Fortnite-PAK-Listing-20261228-010925-full-output.txt); [listing tool](../tools/List-FortnitePak.ps1).

---

### 2026-12-28 — FCB-005 source-tool correction / FCB-006 preparation

**Type:** Tool correction and next-test preparation  
**Status:** Source changes committed; FCB-006 usage capture pending

- Corrected tools/List-FortnitePak.ps1 so its diagnostic filter matches log severity prefixes (Error, Warning, Fatal) rather than arbitrary words anywhere in a line.
- Updated the tool's interpretation text: a complete listing and final count are evidence of index enumeration; the process exit code is a separate result and must be reviewed independently.
- Corrected tools/Find-UnrealPak.ps1 report wording to accurately state that its probe runs UnrealPak with no arguments, not -Help.
- The generated FCB-005 evidence files were not edited.

**FCB-006 procedure:** Download the revised tools/Find-UnrealPak.ps1 and execute:

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\Downloads\Find-UnrealPak.ps1"
~~~

The scanner searches the same common Epic/Unreal roots and captures no-argument usage output for each candidate. Upload the resulting Markdown report to reports/. Inspect the UE4.12.5 candidate's usage before selecting any extraction arguments. No PAK file is opened by this usage probe.


---

### 2026-12-28 — FCB-006: UE4.12.5 UnrealPak usage capture

**Type:** Tool usage / version-specific extraction capability check  
**Status:** Completed; no selective extraction option documented; no PAK opened  
**Goal:** Capture exact command-line usage for the installed UnrealPak candidates before preparing any extraction.  
**Scan timestamp:** 2026-12-28T01:45:43.4719053+02:00.  
**Environment:** Windows PowerShell 5.1.26100.10248.  
**Scope:** Two existing common roots (Epic Games and Unreal Projects); no recursive search warnings.  
**Evidence:** [Generated report](../reports/Fortnite-UnrealPak-Discovery-20261228-014543.md).

**Results**
- UE4.12.5 / CL3039270 candidate: x64, 6,216,640 bytes.
- UE4.14.3 / CL3249277 candidate: x64, 6,272,448 bytes.
- Both no-argument processes completed with exit code 1 and printed usage. For this probe, exit 1 is expected because the tool reports that no PAK filename was supplied.
- The target UE4.12.5 usage explicitly lists UnrealPak <PakFilename> -Extract <ExtractDir>.
- The target usage does not list -Filter=<filename>, an include list, or a single-entry extraction syntax.
- The UE4.14.3 usage showed the same extraction command and is not the selected build for the main UE4.12 / CL2870186 PAK.
- No PAK file was opened, extracted, modified, or rewritten.

**Version-specific decision**

The usage printed by the actual UE4.12.5 target candidate is authoritative for the installed executable. Do not assume -Filter=<filename> from later UnrealPak releases applies to it. An Epic Developer Community usage example from February 2018 also lists -Extract <ExtractDir> without a filter option; later usage discussions list -Filter=<filename>. References:
- https://forums.unrealengine.com/t/how-to-use-unrealpak-exe-to-build-pak/403533
- https://forums.unrealengine.com/t/inspecting-pak-files/108559

Do not start a full extraction of the 13.4 GB main PAK as the default next step. The decompressed output size is not yet known.

**Next operation — FCB-007**

Evaluate a byte-preserving PAK reader that can extract specific entry paths. First determine the archive's PAK format/version and compression methods; then establish parser support, use a metadata/list-only operation, and extract one small known INI entry to a separate workbench for byte-length and SHA-256 verification. Do not modify the source PAK. Only after this single-entry test passes should the other selected config and descriptor entries be extracted.

**Related files:** [FCB-006 dossier](UnrealPak-Usage-FCB-006.md); [generated report](../reports/Fortnite-UnrealPak-Discovery-20261228-014543.md); [FCB-005 PAK dossier](PAK-Listing-FCB-005.md); [discovery tool](../tools/Find-UnrealPak.ps1).


---

### 2026-12-28 — FCB-007: repak reader candidate and read-only compatibility test prepared

**Type:** Tool evaluation / read-only PAK parser test preparation  
**Status:** Candidate selected; local test pending; no PAK extraction performed  
**Goal:** Replace unsupported selective extraction in the installed UnrealPak with a reader that supports individual paths, while preserving the original PAK.

**Candidate and provenance**
- Project: https://github.com/trumank/repak
- Release: v0.2.3
- Windows x64 release ZIP: https://github.com/trumank/repak/releases/download/v0.2.3/repak_cli-x86_64-pc-windows-msvc.zip
- GitHub release-published ZIP SHA-256: 6720d602144d75df477a99d5bedb6ea780997546afc335901d4937cafeaa73fa.
- The project's compatibility table documents PAK version 3 read support for UE4.3–4.15. Target UE4.12 is inside that range, but the exact PAK version/compression must be confirmed from the actual archive.

**Source review**
- The CLI provides info/list operations, unpack with repeatable include filters, and get for one path to stdout.
- The reader parses the index initially and reads payload data on demand.
- unpack checks normalized output paths remain within the chosen output directory.
- Compression support depends on configured features and the archive's actual method. Do not assume all possible compression backends are available in the Windows release.

**Tool added**
- Test-FortnitePakReader.ps1 independently checks the legacy v1–v3 44-byte footer and index SHA-1 when the archive exactly matches that layout.
- It runs repak --version, info, and list, using the reported mount point for the list path prefix.
- It records the actual archive version, mount point, encryption flag, used compression, entry count, selected entry paths, executable hash, raw list hash, and exit codes.
- Output is a Markdown report and full text path list in Documents/Fortnite-Research-Reports.
- It performs no extraction and opens the PAK read-only.

**FCB-007 procedure**
1. Download the pinned v0.2.3 x64 Windows ZIP.
2. Verify its SHA-256 equals 6720d602144d75df477a99d5bedb6ea780997546afc335901d4937cafeaa73fa before expanding or executing.
3. Download and run the committed read-only test script.
4. Upload the Markdown report and full path listing to reports/.
5. Compare actual version, mount point, compression/encryption, list count, and selected entry paths before any payload extraction.

**Next operation — FCB-008**
Only after FCB-007 passes, extract the 317-byte DedicatedServerEngine.ini entry alone into a separate workbench and verify its resulting length and SHA-256. Do not run a broad unpack or modify the original client/PAK.

**Related files:** [FCB-007 dossier](PAK-Reader-Evaluation-FCB-007.md); [reader test script](../tools/Test-FortnitePakReader.ps1); [repak README](https://github.com/trumank/repak/blob/master/README.md); [repak CLI implementation](https://github.com/trumank/repak/blob/master/repak_cli/src/main.rs).


### FCB-007 source review addendum — Oodle runtime dependency

The selected repak CLI Windows build declares Oodle in its default feature set. Its Oodle loader source defines a specific Windows DLL name/version, downloads it on-demand if missing, checks the downloaded bytes against a hard-coded SHA-256, and writes the DLL beside the repak executable. The metadata-only info/list test does not decompress payloads and should not invoke this loader.

Before any selected-file extraction, inspect the reported used-compression methods. If Oodle is present, record the external DLL behavior as a separate dependency and make an explicit decision before allowing the first decompression. Do not treat the DLL download as part of the read-only FCB-007 scan.

Source: https://github.com/trumank/repak/blob/master/oodle_loader/src/lib.rs and https://github.com/trumank/repak/blob/master/repak_cli/Cargo.toml.


---

### 2026-12-28 — FCB-007 invocation correction

**Type:** Procedure correction / user-run blocker diagnosis  
**Status:** Corrected; no scan result produced by the failed invocation  
**Observed error:** PowerShell reported a missing argument for mandatory parameter `RepakPath`.  
**Cause:** The invocation supplied `$repak` from an earlier installation block/session. PowerShell variables do not persist into a separate PowerShell session; in the run that produced the error, `$repak` was empty. Argument binding stopped before Test-FortnitePakReader.ps1 inspected the PAK.  
**Impact:** No repak metadata/list command was run and no PAK content was read, extracted, or modified by this failed attempt. This is not a PAK-format or repak compatibility failure.  
**Correction:** Updated the FCB-007 dossier to include a single self-contained PowerShell block that locates repak.exe under `%USERPROFILE%\Tools\repak-0.2.3`, checks `repak --version`, verifies the test script and PAK paths, and invokes the script directly in the same PowerShell session.  
**Next step:** Rerun the corrected command in [FCB-007 dossier](PAK-Reader-Evaluation-FCB-007.md). Only upload a generated report if the script actually reaches its report-writing stage.


---

### 2026-12-28 — FCB-007: repak metadata and index listing succeeded; footer probe corrected

**Type:** Read-only PAK compatibility test  
**Execution:** 2026-12-28T02:52:32.2350164+02:00 (local, +02:00)  
**Status:** repak info/list passed; footer/index SHA-1 check pending corrected rerun  
**Target:** Main root FortniteGame-WindowsClient.pak, UE4.12.0 / CL2870186 layer only.

**Archived output**
- Summary: [Fortnite-PAK-Reader-Test-20261228-025232.md](../reports/Fortnite-PAK-Reader-Test-20261228-025232.md)
- Full listing: [Fortnite-PAK-Reader-Test-20261228-025232-full-list.txt](../reports/Fortnite-PAK-Reader-Test-20261228-025232-full-list.txt)
- Summary Git blob SHA: abcdb62a4b152b44ecb6f3df090eeca224b69293
- Full listing Git blob SHA: b3e56767926aa2a2d464ddf55264562be06434eb

**Environment and inputs**
- PowerShell 5.1.26100.10248.
- repak_cli 0.2.3; executable size 4,541,952 bytes.
- repak executable SHA-256: FCD538E5994B9BB833622D425AE346F4E0692F02D4B0025114A559F9B6286022.
- Main PAK size: 13,434,345,568 bytes.

**Results**
- repak version probe exit code 0.
- repak info exit code 0; format V3; mount point ../../../; encrypted index false; used compression methods None; 42,280 file entries.
- repak list exit code 0; 42,280 non-empty listed paths.
- The target FortniteGame config and project/plugin descriptors were present in the listing, including DedicatedServerEngine.ini, DefaultEngine.ini, DefaultGame.ini, FortniteGame.uproject, OnlineGameplayFramework.uplugin, and Social.uplugin.
- No PAK payload was decompressed or extracted. No client or PAK content was modified.
- Earlier FCB-005 UnrealPak listing independently records DedicatedServerEngine.ini as 317 bytes.

**Test-script defect**
- Footer inspection failed before reading the footer because Windows PowerShell 5.1 could not bind [Math]::Min(256, 13434345568) to a common Int32 overload.
- This is a script type-overload bug; it does not invalidate the successful repak info/list results and is not evidence of PAK corruption.
- Corrected tools/Test-FortnitePakReader.ps1 to use 256 directly when the PAK is at least 256 bytes. The next rerun should produce the footer version, index offset/size, and stored-versus-computed index SHA-1 comparison.
- Do not extract until that verification is complete.

**FCB-008 target confirmed**
- Exact PAK path: FortniteGame/Config/DedicatedServerEngine.ini.
- Earlier UnrealPak listing reports stored size 317 bytes.
- Next: after footer/index SHA-1 matches, extract only this entry to a separate workbench and independently hash the output.



### 2026-12-28T03:21:04+02:00 — FCB-008 selective extraction tool prepared

**Type:** Tool preparation / source review (not a completed client extraction)  
**Status:** Prepared; local execution pending  
**Goal:** Prepare a fail-closed, one-file payload extraction test for the main UE4.12 / CL2870186 PAK.  
**Client/build identity:** Main root UE 4.12.0 / CL 2870186; main PAK is expected to be 13,434,345,568 bytes. The nested UE4.14 / CL3240987 PAK is not a valid input.  
**Scope:** One path only: `FortniteGame/Config/DedicatedServerEngine.ini`.  
**Tools and versions:** Windows PowerShell 5.1 target; repak_cli 0.2.3 source at tag v0.2.3 reviewed. The new script has not yet been executed on the owner's Windows machine.

**Procedure prepared**

Added `tools/Extract-FortnitePakFile.ps1`. Its command line uses repak v0.2.3's `unpack --include <path> --output <directory>` syntax. Source review of the pinned v0.2.3 CLI confirms that include filters are applied to paths after stripping the mount prefix, and that unpack checks output paths do not escape the destination.

**Results**
- The tool verifies the repak executable's SHA-256 against the binary recorded by FCB-007, then repeats the corrected legacy footer check and requires the stored index SHA-1 to match the computed index SHA-1 before extraction.
- It requires repak 0.2.3, PAK V3, mount point `../../../`, unencrypted index, no used compression methods, and the exact target entry in the PAK listing.
- It checks the input filename, expected main-PAK byte size, and `FortniteGame/Content/Paks` hierarchy to reject the known nested build.
- It writes to a new timestamped workbench directory and refuses an output root inside the inferred client directory.
- It verifies exactly one output file and the expected 317-byte size, then records the extracted file's SHA-256 in a sanitized Markdown report.
- No local client PAK was opened or extracted during this tool-preparation step. No client file or payload was modified. No FCB-008 run report exists yet.

**Interpretation:** FCB-008 now integrates the corrected footer/index verification as a precondition, so a separate FCB-007 footer rerun is not required before attempting the controlled extraction. The script's actual behavior still needs to be established by the owner's local run.

**Unresolved questions / next step:** Run the documented command in [FCB-008 dossier](PAK-Selective-Extraction-FCB-008.md). Upload only its generated Markdown report to `reports/`. Review the extracted INI locally; do not upload the game payload.

**Related files:** [FCB-008 dossier](PAK-Selective-Extraction-FCB-008.md); [selective extraction tool](../tools/Extract-FortnitePakFile.ps1); [repak v0.2.3 CLI source](https://github.com/trumank/repak/blob/v0.2.3/repak_cli/src/main.rs).


### 2026-12-28T03:35:02+02:00 — FCB-008 execution-policy invocation note

**Type:** Operator-invocation correction (not a PAK test)  
**Status:** Guidance corrected; extraction not yet run  
**Goal:** Resolve a Windows PowerShell script-launch block without changing persistent machine or user policy.  
**Environment:** User reported Windows PowerShell refusing to load `Downloads\\Extract-FortnitePakFile.ps1` because script execution was disabled. The error occurred at the invocation line, before the extraction script body ran.

**Correction**
- In the same PowerShell process, use `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force`, then rerun the existing `& $script -RepakPath $repakItem.FullName -PakPath $pak` command.
- Process scope is temporary and disappears when that PowerShell process closes. Do not lower LocalMachine or CurrentUser policy for this test.
- If an enforced Group Policy overrides the process setting, stop and report the effective policy rather than attempting to bypass organizational controls.

**Results and limitations**
- The reported error is a local script execution-policy block, not evidence of a PAK, repak, footer, or extraction failure.
- The script did not execute, so no FCB-008 preflight or extraction result exists from this attempt.
- No client file or PAK was opened or modified by this failed invocation.

**Next step:** Apply the process-scope setting in the existing PowerShell window and rerun the FCB-008 command. Upload the generated report whether the test succeeds or its internal preflight fails.

**Related file:** [FCB-008 dossier](PAK-Selective-Extraction-FCB-008.md).


### 2026-12-28 — FCB-008: Selective PAK payload extraction passed

**Type:** Verification / Selective extraction  
**Status:** Successful  
**Goal:** Verify the main PAK's legacy footer/index checksum, then extract one exact configuration payload to an isolated workbench and hash it.  
**Client/build identity:** Main root UE 4.12.0 / CL 2870186. Input PAK filename and size matched the main-client preconditions.  
**Scope:** Footer and index verification plus only `FortniteGame/Config/DedicatedServerEngine.ini`.  
**Tools and versions:** Windows PowerShell 5.1; repak_cli 0.2.3; committed `tools/Extract-FortnitePakFile.ps1`.  
**Run timestamp:** 2026-12-28T03:36:16.6346618+02:00.

**Procedure**

The owner ran the committed FCB-008 script against the main PAK. The script checked the repak executable hash, PAK identity, footer/index bounds and digest, repak metadata, exact indexed path, isolated output directory, and exact one-file extraction before reporting success.

**Results**
- repak version: `repak_cli 0.2.3`.
- repak executable SHA-256: `FCD538E5994B9BB833622D425AE346F4E0692F02D4B0025114A559F9B6286022`; matched the FCB-007 pinned value.
- PAK size: 13,434,345,568 bytes.
- Footer version: 3.
- Index offset: 13,428,379,100.
- Index size: 5,966,424 bytes.
- Stored footer index SHA-1: `27372249e359120174f79fc56d0ea3719a4dd938`.
- Computed index SHA-1: `27372249e359120174f79fc56d0ea3719a4dd938`.
- Footer/index SHA-1 result: **MATCH**.
- repak metadata: V3, mount point `../../../`, encrypted index false, used compression methods None.
- The exact target path was listed; repak selective unpack exit code 0.
- Extracted output count: 1 file.
- Extracted payload size: 317 bytes, matching the earlier UnrealPak listing.
- Extracted payload SHA-256: `527EEE35A59F7FCDFFB8BADD27A5CA2CB445346EB3A44E22F863362FDF0E1A2D`.
- Sanitized report: [`reports/Fortnite-PAK-Selective-Extraction-FCB-008-20261228-033616.md`](../reports/Fortnite-PAK-Selective-Extraction-FCB-008-20261228-033616.md).
- No extracted game payload was uploaded. The report states that the original PAK was opened read-only and not rewritten.

**Interpretation:** The legacy footer/index digest verifies against the actual index bytes, and this one selected payload can be extracted by repak. This is stronger evidence than listing alone, but it does not certify every PAK payload or establish server availability.

**Unresolved questions / next step:** Inspect the extracted INI locally. Its contents were intentionally not uploaded to GitHub. Use its sections and referenced settings to guide the next small, evidence-driven configuration and descriptor inspection. Keep API/profile emulation and actual mission/gameplay server research separate.

**Related files:** [FCB-008 dossier](PAK-Selective-Extraction-FCB-008.md); [FCB-008 extraction tool](../tools/Extract-FortnitePakFile.ps1); [FCB-008 report](../reports/Fortnite-PAK-Selective-Extraction-FCB-008-20261228-033616.md).


### 2026-12-28T03:56:07+02:00 — FCB-008 configuration content reviewed

**Type:** Configuration inspection / evidence correlation  
**Status:** Partial; dedicated map path corroborated, game-mode implementation and custom MCP option unresolved  
**Goal:** Interpret the owner-supplied contents of the extracted DedicatedServerEngine.ini and correlate its map reference against the main PAK path inventory.  
**Client/build identity:** Main root UE 4.12.0 / CL 2870186; FCB-008 extraction passed.  
**Scope:** Complete 317-byte `FortniteGame/Config/DedicatedServerEngine.ini` content as pasted by the owner; full main PAK path list; exact map asset size from the UnrealPak listing.

**Observed configuration**
- `ServerDefaultMap=/Game/Maps/FortniteEmptyDedicated`.
- `GlobalDefaultServerGameMode="/Script/FortniteGame.FortGameModeEmptyDedicated"`.
- `LogBeacon=verbose`, `LogNet=verbose`, `LogOnline=log`, and `LogOnlineGame=log`.
- Under `[OnlineSubsystemMcp]`, `bEnableDefaultServiceTracker=false`.

**Correlated archive evidence**
- The repak full listing contains `FortniteGame/Content/Maps/FortniteEmptyDedicated.umap`.
- The earlier UnrealPak full listing reports that map asset as 5,938 bytes.
- The game-mode class reference identifies the `FortniteGame` script package and class name, but no class implementation has yet been confirmed.
- No path named OnlineSubsystemMcp or MCP plugin appeared in the narrow 18-result path-name filter; this is only a filename observation, not proof that its code is absent or not embedded in another module.

**Interpretation**
- The client package contains both the dedicated-server configuration and the map asset it names. This is evidence of a configured dedicated-server startup path.
- The script-class reference still needs module/binary verification.
- Epic's [Online Beacons documentation](https://dev.epicgames.com/documentation/unreal-engine/using-online-beacons-in-unreal-engine) explains that `LogBeacon` logs beacon network traffic and `LogNet` is useful for network diagnostics. This is general Unreal behavior and does not prove which Fortnite runtime objects use beacons.
- The precise meaning of the custom `bEnableDefaultServiceTracker=false` property remains unknown without its implementation or further configuration context.

**Unresolved questions / next step:** Run FCB-009 to extract seven exact paths: Engine BaseEngine.ini, FortniteGame DefaultEngine.ini, DefaultGame.ini, FortniteGame.uproject, OnlineGameplayFramework.uplugin, Social.uplugin, and FortniteEmptyDedicated.umap. Review the text files locally; retain the map asset locally and report only its size/hash. Then identify modules, plugin dependencies, networking configuration and possible runtime class locations.

**Related files:** [FCB-008 dossier](PAK-Selective-Extraction-FCB-008.md); [FCB-009 procedure](Configuration-and-Dependency-Inspection-FCB-009.md); [FCB-009 tool](../tools/Extract-FortniteDependencies-FCB009.ps1); [PAK path listing](../reports/Fortnite-PAK-Reader-Test-20261228-025232-full-list.txt).

### 2026-12-28T04:19:41+02:00 — FCB-009: Configuration, descriptors, and dedicated map extraction passed

**Type:** Verification / Selective PAK extraction  
**Status:** Successful  
**Goal:** Validate the main PAK footer/index identity and selectively extract seven exact configuration, project/plugin descriptor, and dedicated-map entries for local inspection.  
**Client/build identity:** Main root UE 4.12.0 / CL 2870186 only.  
**Scope:** Footer/index verification; PAK metadata; seven allow-listed paths. No recursive extraction and no client modifications.  
**Tools and versions:** repak_cli 0.2.3; committed tools/Extract-FortniteDependencies-FCB009.ps1. The report does not capture the exact PowerShell host version.

**Procedure**

The owner ran the committed FCB-009 extraction tool according to [the FCB-009 dossier](Configuration-and-Dependency-Inspection-FCB-009.md). The report records repak metadata/listing and one selective unpack operation covering the seven exact allow-listed paths.

**Results**
- Archived report: [Fortnite-PAK-Dependency-Extraction-FCB-009-20261228-041941.md](../reports/Fortnite-PAK-Dependency-Extraction-FCB-009-20261228-041941.md); Git blob SHA e7aeaab4cd06325e9208e8a1c6989cbcac9c50e5.
- Run timestamp: 2026-12-28T04:19:41.2339243+02:00.
- Main PAK size: 13,434,345,568 bytes.
- repak executable SHA-256: FCD538E5994B9BB833622D425AE346F4E0692F02D4B0025114A559F9B6286022; matches the pinned FCB-007 value.
- Footer version 3; stored and computed index SHA-1 both 27372249e359120174f79fc56d0ea3719a4dd938 (MATCH).
- Index offset 13,428,379,100; index size 5,966,424 bytes.
- PAK V3, mount point ../../../, unencrypted index, and no used compression methods reported.
- repak list exit code 0; repak unpack exit code 0.
- Exactly seven extracted files, total expected/output payload 301,000 bytes; every output size matched its expected size:
  - Engine/Config/BaseEngine.ini — 189,789 bytes; SHA-256 8EDBD741D76296E5E83574EB35C4B2F2466941E4AEED2C8515E792436381F205.
  - FortniteGame/Config/DefaultEngine.ini — 61,636 bytes; SHA-256 F2345F536903BB8CB0D8400B66589427F9534D5D15740C3F7BABED69DB012D40.
  - FortniteGame/Config/DefaultGame.ini — 39,644 bytes; SHA-256 47D36F34B513F12F328D8CF575506DB4C394D3B4F793D92A39B7176C7453DAC8.
  - FortniteGame/FortniteGame.uproject — 3,041 bytes; SHA-256 50A9831D76E0D2792FA3FBBE378098DBCF9780DCD4AF38FB78CA221D82B3A067.
  - FortniteGame/Plugins/OnlineGameplayFramework/OnlineGameplayFramework.uplugin — 512 bytes; SHA-256 D895771894CBABE1BCEB6650BAA31F69B49EE628F61D2B94C4340B39895C6E29.
  - FortniteGame/Plugins/Social/Social.uplugin — 440 bytes; SHA-256 B769DB52A53C00D30839254B0E26736E5AD6F76BCE415BF82CB975156A621B22.
  - FortniteGame/Content/Maps/FortniteEmptyDedicated.umap — 5,938 bytes; SHA-256 E44358F91CDDFDF883C2686FB6B55A97BA417549089349653E3AE3B40D1939C0.
- The extracted text content was not included in the report and has not yet been reviewed. The map is a binary cooked asset and was not uploaded.
- The report states that the original PAK was opened read-only; the extraction did not patch or rewrite client files.

**Interpretation**
- This verifies successful reading and extraction of these seven indexed payloads and confirms their reported sizes. The file SHA-256 values identify the extracted outputs; they are not independent reference hashes from an external source.
- The PAK footer/index digest verifies the archive index, not every payload in the archive.
- Presence of the dedicated-map asset and a game-mode class reference in configuration still does not establish that the main client contains a runnable dedicated-server target or the implementation of FortGameModeEmptyDedicated.
- Plugin descriptor presence does not establish that plugin binaries/modules are present or loadable.

**Unresolved questions / next step:** Review the extracted text files locally: BaseEngine.ini, DefaultEngine.ini, DefaultGame.ini, FortniteGame.uproject, OnlineGameplayFramework.uplugin, and Social.uplugin. Extract declared project/plugin modules, enabled-plugin dependencies, network driver definitions, OnlineSubsystem settings, relevant game/server defaults, and any MCP/service endpoint references. Then perform a bounded module/class investigation for FortGameModeEmptyDedicated and the required plugin implementations. Keep API/profile service work separate from the gameplay/mission server.

**Related files:** [FCB-009 dossier](Configuration-and-Dependency-Inspection-FCB-009.md); [FCB-009 report](../reports/Fortnite-PAK-Dependency-Extraction-FCB-009-20261228-041941.md); [FCB-009 extraction tool](../tools/Extract-FortniteDependencies-FCB009.ps1).

### 2026-12-28 — FCB-010: Filtered configuration inspection tool prepared

**Type:** Tool preparation / workflow correction  
**Status:** Prepared; local execution pending  
**Goal:** Replace an excessively long PowerShell console dump with a bounded Markdown report for FCB-009 configuration and Unreal descriptors.  
**Client/build identity:** Main root UE 4.12.0 / CL 2870186; inputs are the seven-file FCB-009 workbench extraction.  
**Scope:** Three JSON descriptors and three INI files. The binary dedicated map is excluded. No game launch, network access, or client modification.

**Procedure prepared**

The committed `tools/Inspect-FortniteConfig-FCB010.ps1` parses the .uproject and two .uplugin descriptors, filters INI sections/settings for network, Beacon, OnlineSubsystem, MCP, server, map, game-mode and related keys, records line numbers and source file hashes, redacts common credential-like key names and URL query secrets, and writes a timestamped Markdown report under Documents\\Fortnite-Research-Reports. The combined INI match limit defaults to 220 and can be raised with `-MaxMatches`.

**Results**
- Tool committed: [Inspect-FortniteConfig-FCB010.ps1](../tools/Inspect-FortniteConfig-FCB010.ps1).
- Procedure: [FCB-010 dossier](Configuration-and-Module-Triage-FCB-010.md).
- The tool prints only the report path, byte size, SHA-256, and match count; it does not dump configuration contents to the console.
- The tool has not yet been run against the owner's local FCB-009 workbench. No FCB-010 findings are claimed.

**Unresolved questions / next step:** Owner runs the tool, manually checks the generated report for any private values, uploads only the Markdown report to `reports/`, and asks for review. Then inspect declared modules, plugins, network driver definitions and online/MCP service settings. Do not upload extracted game files.

**Related files:** [FCB-010 dossier](Configuration-and-Module-Triage-FCB-010.md); [FCB-010 tool](../tools/Inspect-FortniteConfig-FCB010.ps1); [FCB-009 extraction report](../reports/Fortnite-PAK-Dependency-Extraction-FCB-009-20261228-041941.md).

**Post-commit implementation review (tool corrections; still not a local execution):**
- The report writer uses UTF-8 without a BOM for Windows PowerShell 5.1 compatibility.
- Credential redaction covers matching key names in JSON descriptors and INI settings, plus common URL query-secret parameters. Manual review is still required before upload.
- The loop variable was renamed from PowerShell's automatic `$input` variable to `$sourceFile` to avoid automatic-variable shadowing.
- These are source-level corrections only. The tool has not been run against the owner's workbench and no FCB-010 output or findings are claimed.
- Final tool blob SHA: `6b3fd92ddd0bbc3e296065f7819c18ad411b6eb3`.
### 2026-12-28T04:26:51+02:00 — FCB-010: First configuration and module triage report reviewed

**Type:** Configuration inspection / descriptor analysis  
**Status:** Partial — descriptor findings reviewed; INI candidate output truncated at the 220-line global cap  
**Client/build identity:** Main root UE 4.12.0 / CL 2870186, inherited from FCB-009 verified extraction.  
**Scope:** Three JSON descriptors and keyword-filtered candidates from BaseEngine.ini and DefaultEngine.ini. DefaultGame.ini was not reached because the global cap was exhausted.

**Report and input identity**
- Report: [Fortnite-Configuration-Inspection-FCB-010-20261228-042651.md](../reports/Fortnite-Configuration-Inspection-FCB-010-20261228-042651.md); Git blob SHA `c9337072ce9e8e9860cc38c4325992e8cdfcb6fd`.
- PowerShell: 5.1.26100.10248. Run timestamp: `2026-12-28T04:26:51.1108953+02:00`.
- The six text inputs' size and SHA-256 values match the FCB-009 extraction report, so this run analyzed the expected extracted files.

**Observed descriptor findings**
- `FortniteGame.uproject` declares six modules. Notably, `FortniteServer` is declared with module type `ServerOnly`; `FortniteGame` is `Runtime`.
- `Social.uplugin` declares a `Social` Runtime module; the project plugin list explicitly enables Social.
- `OnlineGameplayFramework.uplugin` is marked `EnabledByDefault: true` and describes online gameplay service code, but its descriptor declares only two Editor modules: `ExcelBridgeEditor` and `LootTables`. No Runtime module is declared in this descriptor.
- The .uproject plugin list as extracted does not explicitly list OnlineGameplayFramework. The descriptor's EnabledByDefault field alone does not establish that a runtime module is available or loaded.

**Observed INI findings**
- BaseEngine generic default GameNetDriver and DemoNetDriver definitions were reported. Project DefaultEngine clears the inherited NetDriverDefinitions array, then declares GameNetDriver and BeaconNetDriver using `OnlineSubsystemUtils.IpNetDriver`.
- BaseEngine defaults: OnlineSubsystemMcp bEnabled=false, Steam bEnabled=false, Null bEnabled=true. These are base defaults and may be overridden by project settings or runtime code.
- BaseEngine generic URL ports are 7777 and 7778; BaseEngine BeaconHost ListenPort is 15000; `[Nadzorca]` records StartingEnginePort 5000 and StartingBeaconPort 15000. The custom Nadzorca section's owner and behavior are unresolved.
- Project DefaultEngine identifies FortGameInstance, FortniteEntry, FortniteEmptyDedicated, FortniteTransition, FortniteServer.FortGameModeZone as GlobalDefaultGameMode, and FortniteGame.FortGameModeEmptyDedicated as GlobalDefaultServerGameMode.
- Project-specific PartyBeaconHost and OnlineBeacon timeout configuration is present.
- The FCB-010 report listed MCP-related section names in DefaultEngine.ini, including McpProfile, FortMcpProfileAccount, OnlineIdentityMcp, OnlineSessionMcp, OnlineGameAccessMcp, OnlineStoreMcp, and Xmpp, but the cap prevented the setting lines from being recorded.

**Interpretation and limitations**
- `FortniteServer` ServerOnly is a strong project-metadata lead for a server target, not evidence that a compatible server executable or module is included in the installed main client.
- FCB-002 previously found no `.modules` or `.target` manifests and no separately named dedicated/server executable; the main root shipping executable was the client target. No FortniteServer implementation or either configured game-mode class has yet been located.
- The 220-line output cap was reached during DefaultEngine.ini; DefaultGame.ini was not scanned in the report. This is a report-generation limitation, not evidence that DefaultGame.ini lacks relevant settings.

**Superseded by the complete 04:32 run below:** rerun with `-MaxMatches 500` captured the remaining DefaultEngine MCP candidates and DefaultGame candidates. The follow-on task is the FCB-011 targeted binary/module inventory; keep any ServerOnly code discovery separate from runtime confirmation.

**Related files:** [FCB-010 dossier](Configuration-and-Module-Triage-FCB-010.md); [FCB-010 report](../reports/Fortnite-Configuration-Inspection-FCB-010-20261228-042651.md); [FCB-010 tool](../tools/Inspect-FortniteConfig-FCB010.ps1); [FCB-002 binary/module audit](../reports/Fortnite-Client-Module-Audit-20261227-232603.md).

### 2026-12-28T04:32:18.6081804+02:00 — FCB-010: Complete filtered configuration and module triage reviewed

**Type:** Configuration inspection / project and module dependency analysis  
**Status:** Complete for the defined six text inputs; candidate filter is not a full semantic dump  
**Client/build identity:** Main root UE 4.12.0 / CL 2870186; all six input hashes match the FCB-009 extraction report.  
**Scope:** Three JSON descriptors and keyword/section candidates from BaseEngine.ini, DefaultEngine.ini, and DefaultGame.ini. No game launch, binary scan, or network activity.

**Report**
- Complete report: [Fortnite-Configuration-Inspection-FCB-010-20261228-043218.md](../reports/Fortnite-Configuration-Inspection-FCB-010-20261228-043218.md); Git blob SHA `3246e0689f475193b045eb7098ca58080f06ce2e`.
- First 220-line-capped report preserved: [Fortnite-Configuration-Inspection-FCB-010-20261228-042651.md](../reports/Fortnite-Configuration-Inspection-FCB-010-20261228-042651.md).
- Complete run includes 189 BaseEngine, 82 DefaultEngine, and 198 DefaultGame candidate lines. No global limit message appeared.

**Additional MCP/network findings**
- Project DefaultEngine sets `OnlineSubsystem.DefaultPlatformService=MCP` and `bHasVoiceEnabled=false`.
- Project MCP configuration sets `bEnabled=true`, `bEnableXmpp=true`, `bEnableNotificationHandler=true`, `bEnableNotificationTransportManager=true`, `bEnableNotificationTransportXmpp=true`, and `bEnableDefaultServiceTracker=true`.
- MCP profile route templates include client profile, dedicated-server profile, cheat profile, storefront catalog, Homebase view, and Outpost view. These are relative API paths with account/profile substitutions, not complete base URLs.
- The project config enables XMPP reconnect, supplies OnlineSession and OnlineGameAccess HTTP retry settings, and sets OnlineStoreMcp StoreNamespace=fn. XMPP configuration is friend-only for private chat.
- `FortMcpWorlds.EnumerateWorldsUrl` points to `/api/matchmaking/session/search`.
- Project DefaultEngine and the dedicated-server-specific INI disagree on `bEnableDefaultServiceTracker` (true in DefaultEngine, false in DedicatedServerEngine). The effective value depends on the loaded configuration set.
- No base hostname for the relative MCP route templates is established by this filtered report.

**Additional DefaultGame findings**
- Game-mode aliases map `ded`, `zone`, `keep`, `manor`, and `outpost` to classes in the FortniteGame/FortniteServer script packages; `pvp` aliases point to cooked Blueprint assets.
- `FortGameModeZone` has `bCriticalMissionEligible=true`; the reported PvP base and Outpost values are false.
- `FortMcpWorlds` provides the session-search route. Game session MaxPlayers is 4 and default party size is 5.
- Numerous QA/playtest CheatScript grant commands are present in DefaultGame.ini. They are test configuration, not the intended normal-progression baseline and must not be wired as default startup actions.

**Interpretation**
- FCB-010 confirms a server-only module declaration, server-mode aliases, MCP API route templates, and Beacon/IP network configuration. It materially narrows the architecture under investigation.
- These descriptors/configuration references do not prove that the declared server module's object code is present in the installed main client. FCB-002 previously found no `.modules`/`.target` manifests and no separately named server executable.
- The filtered output captures likely relevant settings but is not a complete dump of every INI entry.

**Next step:** Target the main CL2870186 PE images and module directories for `FortniteServer`, `FortGameModeZone`, `FortGameModeEmptyDedicated`, and OnlineSubsystemMcp identifiers. Record both positive hits and bounded negative results. Keep client binary/runtime identity separate from the nested UE4.14 layer.

**Related files:** [FCB-010 dossier](Configuration-and-Module-Triage-FCB-010.md); [complete FCB-010 report](../reports/Fortnite-Configuration-Inspection-FCB-010-20261228-043218.md); [first FCB-010 report](../reports/Fortnite-Configuration-Inspection-FCB-010-20261228-042651.md); [FCB-002 module audit](../reports/Fortnite-Client-Module-Audit-20261227-232603.md).

### 2026-12-28 — FCB-011: FortniteServer binary and module scan prepared

**Type:** Tool preparation / targeted binary investigation  
**Status:** Superseded by the completed run at 2026-12-28T14:26:18.6724131+02:00, recorded below.  
**Goal:** Test whether the main UE 4.12.0 / CL 2870186 client root contains a separate FortniteServer binary/module or embeds identifiers for the configured server-only module and classes.  
**Scope:** Main-root `Engine/Binaries/Win32` and `FortniteGame/Binaries` EXE/DLL files; `.modules`/`.target` manifests and Fortnite/server-named file inventory outside the nested `.lysEB` layer; selected ASCII/UTF-16LE identifier strings.  
**Tools:** Windows PowerShell 5.1; committed `tools/Scan-FortniteServerBinaries-FCB011.ps1`.

**Procedure prepared**

The tool first validates the main root's `Engine/Build/Build.version` against UE 4.12.0 / CL 2870186. It inventories EXE/DLL files under the two main binary roots, records PE machine architecture, size, and SHA-256, searches for module/target manifests and relevant filenames outside `.lysEB`, then scans the bounded binaries for known FortniteServer/game-mode/MCP identifiers encoded as ASCII or UTF-16LE. It writes a Markdown report under Documents and prints only the report path and summary metrics.

**Safety/limits**
- The nested `.lysEB` UE4.14 layer is excluded.
- The PAK, binaries, and client configuration are not modified; no executable is launched.
- Engine ThirdParty binaries and the PAK are outside the embedded string scan.
- Positive string hits are not proof of class registration or server readiness; no hits are not proof of absence.

**Results**
- Tool: [Scan-FortniteServerBinaries-FCB011.ps1](../tools/Scan-FortniteServerBinaries-FCB011.ps1).
- Procedure: [FCB-011 dossier](FortniteServer-Binary-Investigation-FCB-011.md).
- Final source blob SHA after zero-hit summary correction: `c033b2285fc251dbc59e68239e1894534102f968`.
- The local scan subsequently completed; findings are recorded in the later FCB-011 execution entry.

**Next step (superseded):** Run the documented command against the main CL2870186 client root. This was completed and archived in the later FCB-011 execution entry.

**Related files:** [FCB-011 dossier](FortniteServer-Binary-Investigation-FCB-011.md); [FCB-011 tool](../tools/Scan-FortniteServerBinaries-FCB011.ps1); [FCB-010 complete report](../reports/Fortnite-Configuration-Inspection-FCB-010-20261228-043218.md); [FCB-002 module audit](../reports/Fortnite-Client-Module-Audit-20261227-232603.md).

### 2026-12-28T14:26:18.6724131+02:00 — FCB-011: Main-root FortniteServer binary scan completed

**Type:** PE inventory / embedded-string search / module inventory  
**Status:** Successful bounded scan; dedicated server not located in the selected binary scope  
**Client/build identity:** UE 4.12.0 / CL 2870186 / `++Fortnite+Release-Live`, validated from the main root's Build.version.  
**Environment:** Windows PowerShell 5.1.26100.10248.  
**Scope:** Main-root `Engine/Binaries/Win32` and `FortniteGame/Binaries` EXE/DLL files; `.modules`/`.target` and relevant filenames across the main root excluding nested `.lysEB`; exact ASCII/UTF-16LE identifier search in the four PE files found under those binary roots. Engine ThirdParty binaries and the PAK were not included in the string pass.

**Report**
- [Fortnite-Server-Binary-Scan-FCB-011-20261228-142618.md](../reports/Fortnite-Server-Binary-Scan-FCB-011-20261228-142618.md); Git blob SHA `08a8540f185a362090ef50b7929cc9d4a1ea3f39`.
- Tool: [Scan-FortniteServerBinaries-FCB011.ps1](../tools/Scan-FortniteServerBinaries-FCB011.ps1); final source blob SHA `c033b2285fc251dbc59e68239e1894534102f968`.

**Observed results**
- Exactly four PE files were found in the selected main-root binary directories: `Engine/Binaries/Win32/CrashReportClient.exe`, `Engine/Binaries/Win32/UnrealCEFSubProcess.exe`, `FortniteGame/Binaries/Win32/FortniteClient-Win64-Shipping.exe`, and `FortniteGame/Binaries/Win32/FortniteLauncher.exe`. All four are x86.
- No `.modules` or `.target` manifests were found in the main root outside `.lysEB`.
- No main-root filenames matched `FortniteServer`, `FortGameMode`, or `DedicatedServer` outside `.lysEB`.
- Target identifier strings appeared only in `FortniteClient-Win64-Shipping.exe`.
- Positive identifiers: `FortGameModeEmptyDedicated` (3 UTF-16LE); `FortGameModeFrontEnd` (3 UTF-16LE); `OnlineSubsystemMcp` (1,760 ASCII and 75 UTF-16LE); `McpDedicatedServerCommandUrl` (1 UTF-16LE); `McpClientCommandUrl` (1 UTF-16LE); `FortMcpProfileAccount` (3 UTF-16LE); `FortMcpWorlds` (42 ASCII and 5 UTF-16LE); `FortGameInstance` (16 ASCII and 7 UTF-16LE).
- No identifier hits were reported for `FortniteServer`, `FortGameModeZone`, `FortGameModeKeep`, `FortGameModeManor`, `FortGameModeOutpost`, or `FortGamePvPBase` in the four PE files.

**Interpretation**
- The client shipping binary contains substantial MCP-related code identifiers and a dedicated-server profile command property name. This is a useful client-side lead, not proof that an MCP backend endpoint is available or that any API operates.
- The `FortGameModeEmptyDedicated` reference appears in the client binary, but no separate server host binary or FortniteServer module was located in the searched binary directories.
- The negative finding is bounded. The raw string scan did not include Engine ThirdParty or other PE files located outside `Engine/Binaries/Win32` and `FortniteGame/Binaries`; it therefore cannot establish that the module is absent from every file in the main root.

**Next step:** FCB-012 should inventory all `.exe` and `.dll` files under the main root excluding `.lysEB`, including Engine ThirdParty and nonstandard locations, and search those PE files for the same FortniteServer/game-mode/MCP identifiers. Keep the 4.12.0 main root separate from nested UE4.14. Do not treat string matches as class registration proof.

**Related files:** [FCB-011 dossier](FortniteServer-Binary-Investigation-FCB-011.md); [FCB-011 report](../reports/Fortnite-Server-Binary-Scan-FCB-011-20261228-142618.md); [FCB-010 complete report](../reports/Fortnite-Configuration-Inspection-FCB-010-20261228-043218.md).

### 2026-12-28 — FCB-012: Complete main-root PE inventory tool prepared

**Type:** Tool preparation / expanded binary inventory  
**Status:** Superseded by the completed FCB-012 execution recorded below.  
**Goal:** Close the FCB-011 scope gap by inventorying and searching every EXE/DLL anywhere in the main UE 4.12.0 / CL 2870186 root outside the nested `.lysEB` UE4.14 layer.  
**Scope:** All main-root files outside `.lysEB` for `.modules`/`.target` and server-name inventory; all main-root `.exe` and `.dll` files, including Engine ThirdParty and nonstandard locations, for PE metadata, hashes and embedded identifiers. The PAK is not opened.

**Procedure prepared**

The committed `tools/Scan-AllMainRootBinaries-FCB012.ps1` validates the main root's Build.version, enumerates all files outside `.lysEB`, inventories each EXE/DLL's size, PE architecture and SHA-256, searches every eligible PE for the FCB-011 FortniteServer/game-mode/MCP identifiers, and records `.modules`/`.target` manifests and Fortnite/server-named file candidates. The default embedded-string scan limit is 96 MiB per file; larger files still have PE architecture and SHA-256 inventoried but are explicitly skipped for string search. The tool reads eligible PE files into memory and decodes ASCII/UTF-16LE strings, so raise the cap only when a relevant PE was skipped and sufficient memory is available. The report is saved under Documents and the console receives only summary information.

**Safety/limits**
- No game executable is launched; no PE, PAK, or client configuration is modified.
- The nested `.lysEB` build is excluded.
- Exact ASCII/UTF-16LE string matches do not establish class registration or runtime behavior.
- Any PE above the size limit is not string-scanned; the report records the skip.

**Results**
- Tool: [Scan-AllMainRootBinaries-FCB012.ps1](../tools/Scan-AllMainRootBinaries-FCB012.ps1).
- Procedure: [FCB-012 dossier](Complete-MainRoot-Binary-Inventory-FCB-012.md).
- Final tool blob SHA after bounded-memory/large-file header correction: `09565adddbe7221d56a713adba164c49e4a7cf0f`.
- This preparation entry is superseded by the completed execution recorded below.
- Full-root findings are recorded only in the timestamped FCB-012 report.

**Next step (superseded):** The owner ran the documented scan and uploaded the report; see the completed FCB-012 entry below.

**Related files:** [FCB-012 dossier](Complete-MainRoot-Binary-Inventory-FCB-012.md); [FCB-012 tool](../tools/Scan-AllMainRootBinaries-FCB012.ps1); [FCB-011 report](../reports/Fortnite-Server-Binary-Scan-FCB-011-20261228-142618.md); [chronological scan/build log](Scan-and-Build-Log.md).


---

### 2026-12-28T16:54:46.4389463+02:00 — FCB-012: Complete main-root PE inventory and identifier scan completed

**Type:** PE inventory / embedded-string search / module and filename inventory  
**Status:** Successful complete scan within the defined main-root scope; no dedicated-server PE/module candidate identified  
**Client/build identity:** UE 4.12.0 / CL 2870186 / `++Fortnite+Release-Live`, verified by the scan from the main root's Build.version.  
**Environment:** Windows PowerShell 5.1.26100.10248.  
**Tool:** [Scan-AllMainRootBinaries-FCB012.ps1](../tools/Scan-AllMainRootBinaries-FCB012.ps1); Git blob SHA `09565adddbe7221d56a713adba164c49e4a7cf0f`.  
**Scope:** All files under the supplied root except the nested `.lysEB` UE4.14 installation. All main-root EXE/DLL files, including Engine ThirdParty and nonstandard locations, received PE metadata/hash inventory and the configured ASCII/UTF-16LE identifier scan. The PAK was not opened.

**Report**
- [Fortnite-All-MainRoot-Binaries-FCB-012-20261228-165446.md](../reports/Fortnite-All-MainRoot-Binaries-FCB-012-20261228-165446.md); Git blob SHA `723282ec2e948b5e6c66811da8731b3a7bad101a`.
- Report records the exact run timestamp, PowerShell version, build identity, relative file paths, PE machine architecture, file sizes, SHA-256 values, string offsets, and bounded interpretation notes.

**Observed results**
- 1,484 files were observed under the supplied root; 224 nested `.lysEB` files were excluded and 1,260 main-root files were considered.
- 64 main-root PE files were inventoried: 5 EXE and 59 DLL. 63 reported x86 architecture and one reported x64: `Engine/Binaries/ThirdParty/CEF3/Win32/wow_helper.exe`.
- All 64 PE files were string-scanned under the default 96 MiB per-file ceiling; zero were skipped.
- No `.modules` or `.target` manifests were found. No main-root filename matched `FortniteServer`, `FortGameMode`, or `DedicatedServer`.
- Only three PE images contained any searched term. The client shipping image contained:
  - `FortGameModeEmptyDedicated`: 3 UTF-16LE occurrences.
  - `FortGameModeFrontEnd`: 3 UTF-16LE occurrences.
  - `DedicatedServer`: 4 ASCII and 20 UTF-16LE occurrences.
  - `OnlineSubsystemMcp`: 1,760 ASCII and 75 UTF-16LE occurrences.
  - `McpDedicatedServerCommandUrl`: 1 UTF-16LE occurrence.
  - `McpClientCommandUrl`: 1 UTF-16LE occurrence.
  - `FortMcpProfileAccount`: 3 UTF-16LE occurrences.
  - `FortMcpWorlds`: 42 ASCII and 5 UTF-16LE occurrences.
  - `FortGameInstance`: 16 ASCII and 7 UTF-16LE occurrences.
- CrashReportClient.exe and UnrealCEFSubProcess.exe each contained one UTF-16LE `DedicatedServer` occurrence only. These generic support-binary string hits do not identify Fortnite server implementation code.
- No searched PE contained `FortniteServer`, `FortGameModeZone`, `FortGameModeKeep`, `FortGameModeManor`, `FortGameModeOutpost`, or `FortGamePvPBase`.

**Interpretation**
- FCB-012 closes FCB-011's explicit scope gap by scanning every main-root EXE/DLL outside `.lysEB`, including Engine ThirdParty. No identifiable dedicated-server PE or compiled FortniteServer module is present in those scanned formats/locations.
- The client shipping executable does contain MCP implementation identifiers and client-side dedicated-server command URL metadata, but neither proves that a server host or MCP service is present or operational.
- This remains a bounded negative finding. The script does not inspect the PAK/cooked content, disassemble code, resolve Unreal reflection/class registration, scan the nested UE4.14 build, or exclude a separate server distribution.
- FCB-010's project descriptor still declares a `FortniteServer` ServerOnly module, but FCB-012 did not locate corresponding module/target manifests or PE string identifiers in the main root.

**Next step:** Prepare FCB-013 as a read-only investigation of the client's MCP service contract: trace how relative API routes obtain their base URL, and identify the profile/account/session requests needed for ordinary client startup. Keep local API/profile emulation separate from any authoritative gameplay server implementation. Do not activate QA grant commands or assume runtime availability.

**Related files:** [FCB-012 dossier](Complete-MainRoot-Binary-Inventory-FCB-012.md); [FCB-012 report](../reports/Fortnite-All-MainRoot-Binaries-FCB-012-20261228-165446.md); [FCB-012 scan tool](../tools/Scan-AllMainRootBinaries-FCB012.ps1); [FCB-011 report](../reports/Fortnite-Server-Binary-Scan-FCB-011-20261228-142618.md); [chronological scan/build log](Scan-and-Build-Log.md).


---

### 2026-12-28 — FCB-013: MCP client service-contract inspection tool prepared

**Type:** Tool preparation / read-only static configuration and PE string inspection  
**Status:** Prepared; local execution pending  
**Goal:** Determine whether the main client executable/configuration exposes an MCP service base URL and identify client-side identity, profile, session, catalog, matchmaking, notification, and XMPP contract clues.  
**Client/build target:** Main root UE 4.12.0 / CL 2870186 only.  
**Evidence basis:** FCB-010 complete configuration review and FCB-012 full main-root PE inventory.  
**Scope:** One hash-pinned shipping client PE plus three hash-pinned FCB-009 INI inputs (BaseEngine.ini, DefaultEngine.ini, DefaultGame.ini). The nested .lysEB installation is excluded.

**Procedure prepared**

The committed tools/Inspect-MCPClientServiceContract-FCB013.ps1 validates the main root Build.version, exact shipping-client size/SHA-256, and the three FCB-009 input sizes/SHA-256 values. It extracts printable ASCII and UTF-16LE runs matching HTTP(S), /api/, MCP, domain names, service/base URL, authentication/identity, profile/account, session/matchmaking, catalog/store, XMPP, and notification patterns. It records counts, encodings, and bounded byte offsets. It also emits relevant INI settings with source line numbers, including analytics and purchase-flow URL settings so they are not automatically mistaken for MCP endpoints.

**Safety/limits**
- No executable is launched; no server is contacted; no PAK or cooked asset is opened.
- It does not read process command lines, registry, environment variables, launcher state, local saves, logs, credentials, or token files.
- The binary string scan does not disassemble code or resolve call sites. A URL string is only a candidate until associated with MCP through code-path evidence.
- The scan validates the exact main CL2870186 client PE and FCB-009 config hashes; it fails closed on identity mismatch.
- Query strings in binary URL literals and common bearer/JWT-like values are redacted; manually review the generated report before upload.

**Results**
- Tool: [Inspect-MCPClientServiceContract-FCB013.ps1](../tools/Inspect-MCPClientServiceContract-FCB013.ps1); final source blob SHA: fa86864f405e809a13b939510191aeb1c3c09873.
- Procedure: [FCB-013 dossier](MCP-Client-Service-Contract-FCB-013.md).
- No local FCB-013 scan has been run yet; no new hostname, login sequence, or required startup endpoint is claimed.

**Next step:** Run the documented command against the main CL2870186 root and the original FCB-009 workbench. Review the generated Markdown locally and upload only that sanitized report under reports/. Keep API/profile work separate from mission/gameplay server implementation.

**Related files:** [FCB-013 dossier](MCP-Client-Service-Contract-FCB-013.md); [FCB-013 scan tool](../tools/Inspect-MCPClientServiceContract-FCB013.ps1); [FCB-010 complete report](../reports/Fortnite-Configuration-Inspection-FCB-010-20261228-043218.md); [FCB-012 full-main-root report](../reports/Fortnite-All-MainRoot-Binaries-FCB-012-20261228-165446.md).


### 2026-12-28 — FCB-013 tool correction: optional FCB-009 workbench

**Type:** Tool correction / execution-path resilience  
**Status:** Completed and committed; no local scan result claimed  
**Trigger:** First owner execution stopped before scanning because the default FCB-009 workbench folder did not exist at the expected Documents path.  
**Correction:** FCB-013 now treats the FCB-009 workbench as optional. When the default folder is present, all three INIs still undergo exact size/SHA-256 checks before reading. An explicitly supplied alternate path must exist and pass the same checks. When no default folder exists and no alternate path is supplied, the tool records the INI inspection as skipped and proceeds with the hash-pinned main client PE string scan. FCB-010 remains the source for previously verified INI findings.  
**Safety:** The tool does not silently substitute loose INIs or read unverified configuration. No PAK re-extraction is required for the client executable scan.  
**Tool update:** [Inspect-MCPClientServiceContract-FCB013.ps1](../tools/Inspect-MCPClientServiceContract-FCB013.ps1); blob SHA `d79c0a8259a8733421135cdd201a6217cfa5755b`.  
**Dossier update:** [FCB-013 dossier](MCP-Client-Service-Contract-FCB-013.md).  
**Next step:** Download the updated tool and rerun the documented command. Only upload the generated Markdown report after checking it for private content.


---

### 2026-12-28T19:50:43.2318503+02:00 — FCB-013: First MCP client service-contract scan completed

**Type:** Read-only PE string inventory / client service-contract reconnaissance  
**Status:** Successful bounded client scan; optional configuration re-read skipped; output listing capped at 300 of 346 matches  
**Client/build identity:** UE 4.12.0 / CL 2870186 / `++Fortnite+Release-Live`; shipping client size 50,140,608 bytes; SHA-256 `FF41A6CFEB4FD6E72959D9FDF3BA9E031259832432713E12B21CF3F2E4C528A6`.  
**Environment:** Windows PowerShell 5.1.26100.10248.  
**Tool:** [Inspect-MCPClientServiceContract-FCB013.ps1](../tools/Inspect-MCPClientServiceContract-FCB013.ps1); archived updated source includes absolute build-path redaction.  
**Report:** [Fortnite-MCP-Service-Contract-FCB-013-20261228-195043.md](../reports/Fortnite-MCP-Service-Contract-FCB-013-20261228-195043.md); sanitized Git blob SHA `3cc88cb407a00ee837be6b0ed538fd50c434c28b`.

**Scope and procedure**
- The scanner verified the main client build descriptor and exact shipping PE size/hash before reading printable ASCII and UTF-16LE string runs.
- The original FCB-009 workbench was not present at the expected location. Per the corrected tool design, it skipped the optional INI re-read and continued with the pinned executable. No configuration inputs were read or substituted; FCB-010 remains the source for those findings.
- No executable was launched, no network request was made, no PAK/cooked asset was opened, and no client file was modified.

**Observed results**
- 346 unique strings matched; the report emitted the first 300 and recorded that 46 additional matches were omitted.
- The emitted URL-like strings were references associated with certificates/OCSP/CRL, cURL documentation, W3C and Jabber/XMPP namespaces, and Google Talk/Jingle protocol integration. No evident Fortnite MCP absolute URL appeared in the emitted URL records.
- Relevant markers identify client code areas named `OnlineIdentityMcp`, `OnlineSessionAsyncMcp`, `OnlineSessionInterfaceMcp`, `OnlineAccountMappingMcp`, `OnlineCatalogServiceMcp`, `OnlineGameAccessMcp`, `McpProfile`, `McpProfileGroup`, `FortMcpWorlds`, and `FortMcpContext`. Other visible service strings include identity/login/authentication operations, catalog queries, and backend-version queries.
- These remain string/source-path observations; they do not prove call-site relationships, request ordering, required startup services, a working backend, or a live hostname.

**Interpretation and limitations**
- The output is not sufficient to rule out an MCP hostname. The scanner sorts standalone domain-like matches below explicit URLs and endpoint/auth property strings; the 46 omitted records may contain a relevant hostname.
- No MCP base URL, required startup sequence, or service implementation is claimed.
- The GitHub archival report was sanitized to replace embedded absolute Windows source/build paths with `[REDACTED_PATH]\\<filename>`. The original local generated report remains unchanged. The scanner was updated to apply this redaction to future outputs.
- The scanner's maximum supported output is 600, sufficient to emit the current 346 matches.

**Next step:** Rerun the same pinned client scan with `-MaxBinaryStrings 600`, upload the full report, and inspect all matches before a targeted static code-reference investigation. Do not start an API backend or contact a production service based on these string names alone.

**Related files:** [FCB-013 dossier](MCP-Client-Service-Contract-FCB-013.md); [FCB-013 tool](../tools/Inspect-MCPClientServiceContract-FCB013.ps1); [FCB-013 report](../reports/Fortnite-MCP-Service-Contract-FCB-013-20261228-195043.md); [FCB-010 complete config report](../reports/Fortnite-Configuration-Inspection-FCB-010-20261228-043218.md).


---

### 2026-12-28T20:00:13.1560284+02:00 — FCB-013: Complete MCP client string listing and hostname-candidate review

**Type:** Read-only PE string inventory / hostname-candidate triage  
**Status:** Successful complete listing; 346 of 346 matching strings emitted; no output cap  
**Client/build identity:** UE 4.12.0 / CL 2870186 / `++Fortnite+Release-Live`; shipping client size 50,140,608 bytes; SHA-256 `FF41A6CFEB4FD6E72959D9FDF3BA9E031259832432713E12B21CF3F2E4C528A6`.  
**Environment:** Windows PowerShell 5.1.26100.10248.  
**Tool:** [Inspect-MCPClientServiceContract-FCB013.ps1](../tools/Inspect-MCPClientServiceContract-FCB013.ps1); the current committed tool includes absolute-path redaction.  
**Report:** [Fortnite-MCP-Service-Contract-FCB-013-20261228-200013.md](../reports/Fortnite-MCP-Service-Contract-FCB-013-20261228-200013.md); sanitized Git blob SHA `22afdbb695680e00ce702fdaebab94ec16df83e0`.

**Observed results**
- The report emitted all 346 unique matching strings with `MaxBinaryStrings=600`; no additional records were omitted.
- Absolute URL candidates are certificate/OCSP/CRL and certificate-policy references, cURL documentation, W3C/Jabber/XMPP namespaces, and Google Talk/Jingle protocol references.
- Standalone host strings `talk.google.com`, `talkx.l.google.com`, `xmpp.google.com`, and `xmppx.l.google.com` correspond to the Google Talk/Jingle/XMPP integration clues. They are not identified as Fortnite MCP API hosts.
- Other certificate-related host strings include Valicert, UserTrust, VeriSign, StartSSL, Thawte, Symantec, Entrust and related OCSP/CRL resources.
- `errors.com.epicgames.modules.matchmaking.too_few_players` is a dotted game error/resource identifier, not a hostname.
- `OnlineIdentity.QuerySSODomains` appears as a method-name string. Its name alone does not reveal its endpoint or returned domains.
- No literal or standalone domain in the complete set identifies an MCP REST API base URL. FCB-010's route templates remain relative paths.

**Configuration and safety**
- The original FCB-009 workbench remained unavailable; its optional INI re-read was skipped. No unverified or loose configuration was substituted; FCB-010 remains authoritative for the previously verified settings.
- No executable was launched, no network request was made, no PAK/cooked asset was opened, and no client file was modified.
- The uploaded raw report contained 71 embedded absolute Windows source/build path occurrences. The GitHub archival copy now replaces these with `[REDACTED_PATH]\\<filename>`; the original local report is unchanged. The user ran an older local copy of the scanner, while the repository's current scanner already contains the path-redaction rule.

**Interpretation and next step**
- The prior caveat about 46 omitted strings is closed: all 346 candidates were reviewed. The MCP hostname remains unresolved, but it is no longer possible to attribute this uncertainty to the output cap.
- This static scan cannot exclude a host supplied dynamically, fetched through runtime configuration, or composed by code. It does not resolve the values read by `McpClientCommandUrl`/`McpDedicatedServerCommandUrl` or the SSO-domain query result.
- FCB-014 should perform offline static analysis on the hash-pinned x86 client, resolving references to `McpClientCommandUrl`, `McpDedicatedServerCommandUrl`, `FortMcpConfig.cpp`, and `OnlineIdentity.QuerySSODomains`. First verify whether Ghidra or another suitable PE disassembler is installed. Keep MCP REST, SSO/auth, and XMPP hosts distinct. Do not contact a production service.

**Related files:** [FCB-013 dossier](MCP-Client-Service-Contract-FCB-013.md); [first FCB-013 report](../reports/Fortnite-MCP-Service-Contract-FCB-013-20261228-195043.md); [complete FCB-013 report](../reports/Fortnite-MCP-Service-Contract-FCB-013-20261228-200013.md); [FCB-013 scan tool](../tools/Inspect-MCPClientServiceContract-FCB013.ps1).


---

### 2026-12-28 — FCB-014: Static-analysis tool inventory prepared

**Type:** Tool preparation / read-only environment discovery  
**Status:** Prepared; local execution pending  
**Goal:** Identify an existing disassembler or PE inspection tool capable of opening the verified 32-bit x86 Fortnite OT6.5 shipping client before beginning targeted static analysis.  
**Evidence basis:** FCB-013 complete string scan, including MCP URL property names, MCP configuration source-path marker, and SSO-domain query symbol.  
**Target:** Main root UE 4.12.0 / CL 2870186 only; no game binary is read during this inventory.

**Tool and scope**
- Tool: [Test-StaticAnalysisTools-FCB014.ps1](../tools/Test-StaticAnalysisTools-FCB014.ps1).
- Dossier: [FCB-014 static-analysis tool inventory](Static-Analysis-Tool-Inventory-FCB-014.md).
- Checks PATH for Ghidra, Rizin/radare2, IDA, Binary Ninja, RetDec, LLVM, GNU binutils, Microsoft PE tools, and Java runtime command names.
- Checks immediate child directory names only under Program Files, Program Files (x86), LocalAppData Programs, User Tools, C:\Tools, C:\Ghidra, and explicitly supplied additional roots. It then checks a fixed list of likely executable filenames.
- Reads executable version metadata only; it does not launch tools to request versions. It does not recurse through drives/folders.

**Safety boundaries**
- Does not inspect, hash, open, or launch any Fortnite executable or game data.
- Does not query registry/package managers, install software, modify PATH, access process command lines, or contact a network.
- Writes only a timestamped tool-inventory report. User-profile path prefixes are replaced with %USERPROFILE%.

**Next step:** Run the documented script in Windows PowerShell 5.1. If a disassembler is in a custom extracted folder under Downloads, pass Downloads as AdditionalSearchRoot; the script only inspects that folder's immediate subdirectories. Upload the reviewed report under reports/. Do not begin PE disassembly until the selected tool is identified and its ability to import the 32-bit target is confirmed.

**Related files:** [FCB-014 dossier](Static-Analysis-Tool-Inventory-FCB-014.md); [FCB-014 tool](../tools/Test-StaticAnalysisTools-FCB014.ps1); [FCB-013 complete report](../reports/Fortnite-MCP-Service-Contract-FCB-013-20261228-200013.md).


---

### 2026-12-28T20:46:09.5535660+02:00 — FCB-014: Static-analysis tool inventory completed

**Type:** Read-only environment discovery  
**Status:** Successful bounded inventory; no matching disassembler or Java command found in checked locations  
**Environment:** Windows PowerShell 5.1.26100.10248.  
**Tool:** [Test-StaticAnalysisTools-FCB014.ps1](../tools/Test-StaticAnalysisTools-FCB014.ps1); source blob SHA `fc88d631b7020fa993bcb3032dfc845611cfce88`.  
**Report:** [Fortnite-Static-Analysis-Tool-Inventory-FCB-014-20261228-204609.md](../reports/Fortnite-Static-Analysis-Tool-Inventory-FCB-014-20261228-204609.md); Git blob SHA `d6a26ee154ee38d8e4daf1e3df3977db55d1b055`.

**Observed results**
- PATH checks included Ghidra, Rizin/radare2, IDA, Binary Ninja, RetDec, LLVM, GNU binutils, Microsoft PE tools, and Java.
- Bounded folder checks included Program Files, Program Files (x86), User Tools, and Downloads (explicit additional root).
- No matching command or candidate executable was found. Java was not found as an application command on PATH.
- This is not a full-drive audit and does not prove the absence of tools in unsearched custom locations.

**Safety**
- No discovered executable was launched.
- No Fortnite executable, DLL, PAK, cooked asset, configuration, save, or log was opened.
- No registry, package manager, network, or environment-value collection was performed.

**Selected static-analysis environment**
- Official Ghidra release page lists Ghidra 12.2 as latest. Windows ZIP: `ghidra_12.2_PUBLIC_20261016.zip`, size 569,712,708 bytes, SHA-256 `2c2cd776db3c1f6a097ba418922378ac3649cadd5e844a6f5f088ae628a7be67`. Release: https://github.com/NationalSecurityAgency/ghidra/releases/tag/Ghidra_12.2_build.
- Ghidra 12.2 requires JDK 25 64-bit. Selected Windows x64 JDK: Amazon Corretto 25.0.5.1.2 MSI; SHA-256 `ded32dedfc8a2e3d15017700e29ecb08edb29b3a852c82ee3d6443dc9c354b61`. Official install guide: https://docs.aws.amazon.com/corretto/latest/corretto-25-ug/windows-install.html.
- Neither package has been installed on the user's PC. These are pinned recommendations; verify the downloaded hashes before installing/extracting.

**Next step:** Install the verified JDK 25 x64 MSI, extract the official Ghidra 12.2 ZIP to a new folder, confirm Java and Ghidra launch, and then prepare the separate offline static pass against the pinned x86 shipping client. Target MCP URL-property and SSO-query references only; no production endpoint requests.

**Related files:** [FCB-014 dossier](Static-Analysis-Tool-Inventory-FCB-014.md); [FCB-014 inventory report](../reports/Fortnite-Static-Analysis-Tool-Inventory-FCB-014-20261228-204609.md); [FCB-014 inventory tool](../tools/Test-StaticAnalysisTools-FCB014.ps1).


---

### 2026-12-29 — FCB-015: Targeted Ghidra MCP call-path analysis

**Type:** Owner-operated offline static analysis / reverse-engineering observation  
**Status:** Partial; MCP-specific operation paths and generic WinINet transport identified; MCP hostname and exact call-chain bridge remain unresolved  
**Time:** Exact session time was not captured; no time-of-day is asserted  
**Client/build identity:** Main-root UE 4.12.0 / CL 2870186 / `++Fortnite+Release-Live`; x86 PE; 50,140,608 bytes; SHA-256 `FF41A6CFEB4FD6E72959D9FDF3BA9E031259832432713E12B21CF3F2E4C528A6`  
**Tools:** Ghidra 12.2; Amazon Corretto OpenJDK 25.0.5.1.2 x64; Ghidra GUI heap launched at 15 GB after an initial Java heap exhaustion  
**Evidence source:** Ghidra import metadata, imports, references, Listing excerpts, and selected decompiler output supplied by the owner in the analysis session. The Ghidra project database is local and is not committed.

**Scope and safety**
- Selected references to `McpClientCommandUrl` and `McpDedicatedServerCommandUrl), associated Fortnite reflected operations, selected callbacks, WinINet imports, and the engine HTTP transport were inspected.
- No game executable was launched, no client file was modified, no network request was made, and no production service was contacted.
- No proprietary executable, DLL, PAK, cooked asset, save, credential, or Ghidra database was uploaded.

**Observed results**
- Ghidra imported the pinned executable as 32-bit x86 PE; its reported SHA-256 matched FCB-013.
- The owner supplied approximately 60 references to `McpClientCommandUrl` (string address `0x027204e0)). One inspected path in `FUN_00864400` associates it with reflected operation `AssignWorkerToBuilding`.
- The owner supplied 15 references to `McpDedicatedServerCommandUrl` (string address `0x02668be0`). `FUN_00924710` is associated with reflected operation `ConsumeItems`; callers include the explicitly labelled `Cheat Consume Items` path and `FUN_0056aed0`, whose decompiler output includes `FortAbilityTask_CommitAccountCosts.cpp` and a `Commit Ability ` operation label.
- Ability-cost callback `FUN_005830b0` logs an MCP out-of-sync diagnostic on failure. Its success path conditionally dispatches reflected `ClientForceProfileQuery`; completion handling logs when items were consumed but the ability has disappeared.
- WinINet imports include `InternetConnectW`, `InternetCrackUrlW`, `HttpOpenRequestW`, and `HttpSendRequestW`. The call at `0x0120df64` is inside `FUN_0120dc60`, whose decompiler output identifies Unreal's `HttpWinInet.cpp`. The function extracts a host string, calls `InternetConnectW`, opens an HTTP request, and sends it.
- `FUN_01203480` calls `InternetCrackUrlW` and parses query information. `FUN_01206ef0` copies a wide string from a URL-related structure; in the inspected transport caller this is passed as the hostname argument to `InternetConnectW`.
- The `FHttpRequestWinInet` virtual table was identified at `0x02b02228`; entry `0x02b02260` points to the request-processing implementation at `LAB_0120a5a0`. Its diagnostics and call into `FUN_0120dc60` are consistent with `ProcessRequest`.

**Interpretation and limitations**
- The evidence establishes Fortnite-specific MCP-labelled reflected operations and a generic Unreal WinINet HTTP implementation. It does **not** yet establish that the inspected MCP operations reach the specific `InternetConnectW` call shown, nor does it reveal the runtime MCP base hostname.
- No URL is to be inferred from unrelated XMPP, SSO, analytics, certificate, or purchase-flow strings.
- Earlier helper-function interpretations were narrowed; FCB-015 records which methods remain semantically unverified to avoid treating guesses as facts.
- The first Ghidra Auto Analysis attempt exhausted heap. A later launch with a 15 GB heap proceeded to a summary showing a missing-PDB warning. Final analysis statistics were not captured.

**Next step:** The continued Ghidra session confirmed the raw URL fields: `FUN_025b06c0` reads the UTF-16 URL pointer at `this+0x0C` and length at `this+0x10`; `FUN_012033b0` uses this getter in its cancellation log. The writer/setter for those fields is still unknown. Inspect remaining request-interface methods for stores to both offsets, then trace the HTTP request factory/caller and the MCP URL source. Do not claim a host until the MCP-specific producer is connected to the transport request.

**Related files:** [FCB-015 dossier](Ghidra-MCP-Call-Path-Analysis-FCB-015.md); [FCB-015 report](../reports/Fortnite-Ghidra-MCP-Call-Path-Analysis-FCB-015-20261229.md); [FCB-013 dossier](MCP-Client-Service-Contract-FCB-013.md); [FCB-014 tool inventory](Static-Analysis-Tool-Inventory-FCB-014.md).


**FCB-015 continuation (2026-12-29):** `FUN_0120cc90` was identified as the HTTP verb setter. It copies the supplied UTF-16 string to `this+0x94`, updates length `this+0x98` and capacity `this+0x9C`. This agrees with `FUN_01207760` reading the same field and the WinINet transport using it as the `HttpOpenRequestW` method. It does not write URL fields `+0x0C`/`+0x10`. Next inspect `LAB_0120cb20` (vtable offset `+0x28`) as the next candidate URL setter; this is not yet confirmed. MCP host and direct MCP-to-request linkage remain unresolved.


**FCB-015 continuation (2026-12-29):** Inspected vtable entry `LAB_0120cb20` (+0x28). It calls `FUN_012028e0(param_1)`, passes the result to `FUN_01203140`, then performs cleanup. No direct writes to request URL offsets `+0x0C` / `+0x10` are visible. Function role is unresolved; next inspect `FUN_012028e0` because it receives the request object. URL setter and MCP host remain unknown.


**FCB-015 continuation (2026-12-29):** `FUN_012028e0` was inspected. It copies a UTF-16 string from a source string structure into a separate destination structure, stores pointer/length/capacity in destination members 0–2, clears member 3, zeroes a 0x3c-byte following region, and initializes additional state fields. This is consistent with a temporary string-backed parser/state object; it does not establish a write to the HTTP request URL fields at `+0x0C` / `+0x10`. Next inspect `FUN_01203140`, its immediate consumer in `LAB_0120cb20`. The URL setter and MCP host remain unknown.


**FCB-015 continuation (2026-12-29):** Inspected `FUN_01203140`, called in the `LAB_0120cb20` branch. It copies a UTF-16 string-backed structure, updates length/capacity, clears a member and zeroes a following 0x3c-byte region. Along with `FUN_012028e0`, this is temporary structure copy/initialization, not evidence of writes to HTTP request URL fields `+0x0C` / `+0x10`. Stop pursuing this branch absent new cross-references; inspect `FUN_0120c730` (vtable +0x2C) next. MCP host and direct dispatch-to-transport linkage remain unresolved.


**FCB-015 continuation (2026-12-29):** `FUN_0120c730` writes the request object's variable-length buffer tuple at `+0xDC` (pointer), `+0xE0` (size), and `+0xE4` (capacity); its exact content semantics are inferred, not fully proven. `LAB_0120c8a0` converts a UTF-16 string through `FUN_00ca16a0` and copies it into the same buffer, consistent with `SetContentAsString`. `FUN_0120ca70` delegates to `FUN_006d6320`, which appears to add/replace a string-to-string hash-map entry. In the HTTP request context this is a strong candidate for `SetHeader`, given the separate header collection observed at `+0xA0`; exact caller/member linkage remains to be confirmed. Neither is the URL setter. The raw URL getter reads `+0x0C` / `+0x10`; the writer and MCP base hostname remain unresolved. Next use cross-references to find writes to that exact URL field pair instead of enumerating unrelated methods.


### 2026-12-29 — FCB-016: external OT6.5 reference research

**Type:** External source research / cross-validation  
**Status:** Completed; target-build validation pending  
**Goal:** Find publicly documented evidence that can resolve the HTTP request interface and local MCP service routing without more blind Ghidra enumeration.  
**Client/build identity:** Project target remains main-root UE 4.12.0 / CL2870186 / x86. Public comparison project describes a related OT6.5 but different build; see limitations below.  
**Scope:** Public SDK declaration for FHttpRequestWinInet; public Limbo OT6.5 restoration DEVLOG and patch-Pak generator; public Fortify-Alpha backend routes.  
**Tools:** Web source review and connected read-only GitHub repository inspection. Exact browsing session time was not recorded.

**Procedure**
- Reviewed the public Ark Server API UE.h declaration of FHttpRequestWinInet, lines 1711–1777.
- Compared its method sequence at lines 1751–1759 with the target's Ghidra vtable entries from offsets +0x24 through +0x38.
- Reviewed Limbo's DEVLOG configuration notes and tools/build-patch-pak.js to identify its MCP base-service override and patch-Pak naming.
- Reviewed Fortify-Alpha's README and route source files for profile, account, world, and matchmaking endpoint examples.
- Compared public project build descriptions against this repository's verified main-root and nested build descriptors.

**Results**
- The public FHttpRequestWinInet SDK lists SetVerb, SetURL, SetContent, SetContentAsString, SetHeader, and ProcessRequest consecutively. In the target, functions FUN_0120cc90, LAB_0120cb20, FUN_0120c730, LAB_0120c8a0, FUN_0120ca70, and LAB_0120a5a0 occupy the corresponding consecutive vtable slots. Since neighboring method bodies match the named operations, LAB_0120cb20 is a high-confidence SetURL candidate. Direct field-store proof remains outstanding.
- Limbo documents [OnlineSubsystemMcp.BaseServiceMcp] with Protocol="http" and Domain="<host:port>" as a redirect for all MCP service URLs. Its patch-Pak generator builds FortniteGame-WindowsClient_p.pak; its DEVLOG says startup requests reached the local backend directly without Fiddler or -httpproxy.
- Limbo's public tool documents 127.0.0.1:3551 as its default local backend address. This is a useful candidate test address, not a hardcoded requirement for this project.
- The target FCB-010 filtered DefaultEngine.ini report does not show an existing BaseServiceMcp section. The test must therefore verify that adding the section works on CL2870186.
- Fortify-Alpha provides public OT6.5 profile, account, world, and session route examples, but its own README lists incomplete operations, missing world/outpost behavior, and a MongoDB dependency. It is not a drop-in backend.
- Build caution: Limbo documents a different OT6.5 package/build (labelled 2252016-3240987, 32-bit UE4.12 in its DEVLOG). This project's active target is CL2870186, while its nested .lysEB/Install is UE4.14.0 / CL3240987 / x64. Do not transfer binary offsets, hooks, or artifacts between them.

**Interpretation**
- The retired production MCP hostname is no longer a necessary prerequisite if the BaseServiceMcp override is supported by CL2870186.
- Phase 1 has enough evidence to begin Phase 2 (Local Backend), while the exact SetURL method-body confirmation and config-redirect smoke test remain narrow parallel tasks.
- A local backend should be built from this project's own route templates and validated request traffic. Fortify-Alpha is only a reference.
- MCP/profile services and mission/gameplay hosting remain separate implementation workstreams.

**Not performed**
- No local PAK patch was generated.
- No target client was launched.
- No local request logger/backend was started.
- No retired production service was contacted.
- No proprietary client asset, executable, PAK, DLL, save, credential, token, or personal absolute path was uploaded.

**References**
- https://arkserverapi.wiki/ase/_u_e_8h_source.html (FHttpRequestWinInet declaration, lines 1711–1777).
- https://github.com/ArielS-gif/Limbo/blob/main/docs/DEVLOG.md (MCP BaseServiceMcp redirect and patch-Pak notes).
- https://github.com/ArielS-gif/Limbo/blob/main/tools/build-patch-pak.js (public patch-Pak generator).
- https://github.com/ArielS-gif/Limbo (project README and build caveats).
- https://github.com/vopswtf/Fortify-Alpha (public OT6.5 backend reference).

**Related records:** [FCB-015 dossier](Ghidra-MCP-Call-Path-Analysis-FCB-015.md), [FCB-016 dossier](External-OT65-Research-FCB-016.md), [FCB-016 report](../reports/Fortnite-External-OT65-Research-FCB-016-20261229.md).


**FCB-015 continuation (2026-12-29):** Confirmed LAB_0120cb20 as the WinINet request's SetURL method from Listing dataflow: it preserves this in ESI, copies the incoming string argument with FUN_012028e0, then calls FUN_01203140 with destination this+0x0C. The destination string tuple is pointer +0x0C, length +0x10, capacity +0x14. Also inspected FUN_0120e600, the HTTP subsystem initializer: it selects/constructs a request factory and reads HTTP config defaults (HttpTimeout=300, connection/receive/send timeouts -1, max connections per server 16, bEnableHttp=true, bUseNullHttp=false, delay 0). The factory's virtual method FUN_01203830 selects among Null, WinINet, and an unidentified alternate request implementation using bUseNullHttp and unresolved DAT_03166d7c. The actual runtime branch, MCP base host, and MCP-to-factory call edge remain unresolved. Next: inspect references to FUN_0120e600 and trace the HTTP subsystem owner; then return to the MCP/BaseServiceMcp caller path. No local client/PAK/config/network test was performed.


**FCB-015 continuation (2026-12-29):** FUN_01205580 returns the global HTTP subsystem pointer DAT_03238e14. If null, it invokes FUN_00d0ab40(&DAT_02af81a8,1,1), then FUN_01482670, before returning the global. The control flow is consistent with lazy subsystem registration/initialization, but the helper semantics and DAT_02af81a8 identity are unresolved. Next inspect FUN_01482670; this is still generic HTTP module access, not yet a Fortnite MCP request edge.


**FCB-015 continuation (2026-12-29):** FUN_01482670, called by the HTTP subsystem accessor when DAT_03238e14 is null, follows a keyed lookup pattern: it checks for an entry with FUN_00d03e30, conditionally obtains a managed/reference-counted object via FUN_00d040a0, obtains the returned pointer via FUN_00d03110, then releases the temporary reference. This is consistent with synchronized registry/module-interface lookup, but helper semantics are not verified. Next inspect FUN_00d03110. DAT_02af81a8 and the actual registry key remain unresolved.


**FCB-015 continuation (2026-12-29):** FUN_00d03110 performs a synchronized keyed-registry lookup: it calls FUN_00ca2ec0, resolves a slot/index with FUN_0137a4e0, reads an entry from a table at object offset +0x0C with 0x18-byte stride, calls FUN_00cac450, then returns either a null output pair or two fields from the stored object while incrementing the second field's reference count. Exact key type and object semantics remain unresolved; the prototype/call argument rendering should be checked. Next inspect FUN_0137a4e0. This is still generic HTTP subsystem access, not an MCP request call edge.


**FCB-015 continuation (2026-12-29):** FUN_0137a4e0 performs a hash-table lookup using two 32-bit key components. It hashes their sum, masks by bucket-count-minus-one, follows 0x18-byte entries linked by the index at +0x10, compares both key fields, and returns the entry index or -1. Bucket storage is inline at param_1+0x0C or external via param_1[0x0D]. This is structurally compatible with an FName-like pair but the actual key type is unconfirmed; the guard param_1[1] != param_1[0x0B] is unresolved. Next inspect DAT_02af81a8 and its references, passed by FUN_01205580 to FUN_00d0ab40 immediately before FUN_01482670; inspect FUN_00d0ab40 if the data is not self-describing.


**FCB-015 continuation (2026-12-29):** DAT_02af81a8 has 21 references, concentrated in the HTTP implementation, including FUN_01205580, nearby HTTP subsystem methods, request factory and WinINet transport routines. Ghidra currently shows only the first byte, 0x48 ('H'), as undefined data. This could begin a shared HTTP-related name/descriptor (possibly "HTTP"), but is not identified from one byte. Next inspect 16–32 consecutive bytes and their encoding/type; do not assume the string or module identity.


**FCB-015 continuation (2026-12-29):** Bytes at DAT_02af81a8 begin 48 54 54 50 00, confirming the ASCII literal "HTTP". Following bytes resemble a separate UTF-16 text sequence (spaces, "%s") and then an ASCII path-like sequence ("D:\\Bui..."); boundaries are unverified. FUN_01205580 passes the HTTP literal to FUN_00d0ab40 with arguments 1,1 before invoking FUN_01482670. This strongly supports "HTTP" as the subsystem/module identifier in the accessor path, but the helper semantics and exact registry key type remain unknown. Next inspect FUN_00d0ab40.

**FCB-015 continuation (2026-12-29):** The owner supplied the caller Listing at FUN_01205580. It reserves an 8-byte local (SUB ESP,8), sets ECX=ESP, pushes two 1 values and the address of the string "HTTP", then calls FUN_00d0ab40. That helper writes a two-dword output pair after resolving the text through the name table. This strongly supports an FName-like key object constructed from "HTTP". FUN_01482670 is called immediately afterwards with the local still allocated and no additional explicit pushes. Its decompiler consumes two registry-key values, so the exact register/stack ABI mapping must be verified at the callee entry. Next inspect the first 20–30 Listing instructions of FUN_01482670 and preserve the post-call context; do not change prototypes yet.


**FCB-015 continuation (2026-12-29):** FUN_01482670's Listing proves it reads two incoming stack arguments and forwards them to FUN_00d03e30 with the registry object in ECX. Its Ghidra decompiler prototype displayed no parameters and is therefore incomplete. At caller FUN_01205580, an 8-byte local is filled by FUN_00d0ab40 from the literal "HTTP", then passed immediately to FUN_01482670; ADD ESP,8 after return cleans the local. This confirms the two-word HTTP name key is the argument pair used for the registry lookup. Strongly consistent with an Unreal FName-style pair; exact symbols remain unknown. Next inspect FUN_00d03e30 and reconcile the constructor helper's remaining stack argument.


**FCB-015 continuation (2026-12-29):** FUN_00d03e30 searches the registry for the two-word HTTP name key under a lock, obtains the entry's stored wrapper/object pointer, and tests the object's +0x1C field. Its return low byte is normalized to false when the entry is absent or the field is zero, and true when the entry exists and the field is nonzero; FUN_01482670 consumes it as a char. This is a registry presence/readiness predicate, but the +0x1C field's semantic name remains unknown. If false, FUN_01482670 calls FUN_00d040a0, then later obtains the managed interface through FUN_00d03110. Next inspect FUN_00d040a0 to establish its role in the conditional resolution path.


**FCB-015 continuation (2026-12-29):** FUN_00d040a0 is a wrapper: it calls FUN_00ca23e0, forwards its first three parameters plus the address and value of its fourth local argument to FUN_00d040d0, and returns param_1. The argument roles and FUN_00ca23e0 semantics remain unresolved. Next inspect FUN_00d040d0 and compare its entry Listing with the call site before assigning behavior.


**FCB-015 continuation (2026-12-29):** FUN_00d040d0 is identified as Unreal Core ModuleManager static module-loading logic from its embedded ModuleManager.cpp path and diagnostics about StaticallyLinkedModuleInitializers and InitializeModule. It searches for an existing module, otherwise invokes a statically linked initializer, wraps the returned interface, calls its startup virtual method, notifies the module-loaded path, and returns a reference-counted interface. This strongly matches FModuleManager's load-module-with-failure-reason path; exact symbol name remains unrecovered. The "HTTP" key constructed in FUN_01205580 is therefore used to retrieve/load the statically linked HTTP module. Stop expanding generic ModuleManager internals. Next inspect FUN_01480040, a direct caller of FUN_01205580 at 0x01480622 and 0x01480C3C, and determine whether it bridges Fortnite service/MCP logic to HTTP request creation.


**FCB-015 continuation (2026-12-29):** FUN_01480040 is identified from its embedded source path and diagnostics as Unreal AnalyticsET, not Fortnite MCP. It builds CollectData.1 and SendEvent.1 analytics URLs with SessionID/AppID/AppVersion/UserID and event attributes, sets Content-Type to application/json; charset=utf-8 or text/plain, and uses POST after retrieving the HTTP module with FUN_01205580. This proves another higher-level consumer of the generic HTTP module, but does not establish the MCP request path. Next classify FUN_0070dbd0, another direct caller of FUN_01205580 at 0x0070dc6b, by its strings and dataflow.


**FCB-015 continuation (2026-12-29):** FUN_0070dbd0 is identified from its embedded source path and log diagnostic as FortniteGame/Private/FortGlobals.cpp health-ping HTTP code ("Starting health ping for %s. URL: %s"). It obtains the HTTP module with FUN_01205580, creates an HTTP request through the module vtable at +0x20, prepares callback/helper state with FUN_006fb8a0 and FUN_006d4be0, copies the caller-supplied URL and invokes request virtual slots +0x3C, +0x28, +0x24 and +0x38. +0x24 receives a four-character UTF-16 buffer from DAT_026efbfc (verb setter candidate); +0x38 aligns with ProcessRequest. The decompiler does not resolve the +0x3C signature and renders +0x28 with no args, so direct URL-to-SetURL flow is not yet proven. This is Fortnite-specific HTTP health ping, not yet identified as MCP. Next inspect Listing around these four indirect calls and decode DAT_026efbfc.


**FCB-015 continuation (2026-12-29):** Listing at 0x0070dd13–0x0070dd1B confirms the health-ping request calls vtable slot +0x28 with one explicit stack argument: MOV EAX,[EBX], MOV ECX,EBX, PUSH [ESP+0x2C], CALL [EAX+0x28]. EBX is the request pointer corresponding to decompiler variable piVar2, and +0x28 is the previously identified SetURL slot. This resolves the decompiler's empty argument display. The initial log labels param_2 as URL and param_3 as health-ping identifier; param_3 is separately copied into callback/helper setup before SetURL. Mapping [ESP+0x2C] to param_2 is strongly consistent but needs stack-slot initialization confirmation. Subsequent +0x24 and +0x38 calls align with SetVerb and ProcessRequest; verb at DAT_026efbfc remains undecoded. Next inspect callers of FUN_0070dbd0 and the bytes at DAT_026efbfc.


**FCB-015 continuation (2026-12-29):** The owner supplied the enclosing caller `FUN_006fafd0` for the three references to `FUN_0070dbd0`. In its network-lag detected diagnostic branch, it builds an `Internet` health-ping identifier with hard-coded URL `http://www.unrealengine.com`. When `param_1 != 0`, it additionally builds `FortniteService` and `IdentityService` identifiers; their URL values are returned by two service-object virtual calls through vtable-derived slots at `+0x1C). This confirms that `FUN_0070dbd0` serves Fortnite-specific health checks for Internet, FortniteService, and IdentityService. The two dynamic URLs and provider implementations remain unresolved. No evidence yet identifies either URL as an MCP endpoint. Next inspect the provider virtual methods/returned strings and decode `DAT_026efbfc`; continue the MCP call-path search separately.


**FCB-015 continuation (2026-12-29):** The owner decoded `DAT_026efbfc`, the 8-byte string passed by FortniteGame health-ping function `FUN_0070dbd0` to the HTTP request's SetVerb slot. The successive UTF-16LE code units are `G` (`0x47`), `E` (`0x45`), `T` (`0x54`), and null (`0x00`), confirming the verb is `GET`. Combined with caller `FUN_006fafd0`, this establishes GET health checks for `Internet` (literal URL `http://www.unrealengine.com`), `FortniteService`, and `IdentityService`. The latter two URLs are returned dynamically by service-object virtual methods at vtable offset `+0x1C`; their values remain unknown. This health-check path is not yet identified as MCP. The health-check verb subtask is complete; resume the separate MCP-specific route/config call-path investigation.


**FCB-015 continuation (2026-12-30):** The owner supplied `FUN_00562d60`, used by Fortnite MCP caller `FUN_00864400), and its helper `FUN_00d9f4c0`. The constructor-like helper allocates a 0x20-byte callback object, stores the supplied callback pointer in an object field, initializes a reference-like pair, obtains an additional 8-byte value, and installs its final vtable. `FUN_00d9f4c0` stores a pointer from `param_2 + 8` alongside a value returned by `FUN_00da02d0`; with the latter's previously established UObject serial-number bookkeeping role, the pair is strongly consistent with an Unreal weak UObject reference. This is callback/lifetime bookkeeping, not URL construction. Next inspect `FUN_0091f790`, the reflected `AssignWorkerToBuilding` dispatch path, to follow how the MCP URL key, request data, and callback wrapper are combined.


**FCB-015 continuation (2026-12-30):** The owner supplied `FUN_0091f790`, called from Fortnite MCP path `FUN_00864400`. It initializes the `McpClientCommandUrl` key structure through `FUN_00565c00`, copies two supplied string-like inputs into local temporary storage, and resolves a reflected function identifier through `FUN_00da3580(DAT_0318a424, DAT_0318a428)` (previously associated with `AssignWorkerToBuilding`). It calls the object virtual method at byte offset `+0xD0) on `*param_1`, passing the reflected identifier and a pointer to prepared local data. `FUN_0091b370` is called both with `param_5` and with a local temporary structure; its behavior remains unknown. This establishes a reflected MCP operation dispatch stage, but not the HTTP transport call or final URL. Next inspect `FUN_0091b370`, then trace the `+0xD0) virtual target toward the MCP request implementation.


**FCB-015 continuation (2026-12-30):** The owner supplied `FUN_0091b370`, called twice by the reflected MCP wrapper `FUN_0091f790`. This helper conditionally invokes a source object's vtable slot `+0x28) to assign an object-like reference to the destination, or releases an existing destination through slot `+0x24) when the source is empty. It also copies a UTF-16 string-like member and an additional 32-bit field. This is consistent with object/string structure assignment; the exact type and virtual method semantics remain unknown. It is not URL construction or HTTP transport. Next identify the concrete target of the `+0xD0) virtual call in `FUN_0091f790`, tracing the object at `*param_1` back through `FUN_00864400` to its vtable initialization.


**FCB-015 continuation (2026-12-30):** The owner supplied `FUN_00864400`, the caller of the reflected `AssignWorkerToBuilding` dispatch. Before creating the callback and dispatching `McpClientCommandUrl`, it calls `FUN_0084e810(&local_24, iVar1, param_2)` and rejects the action with `Unable to find a hero by that name.` when `local_20 < 2). It then calls `FUN_0084e300(&local_30, iVar1, param_3)` and rejects it with `No building of that type found in the profile` when `local_2c < 2). Only after both lookups pass does it create the callback wrapper and call `FUN_0091f790(&local_24, &local_30, param_4, local_18)`. This establishes that the MCP gameplay operation is gated by local hero/building lookups. The first dispatcher argument is populated by `FUN_0084e810) and dereferenced before its `+0xD0) virtual call; its exact type and vtable target remain unknown. Next inspect `FUN_0084e810` to identify what it stores in `local_24`.


**FCB-015 continuation (2026-12-30):** The owner supplied `FUN_0084e810`, the hero lookup called by `FUN_00864400`. It iterates profile records, finds each candidate's `hero_name` field, compares the UTF-16 value with the requested hero name, and on a match copies an associated UTF-16 value (record offset `+0x14), length at `+0x18)) into a pointer/length/capacity output structure. If no match is found, it returns an empty structure. The meaning of the associated value remains unconfirmed. This output shape conflicts with `FUN_0091f790)'s current decompiler interpretation of its first argument as an object pointer with a vtable call at `+0xD0); the caller passes the same `&local_24` location as the lookup output. A prototype/calling-convention/argument mapping issue is possible. Do not follow the virtual target yet. Next inspect Listing around the actual `FUN_0091f790` call by clicking that call in the `FUN_00864400` Decompiler, and provide 8–12 instructions before and 3–5 after it.


**FCB-015 continuation (2026-12-30):** The owner supplied Listing around `FUN_00864400:0x00864570). Immediately before calling `FUN_0091f790`, the caller executes `MOV ECX,ESI` and then pushes four explicit stack arguments. This confirms the hidden `__thiscall` argument: `param_1) is ESI/the original calling object, `param_2) is `&local_24` (hero lookup string output), `param_3) is `&local_30` (building lookup string output), `param_4) is the forwarded caller argument, and `param_5) is `&local_18` (callback-related structure). This resolves the apparent ABI/type mismatch: the hero lookup output is not the vtable-bearing object. The `+0xD0) call in `FUN_0091f790` dispatches on ESI/the calling object; its concrete implementation and class remain unknown, and it is not established as HTTP transport. Next inspect callers/references to `FUN_00864400) to identify the object class and the `+0xD0) vtable implementation.


**FCB-015 continuation (2026-12-30):** The owner supplied Listing around the only identified caller of `FUN_00864400`, at `0x00A44219). The instruction `MOV ECX,EDI` immediately before the call confirms EDI is the hidden `__thiscall` object argument received by `FUN_00864400). That same object parameter is passed from `FUN_00864400) to `FUN_0091f790) via `MOV ECX,ESI` at `0x0086455F). Consequently, the `+0xD0) virtual call in `FUN_0091f790) dispatches on the object originally held in EDI at the outer call site. Its class and concrete virtual target remain unknown. Next inspect the Decompiler output for the enclosing function containing `0x00A44219) to trace how EDI is obtained and identify the owning class.


**FCB-015 continuation (2026-12-31):** The owner supplied `FUN_00a44130`, the enclosing function for the observed call at `0x00A44219) into `FUN_00864400`. It reads fields at offsets `+0x0C), `+0x10), and `+0x54) from `param_1). Depending on the state at `+0x10), it prepares temporary string-like structures through `FUN_00db0950` (using a value selected through `+0x54)) or `FUN_00db0930` (using the pointer at `+0x0C)). It prepares two such structures and an additional temporary value, updates the state/count field at `+0x10), then calls `FUN_00864400`; Listing confirms ECX/EDI is the hidden this pointer at that call. The exact meanings of those fields/strings and the source object's type remain unknown. Next inspect callers/references to `FUN_00a44130` to trace the origin of its `param_1) object.


**FCB-015 continuation (2026-12-31):** Listing around DATA reference `0x00963800) shows a registration sequence that pushes handler `FUN_00a44130`, action name `McpHeroAssignToBuilding`, and module name `/Script/FortniteGame`, then calls `FUN_0093a270`; the returned EAX value is passed to `FUN_00d59420). This directly associates `FUN_00a44130` with the named FortniteGame MCP action `McpHeroAssignToBuilding`. Adjacent registrations include `McpGrantSchematicXP`, `McpHeroCreate`, `McpHeroDelete`, and `McpHeroRename`, each paired with a handler pointer. The exact responsibilities of `FUN_0093a270` and `FUN_00d59420` remain unverified. Next inspect `FUN_00d59420` to determine how the resolved value is consumed/stored.


**FCB-015 continuation (2026-12-31):** The owner supplied `FUN_00d59420`, called after the registration helper `FUN_0093a270`. Its body ignores `param_1` and forwards `param_2` and `param_3` to `FUN_00d47270`; it performs no other visible work. Next inspect `FUN_00d47270` to determine how the registration value/metadata are consumed or stored. Keep parameter roles provisional until the call-site ABI is reconciled.


**FCB-015 continuation (2026-12-31):** The owner supplied `FUN_00d47270`, reached from the `FUN_00d59420` wrapper. It manages a dynamic array at `this+0x178), with count at `+0x17C), capacity at `+0x180), and 12-byte entries. It increments the count, grows the array when needed, then stores two 32-bit values (`local_8`, `local_4)) plus the supplied handler pointer (`param_3)) in each entry. Before appending it calls `FUN_00d0ab40(param_2,1,1)`, previously identified as a two-word FName-like name constructor; the two local words appear to be its output, but the exact output pointer/ABI must be confirmed from Listing. Together with the registration sequence for `McpHeroAssignToBuilding` and `FUN_00a44130`, this strongly supports an object-owned action-name/handler registry. Next inspect Listing around the `FUN_00d0ab40` call in `FUN_00d47270` to verify the output storage and argument mapping.


**FCB-015 continuation (2026-12-31):** Listing at the start of `FUN_00d47270` confirms the name-key output mapping: the function preserves its registry object in ESI, pushes the action-name argument and two `1` options, sets ECX to `&local_8`, and calls `FUN_00d0ab40`. The decompiler then shows `local_8` and `local_4` stored as the first two words in the 12-byte array entry, with the handler pointer as the third word. This confirms that each registered action name is converted into a two-word key and stored alongside its handler. Next inspect `FUN_0093a270`, which is called with the handler, action name, and `/Script/FortniteGame` module path immediately before the registry append, to establish what its return value represents.


**FCB-015 continuation (2026-12-31):** The owner supplied `FUN_0093a270`, a lazy class-registration/accessor that calls `FUN_00d507b0` with the package path supplied by the caller, class name `FortCheatManager`, static storage `DAT_0318c108), class metadata, and config name `Game`. The observed package argument is `/Script/FortniteGame`. The return value is the registered class object pointer/UClass-style metadata. Call-site stack cleanup shows the action name and handler pointer remain for `FUN_00d59420), while the returned class pointer becomes the registry object's first argument/hidden this value passed to `FUN_00d47270). That function stores the two-word action-name key and handler pointer in the class-owned 12-byte entry array. This identifies FortCheatManager as the owner of the named gameplay MCP handler registry. Next trace the read/use side: find references to `DAT_0318c108` and functions reading array offsets `+0x178), `+0x17C), and `+0x180` to locate runtime action lookup/invocation.

**FCB-015 continuation (2026-12-31):** The owner supplied `FUN_00d47c50`, a native-function binding routine identified by its embedded Unreal `CoreUObject/Private/UObject/Class.cpp` source path and the diagnostic `Failed to bind native function %s.%s`. It obtains a candidate registry object through `FUN_00d4fd50`, scans the array at `+0x178) using count `+0x17C), and compares each 12-byte record's two-word name key with the function object's name at `+0x10)/`+0x14). On match it installs the record's handler pointer at function-object offset `+0x74). This matches the key/handler record format written by `FUN_00d47270` and identifies the registry's native-function binding reader. The supplied `FUN_00d4fd50` follows a chain through offset `+0x18) and checks `/Script/CoreUObject` metadata; its caller consumes its EAX result as a pointer despite Ghidra's current `void` signature, so the exact prototype and returned object type remain unresolved. Next inspect `FUN_00d4fe50`, then confirm the implicit argument/return mapping in Listing if needed. This is not yet proof of the incoming MCP request-to-handler invocation path.

**FCB-015 continuation (2026-12-31):** The owner supplied `FUN_00d4fe50`, a function returning `int *` that lazily initializes and caches `DAT_031c22d8`. Its initialization path constructs name metadata for the literal `Class`, resolves package-related objects using `/Script/CoreUObject`, performs virtual initialization calls, and writes a metadata value at object offset `+0x7C`. This is consistent with the static class metadata accessor for the CoreUObject `Class` type; exact virtual method names and the field's semantics remain unverified. This explains the class-metadata lookup used by `FUN_00d4fd50` during the native-function binding scan. The `FUN_00d4fd50` prototype is still inconsistent with its caller (displayed as `void`, although the caller consumes EAX as a pointer); inspect the Listing around that call in `FUN_00d47c50` to reconcile argument/return handling. The MCP request-to-handler invocation path remains unproven.

**FCB-015 continuation (2026-12-31):** Listing around `FUN_00d47c50` resolves the return-ABI discrepancy for `FUN_00d4fd50`. At `0x00d47c55), ECX is saved in ESI; `FUN_00d4fd50` is called at `0x00d47c57`; its EAX result is copied to EBP at `0x00d47c63). The caller then reads the registry array/count from EBP offsets `+0x178`/`+0x17C`. Thus the helper returns the pointer used as the registry-bearing object, despite Ghidra displaying a `void` return. The input object is passed in ECX, with no explicit stack argument. The exact C++ type of the returned object remains provisional. This confirms `FUN_00d47c50` as the native-function binding reader, not the inbound MCP request dispatcher. Next trace invocation of the native function pointer installed at function-object offset `+0x74`, or locate Fortnite-side code that resolves/invokes the named `FortCheatManager` functions. The `FUN_00d4fe50` metadata-initializer branch does not need further expansion at this stage.

**FCB-015 continuation (2026-12-31):** Listing around `FUN_00d47c50` resolves the return-ABI discrepancy for `FUN_00d4fd50`. At `0x00d47c55`, ECX is saved in ESI; `FUN_00d4fd50` is called at `0x00d47c57`; its EAX result is copied to EBP at `0x00d47c63`. The caller then reads the registry array/count from EBP offsets `+0x178`/`+0x17C`. Thus the helper returns the pointer used as the registry-bearing object, despite Ghidra displaying a `void` return. The input object is passed in ECX, with no explicit stack argument. The exact C++ type of the returned object remains provisional. This confirms `FUN_00d47c50` as the native-function binding reader, not the inbound MCP request dispatcher. Next trace invocation of the native function pointer installed at function-object offset `+0x74`, or locate Fortnite-side code that resolves/invokes the named `FortCheatManager` functions. The `FUN_00d4fe50` metadata-initializer branch does not need further expansion at this stage.

**FCB-015 interpretation refinement (2026-12-31):** The array written by `FUN_00d47270` and read by `FUN_00d47c50` is a class-owned native-function lookup/binding table, not an inbound MCP request registry. The CoreUObject `Class.cpp` binding path matches the reflected function name and installs its native implementation pointer at function-object offset `+0x74`. Fortnite's `McpHeroAssignToBuilding` registration maps to `FUN_00a44130`, which leads to `FUN_00864400` and prepares an outbound MCP client operation using `McpClientCommandUrl` / `AssignWorkerToBuilding`. These are separate layers. Next inspect Listing around the indirect vtable call at offset `+0xD0` in `FUN_0091f790` to identify the concrete outbound request-dispatch implementation. Do not interpret the native-function table as an incoming MCP request dispatcher.

**FCB-015 continuation (2026-12-31):** Listing in `FUN_0091f790` confirms a reflected-function invocation pattern. The code pushes a pointer to prepared parameter data (`local_34`), calls `FUN_00da3580` with name words `DAT_0318a424` and `DAT_0318a428`, pushes the returned EAX pointer, sets ECX to object `EBX), and invokes the virtual method at `[ESI+0xD0]` where `ESI=[EBX]` is the vtable. This strongly matches Unreal `UObject::ProcessEvent(UFunction*, void*)`, although the exact virtual symbol is not directly recovered. This demonstrates the local reflected-function invocation stage for the outbound MCP operation, but not the implementation's HTTP request construction/send or MCP hostname resolution. Next trace the concrete reflected operation's implementation toward the HTTP request builder/transport.

**FCB-015 continuation (2026-12-31):** The owner supplied `FUN_00479c60`, whose full decompiler body only calls `FUN_00d0ac30(L"AssignWorkerToBuilding", 1, 1)` and returns. This is a generated reflected-name/FName initializer, not the gameplay implementation or HTTP sender. Previous references to this address as an operation registration wrapper are narrowed accordingly: it constructs name metadata for the reflected lookup. `FUN_0091f790` separately resolves the reflected function using `DAT_0318a424`/`DAT_0318a428` and invokes it on `EBX` through vtable slot `+0xD0` (strongly matching ProcessEvent). The UFunction object, owning class, and implementation remain unresolved. Next inspect Listing around the call in `FUN_00479c60` to determine the ECX destination, then trace references to the name globals.

**FCB-015 continuation (2026-12-31):** Listing at `0x00479c60` shows the generated initializer pushes `L"AssignWorkerToBuilding"`, two `1` options, loads `DAT_0318a424` into ECX, and calls `FUN_00d0ac30`. The adjacent `0x00479c40` initializer uses the same helper for `ApplyAlteration` but stores it at `DAT_0318a41c`. This confirms the global destination used for the AssignWorkerToBuilding name construction. The same words `DAT_0318a424`/`DAT_0318a428` are passed by `FUN_0091f790` to `FUN_00da3580`; its result is then passed to the object's virtual slot `+0xD0` (strongly matching ProcessEvent). Thus the generated name is directly connected to the reflected lookup/invocation sequence; it is not the implementation. Next inspect `FUN_00da3580` to identify the exact lookup target and returned pointer type. The HTTP construction/send edge and MCP hostname remain unresolved.

**FCB-015 continuation (2026-12-31):** The owner supplied `FUN_00da3580`, which delegates to `FUN_00d4cd90(param_1,param_2,1)` and returns its pointer result. If lookup fails while `DAT_031c3b98` is enabled, it emits `Failed to find function %s in %s`; the embedded source path is Unreal `CoreUObject/Private/UObject/ScriptCore.cpp`, line 0x3ce. In the caller `FUN_0091f790`, ECX is set to target object `EBX` and the two words `DAT_0318a424)/`DAT_0318a428` are pushed as the reflected name. The returned pointer is pushed for the target object's virtual `+0xD0` call, with prepared parameter data also supplied. This strongly identifies a UObject-level reflected-function lookup returning a UFunction-like pointer, followed by a ProcessEvent-style invocation; the exact public API symbol remains unverified. Next inspect `FUN_00d4cd90`, the underlying search implementation. The downstream implementation-to-HTTP edge and MCP base hostname remain unresolved.

**FCB-015 continuation (2026-12-31):** The owner supplied `FUN_00d4cd90`, the underlying reflected-function lookup called by `FUN_00da3580`. It first searches a function-related table rooted at object/class offset `+0xAC) through `FUN_017a3080`; entries are 0x14 bytes and a hit returns the pointer at entry offset `+0x08). When the final flag is `1` and the local lookup misses, it searches additional structures at `+0x124), `+0x160)/`+0x164), and `+0xE8), with recursive lookup calls. This is consistent with interface/inherited class fallback, but exact field meanings and fallback order remain provisional pending Listing/register validation. The `ScriptCore.cpp` failure diagnostic in `FUN_00da3580` plus this table search strongly match Unreal `UClass::FindFunctionByName`, returning a UFunction-like pointer or null. The existing `FUN_0091f790` call then passes that pointer and prepared parameter data to virtual slot `+0xD0), strongly matching ProcessEvent. Next identify the target object/class passed through from `FUN_00864400` by inspecting the Listing around its call in `FUN_00a44130` (ECX setup and stack arguments). The concrete implementation-to-MCP HTTP request edge and base hostname remain unresolved.

**FCB-015 continuation (2026-12-31):** Listing for `FUN_00d4fd50` resolves the decompiler's wrong signature. The function takes its starting object in ECX (saved to ESI), walks the outer chain through object offset `+0x18), and returns the first candidate that passes its class-metadata test in EAX, or null. It gets the CoreUObject `Class` metadata through `FUN_00d4fe50`, with `/Script/CoreUObject` explicitly pushed as an argument; the latter's Ghidra signature also omitted this stack argument. The class test reads the candidate class pointer at `+0x0C) and performs an unsigned range-style comparison using metadata offsets `+0x58)/`+0x5C); exact field names remain unverified. This resolves the prior concern: `FUN_00d4fd50` does return the pointer consumed by its caller. It is a general outer-chain/class test with multiple callers, not the MCP dispatcher itself. Next inspect Listing at `FUN_00d47c50:0x00d47c57` to establish which object the binder passes in ECX. The incoming MCP request-to-handler invocation path remains open.

**FCB-015 continuation (2026-12-31):** Listing around `FUN_00d47c50:0x00d47c57` directly confirms that the native-function binder saves its incoming ECX object in ESI, passes that same object to `FUN_00d4fd50`, and stores the returned owner pointer in EBP. It tests flag bit `0x400` at object `+0x58); if clear it writes fallback `FUN_00daa110` to `+0x74). If set, it reads the owner registry at `+0x178)/`+0x17C), reads the function's two-word name at `+0x10)/`+0x14), calculates the array end using 12-byte records, and compares each record's first two dwords. Together with the FortCheatManager registration/writer evidence, this directly connects the native binder to that class-owned handler table. The Listing excerpt ends during the comparison loop; the successful-match store and no-match diagnostic should be checked in the tail at `0x00d47ca5–0x00d47d80`. This is native-function binding evidence, not proof of the incoming MCP request-to-handler invocation path. The symbolic meaning of flag `0x400` remains unknown.

**FCB-015 continuation (2026-12-31):** The owner supplied the remainder of `FUN_00d47c50` Listing. On a registry key match, `0x00d47d6b` loads the third dword of the matched 12-byte entry (`[EAX+0x08]`) and stores it at function-object offset `+0x74), confirming successful native-handler installation. If no entry matches, the routine conditionally logs `Failed to bind native function %s.%s`; the log is suppressed when function-object flag bit `0x100) is set or when `DAT_031c1a90 < 3). It releases temporary name strings and returns without a matched handler pointer. The earlier branch confirms that when bit `0x400) is clear, fallback `FUN_00daa110` is installed at `+0x74); when set, the name-to-handler array is searched. The binder's fallback, match, and miss branches are now covered. Flag names remain unknown. This completes static registration/binding analysis but does not prove an incoming MCP request invokes the bound handler. Next return to the Fortnite MCP request-to-operation path; Phase 1 remains open alongside target-build redirect and auth/profile startup questions.

**FCB-015 continuation (2027-01-01):** Listing from `FUN_0091f790` confirms a reflected-lookup-then-virtual-dispatch sequence. The object vtable is loaded from `[EBX]`; `FUN_00da3580` is called with EBX as ECX, globals `DAT_0318a424)/`DAT_0318a428), and `&local_34). Its EAX result is pushed, EBX is restored as ECX, and the object’s vtable method at byte offset `+0xD0` is invoked. Thus the +0xD0 method receives the reflected lookup result on the same Fortnite operation object. The call is indirect and is not itself a direct call to the returned pointer. Exact +0xD0 implementation, object class, helper return/output semantics, and connection to the registered native handler remain unresolved. Next inspect `FUN_00da3580` and identify the concrete vtable implementation. MCP network/request parser linkage remains open.

**FCB-015 continuation (2027-01-01):** The owner supplied `FUN_00da3580`, which calls `FUN_00d4cd90(param_1,param_2,1)` and returns its result. On a null result, when `DAT_031c3b98` enables diagnostics, it emits the CoreUObject `ScriptCore.cpp` message `Failed to find function %s in %s` (line `0x3CE`). This strongly matches Unreal's checked reflected-function lookup, commonly `FindFunctionChecked`, though the exact symbol name remains inferred. Re-reading the caller Listing shows `&local_34` is pushed before the two FName words and remains on the stack after the lookup call; the returned EAX pointer is then pushed, and the same target object is called through vtable slot `+0xD0`. This is the expected argument layout for `ProcessEvent(UFunction*, void* Parameters)`, making slot `+0xD0` a high-confidence ProcessEvent-compatible dispatch. The concrete slot implementation still needs mapping. This confirms reflected lookup plus event-style invocation in the operation path, but it does not yet prove the target object is FortCheatManager or that the names `AssignWorkerToBuilding` and `McpHeroAssignToBuilding` are the same registration. The incoming request parser remains open. Next inspect `FUN_00d4cd90` and resolve the target object's vtable.

**FCB-015 continuation (2027-01-01):** The owner supplied `FUN_00d4cd90`, the lookup called by `FUN_00da3580`. It hashes/looks up the supplied two-word name through `FUN_017a3080), checks a primary map at object offset `+0xAC) with `0x14)-byte entries, and returns the function pointer at entry offset `+0x08). With the extended lookup option enabled, a miss leads to additional lookups through maps at `+0x124) and `+0xE8), a `0x0C)-byte-entry array at `+0x160) with count at `+0x164), recursive lookup calls, and cache writes through `FUN_016650d0); one path is gated by a nonzero field at `+0x20). This strongly resembles class-level reflected-function lookup with additional hierarchy/interface-related resolution and caching, but exact field meanings remain unverified. Together with the ScriptCore missing-function diagnostic and caller stack layout, it supports a ProcessEvent-compatible invocation at the following +0xD0 virtual call. Next inspect Listing around the call from `FUN_00da3580` to `FUN_00d4cd90` to reconcile register/stack mapping. Target class and concrete virtual implementation remain unresolved.


**FCB-015 continuation (2027-01-01):** Listing at FUN_00da3585–0x00da359d resolves the lookup-context ambiguity. FUN_00da3580 preserves its incoming operation instance in EBX, pushes the two name words and lookup option 1, then loads [EBX+0x0C] into ECX before calling FUN_00d4cd90. In the UE4 UObject layout, +0x0C is the class pointer, so the reflected name lookup is performed on the target instance's class metadata. The helper stores/tests the returned EAX pointer. Back in FUN_0091f790, that function pointer is passed to the same target instance's virtual slot +0xD0, while the previously pushed &local_34 remains as the parameter-frame pointer. This strongly confirms the pattern of class-based reflected function lookup followed by a ProcessEvent-compatible invocation. Likely API analogues are UClass::FindFunctionByName and ProcessEvent; the exact target-build symbols remain inferred, not recovered. The operation object's concrete class, +0xD0 implementation, any relationship to the FortCheatManager native registry, the incoming request parser, and the HTTP transport edge remain unresolved. Next identify the target instance/class and map its +0xD0 vtable implementation. The Listing check inside FUN_00da3580 is complete.


**FCB-015 continuation (2027-01-01):** Listing at the entry of FUN_0091f790 shows the function preserving its incoming ECX object pointer in EBX at 0x0091f7A9. It subsequently initializes local string-like storage using the `McpClientCommandUrl` literal and copies a caller-supplied string-like value into local_34 (with an allocation path through FUN_00ca6c50 and memcpy). The exact behavior of FUN_00565c00 and the local URL/config data is not assigned beyond what the Listing establishes. Combined with the previously supplied later Listing in the same function, the preserved EBX instance is the object used for class-based reflected lookup and the subsequent vtable +0xD0 invocation. Concrete class and concrete virtual implementation remain unknown. Next trace the object at the FUN_00864400 call site/callers, then map its +0xD0 vtable entry.
**FCB-015 continuation (2027-01-01):** Listing around call site 0x00A44219 shows `MOV ECX,EDI` immediately before `CALL FUN_00864400`, proving that the EDI value at that point is the object pointer passed into FUN_00864400. Nearby helper calls to FUN_00DB0950/FUN_00DB0930 instead use ECX=ESI, separating the wrapper's ESI-based state/context from the EDI target. Fields on ESI at +0x0C, +0x10, and +0x54 are accessed, but their meanings are not yet established. The supplied range starts at 0x00A441AF and omits the function prologue/earlier EDI assignments, so EDI's origin and the target's concrete class remain unknown. Next inspect FUN_00A44130 from its entry through 0x00A441AF, focusing on EDI's first definition.
## FCB-015 continuation — 2027-01-01: FortCheatManager handler receiver is the operation target

The owner supplied the entry Listing for `FUN_00A44130`. Its prologue loads the first stack argument into ESI, saves EDI, and executes `MOV EDI,ECX` at `0x00A44139`; therefore EDI retains the function's incoming receiver object. The previously supplied later Listing shows `MOV ECX,EDI` at `0x00A44217` followed by `CALL FUN_00864400` at `0x00A44219`. The object passed into the operation dispatcher is consequently the same receiver originally supplied to `FUN_00A44130`. ESI is the first stack argument/parameter-state structure; exact type and fields remain unknown.

The registration/binding evidence already recorded in this dossier ties `FUN_00A44130` to `McpHeroAssignToBuilding` in the `/Script/FortniteGame` `FortCheatManager` class registry: `FUN_0093A270` obtains the class metadata, the registration wrapper appends the action-name key and handler pointer to its class-owned array, and `FUN_00D47C50` binds the matching native handler pointer into the reflected function object. Under the normal UE native-function receiver convention, this makes the target a `FortCheatManager`-compatible instance, possibly of a derived runtime class.

The same receiver is carried into `FUN_0091F790`, where the distinct reflected function name `AssignWorkerToBuilding` is looked up against the receiver's dynamic class and invoked on that receiver via virtual slot `+0xD0`. This connects the native action handler `McpHeroAssignToBuilding` to its reflected follow-on operation without conflating the two names.

**Resolved:** EDI's origin is the incoming ECX receiver of the registered native handler; that same object is passed to `FUN_00864400`. The receiver is tied to the FortCheatManager native registry.

**Still unresolved:** exact dynamic object class; concrete implementation at vtable `+0xD0`; HTTP request creation/send edge; incoming MCP parser.

Next inspect the `FortCheatManager` vtable or trace the `+0xD0` slot implementation, then continue from the reflected invocation toward WinINet.

**FCB-015 continuation (2027-01-01):** The owner supplied the complete decompiler output for `LAB_00962820`, passed as a callback during FortCheatManager class registration. Parsing the supplied output yields 291 named registration expressions: 32 `Mcp*`, 12 `MyFort*`, and 247 other cheat/debug/gameplay utility names; there are 256 distinct handler-symbol labels, so some names share handler targets. These are counts of the supplied decompiler text, not a runtime count. The list includes `McpHeroAssignToBuilding` → `FUN_00A44130`. The repeated decompiler form `FUN_0093A270(package, name, handler)` followed by `FUN_00D59420(uVar1)` must be reconciled with the already inspected one-parameter class accessor body and raw call-site Listing at `0x00963800`: the accessor resolves/returns FortCheatManager class metadata from the package argument, while the action name and handler pointer remain for the subsequent registration wrapper. `LAB_00962820` is therefore a bulk native-handler registration callback, not an inheritance or vtable-setup routine. It does not identify the parent class or slot `+0xD0` implementation. Next return to class metadata/vtable setup and resolve the target receiver's `+0xD0` slot, then trace the reflected operation toward HTTP construction/send.
**FCB-015 continuation (2027-01-01):** The owner supplied decompiler output for FUN_00D507B0, called during the FortCheatManager class accessor/registration path. It allocates one of two object sizes (0x184 or 0x1D0) based on a stack flag, initializes a name-like value and obtains a class-like object via FUN_00D432B0 or FUN_00D436F0. A callback at stack location `in_stack_00000034` returns a class-like pointer that is passed to the new class object's vtable slot +0x114 (or null when it equals the new object), strongly suggesting superclass/UStruct relationship setup. The helper also writes a word at object offset +0x7C and invokes further virtual methods, but their semantics are not assigned. Ghidra's inferred prototype is unreliable: param_3 is treated both as storage for the new class pointer and as a callable function pointer; other stack function pointers are mis-typed as char/undefined. The previously seen FortCheatManager call supplies multiple callbacks including LAB_00962820 and LAB_00913540, but the current decompilation does not prove which is the +0x34 callback. Next inspect LAB_00913540 as the likely superclass accessor, then verify the callback mapping in the FUN_0093A270 caller Listing if needed. Parent class, target +0xD0 implementation, HTTP send path, and inbound parser remain open.
**FCB-015 correction (2027-01-01):** The owner supplied LAB_00913540 decompiler output. It is a `void` function accepting `int *param_1`; when `*param_1 != 0`, it calls FUN_0083FF50(param_1), then returns. It does not return a class pointer. Withdraw the earlier hypothesis that LAB_00913540 is the likely superclass accessor. The separate FUN_00D507B0 observation still shows an unidentified stack callback whose returned class-like pointer is passed to the newly created class object's vtable slot +0x114, but no evidence maps that callback to LAB_00913540. Next inspect FUN_0083FF50, then use Listing at FUN_0093A270/FUN_00D507B0 to map the actual callback arguments. Parent class, target +0xD0 implementation, HTTP send path, and inbound parser remain open.
**FCB-015 continuation (2027-01-01):** `LAB_00913540` checks the first word of its pointer argument and conditionally calls FUN_0083FF50; it returns void and is not a superclass accessor. `FUN_0083FF50` is a constructor-like `__thiscall` routine: it calls FUN_015AA7E0 first, then writes `PTR_FUN_027B8FAC` as the object's vtable pointer and initializes member fields. This sequencing strongly matches a derived constructor calling a base constructor before installing its own vtable. Consequently FUN_015AA7E0 is the leading base-constructor candidate for the class being initialized by the FortCheatManager accessor, assuming LAB_00913540 maps to the class-constructor callback slot; that argument mapping remains to be verified in caller Listing. FUN_0083FF50 also performs one-time asset-like path initialization for `/Game/Building/TextureData/WallOuter/Diffuses/AIDebugTrans`, initializes several offsets/flags, and calls FUN_00D44B80, with exact field semantics unknown. Next inspect FUN_015AA7E0 to identify the likely base class; verify callback argument position if needed.
**FCB-015 continuation (2027-01-01):** `FUN_015AA7E0` calls FUN_00D9EC20(param_2) before installing `PTR_FUN_02C1A34C` as the object's vtable and initializing its fields. It obtains a value via FUN_019F3750(L"/Script/Engine") and stores it at param_1[8] (byte offset +0x20); this is an Engine-package lookup, but the result is not yet proven to be a superclass pointer. Other observed initialization includes bit-clears in param_1[9], zeroing indices 0x0F–0x14, constants 0x41B80000/0x41A80000/0x461C4000/0x41F00000 at indices 0x0B/0x0C/0x0A/0x0D, and byte value 2 at index 0x0E. The constructor-like chain is now LAB_00913540 → FUN_0083FF50 → FUN_015AA7E0 → FUN_00D9EC20. Successive vtable writes are consistent with successive constructor stages, but exact class names/inheritance remain unproven. Next inspect FUN_00D9EC20.
**FCB-015 continuation (2027-01-01):** `FUN_00D9EC20` installs `PTR_FUN_027411C0`, calls FUN_00D704D0, validates the active construction initializer, stores the current object pointer into it and clears byte offset +0x0A. Its embedded CoreUObject diagnostic names `UObject(const FObjectInitializer&)` and cites `UObjectGlobals.cpp` line 0x8BD. This strongly identifies FUN_00D9EC20 as the UObject FObjectInitializer constructor path. The observed chain is LAB_00913540 → FUN_0083FF50 → FUN_015AA7E0 → FUN_00D9EC20, consistent with layered object construction; intermediate class names/formal inheritance edges remain unknown. The `/Script/Engine` value looked up by FUN_015AA7E0 and stored at +0x20 is not proven to be a superclass pointer. UObject base layer reached; next verify callback roles and parent metadata in Listing around FUN_0093A270/FUN_00D507B0, then resolve the receiver's vtable +0xD0 implementation. HTTP send edge and inbound MCP parser remain open.
**FCB-015 correction/resolution (2027-01-01):** Listing at the FortCheatManager `FUN_0093A270` setup call maps the 13th stack argument at callee-entry `ESP+0x34` to `FUN_009548A0`, and the 10th at `ESP+0x28` to `LAB_00913540`. `FUN_00D507B0` invokes the callback at `in_stack_00000034` and passes its returned class-like pointer to the new class object's vtable slot +0x114. Thus FUN_009548A0, not LAB_00913540, is the FortCheatManager superclass/class-parent accessor. LAB_00913540 is a separate guarded constructor callback; it calls FUN_0083FF50, which chains through FUN_015AA7E0 to the UObject FObjectInitializer constructor FUN_00D9EC20. The previous LAB_00913540-as-parent hypothesis is superseded. Next inspect FUN_009548A0 to identify the parent class metadata.
**FCB-015 continuation (2027-01-01):** The owner supplied FUN_009548A0 decompiler output: it calls FUN_019F6CB0(L"/Script/Engine") and returns; Ghidra infers `void`. Because FUN_00D507B0 invokes this callback and treats its result as a class-like pointer passed to the created class object's vtable +0x114, the callback's machine-level return/ABI must be checked rather than trusting the inferred void prototype. The helper's package argument `/Script/Engine` does not itself identify a class named Engine. Next inspect FUN_019F6CB0 and the FUN_009548A0 Listing to determine whether a class-like result is returned in EAX. Exact parent name, receiver +0xD0 implementation, HTTP send edge, and inbound parser remain open.
**FCB-015 continuation (2027-01-01):** `FUN_019F6CB0` lazily registers/returns class `CheatManager` with package/config metadata `Engine`, storing the class pointer in `DAT_0326A49C`. Since the verified FortCheatManager class setup maps `FUN_009548A0` to the callback consumed at `FUN_00D507B0` stack offset +0x34, and that callback calls `FUN_019F6CB0(L"/Script/Engine")`, the callback result is `/Script/Engine.CheatManager`. The created `/Script/FortniteGame.FortCheatManager` class receives that result as its superclass through virtual slot +0x114. Direct parent relationship established: FortCheatManager → Engine.CheatManager. Intermediate constructor layers remain unnamed. Next resume operational tracing at the receiver's vtable +0xD0 target, then MCP operation to HTTP send edge; inbound MCP request parser remains untraced.
**FCB-015 continuation (2027-01-01):** `FUN_019F6CB0` lazily registers/returns class `CheatManager` with package/config `Engine`, storing the pointer in `DAT_0326A49C`. The FortCheatManager setup Listing maps `FUN_009548A0` to `FUN_00D507B0` callee-entry stack offset +0x34; that callback calls `FUN_019F6CB0(L"/Script/Engine")`, and `FUN_00D507B0` passes its return to the new class object's parent-setting virtual method at +0x114. Direct parent established: `/Script/FortniteGame.FortCheatManager` → `/Script/Engine.CheatManager`. The intermediate constructor-like class names remain unknown. Next resume operational tracing at receiver vtable +0xD0 and trace toward HTTP request/send; inbound MCP parser remains open.

## 2027-01-01 — Bulk Ghidra dataset review (Phase 1 continuation)

**Scope:** Read-only review of the owner's private Ghidra export for the pinned UE 4.12.0 / CL 2870186 / x86 client, cross-checked against the current FCB-015 dossier.

**Source artifact:** private dataset commit `0cfda289f1da757bb121629be679e61402119df4`. Manifest and GitHub tree reviewed. The repository contains 98,059 function-index rows, 743,767 direct call-edge rows, 472 selected per-function TXT exports, and 28 seed-resolution records. The seed CSV reports 24 FOUND and four NOT_FOUND entries. All 743,767 call-edge records have the exporter's `resolved_function=true` flag; this does not cover virtual dispatch, indirect calls, or reflection.

**Newly clarified object flow:** `FUN_00864400` loads a nested pointer from `[param_1+0x18]+0xb6c` and places it in ECX before calling `FUN_0091f790`. Therefore the receiver whose vtable slot `+0xD0` is invoked is the nested object, not proven to be the outer native-handler receiver. Its concrete class remains unknown. `FUN_0091f790` then performs reflected function lookup and a ProcessEvent-shaped virtual call on that nested receiver.

**Seed-resolution interpretation:** `00962820`, `0120a5a0`, `0120cb20`, and `0120c8a0` are known LAB_ labels (registration callback, ProcessRequest, SetURL, and SetContentAsString respectively), not evidence that corresponding code is absent.

**Limitations preserved:** the complete function index is not a complete decompilation; only 472 functions have selected detailed exports. Direct call edges do not resolve virtual/reflection dispatch. The MCP-operation-to-specific-HTTP-request edge, BaseServiceMcp host source, concrete `+0xD0) receiver class, inbound MCP parser, auth/profile startup sequence, exact-build redirect test, and final gameplay/server feasibility decision remain open.

**Next procedure:** a read-only targeted Ghidra script is prepared to bulk-export the second-hop function callers, service-string references, HTTP accessor/factory callers, and known LAB_ listing contexts. It has been syntax-checked against Java stubs, but has not yet been executed against the user's live Ghidra 12.2 installation. No runtime or redirect test was performed during this review.


---

### 2027-01-01 — FCB-017: Identity/profile bootstrap deep-dive export

**Type:** Static-analysis export / verification  
**Status:** Export successful; private-repository upload and semantic review pending  
**Goal:** Export selected identity, backend-version, FortMcp, McpProfile, and catalog function bodies plus cross-reference contexts from the pinned main-root client.  
**Client/build identity:** Main-root Fortnite OT6.5 client, UE 4.12.0 / CL 2870186 / x86; Ghidra language `x86:LE:32:default`.  
**Tools and versions:** Ghidra 12.2; Amazon Corretto OpenJDK 25.0.5.1; `OT65_Phase1_DeepDiveExport.java`.  
**Export folder label:** `phase1-deepdive-20270101-223348`.

**Scope**
- 15 function targets covering MCP request/object helpers, FortMcp/profile bootstrap candidates, global UObject/context access, identity request payload, BaseServiceMcp/QueryBackendVersion, QueryGameBackendVersion, McpProfileSys initialization, and profile-availability checks.
- 19 reflected/string reference targets covering MCP client/dedicated URLs, reflected MCP name components, OnlineIdentity CreateAccount/Login/RefreshAuth/VerifyAuth and related identity operations, BaseServiceMcp and game backend-version operations, and OnlineCatalogService categories/offers/currencies/items.

**Procedure**

The owner ran the read-only Ghidra script against the existing imported target program. The precise console command was not included in the supplied run output, so no exact command line is reconstructed here. Ghidra reported completion and the output folder label above.

**Results**
- 15 function targets requested; 15 decompilation successes; zero failures/timeouts; zero targets without a defined function.
- 19 reference targets requested; all 19 had cross-references.
- 42 reference-context rows exported.
- Ghidra reported that no program modifications were made.
- The console confirms the export operation completed; it does not prove semantic conclusions about the selected functions.
- The local output folder was not available to this session's filesystem and did not appear in the private GitHub repository tree during verification. The private repo was still at `a88afd85a37add2bfebb5803754d6faa0b3aa04f`, whose root contained the earlier targeted export but not `phase1-deepdive-20270101-223348`. No upload is claimed.
- No SHA-256 hashes or file sizes are recorded because the generated files were not accessible for hashing.

**Interpretation:** This is a successful, scoped static-analysis export run. It makes the listed candidate functions and reference contexts available for subsequent review once the output folder is committed to the private repository. It does not establish authentication request order, the first unauthenticated bootstrap call, minimum profile/catalog response requirements, FortMcp/McpProfile initialization sequence, MCP base-host selection, or the direct MCP-to-HTTP send edge.

**Unresolved questions / next step:** Upload the exact export folder to the private analysis repository, verify the GitHub tree and commit, then review the 15 decompilations and 42 contexts. Add a dated FCB-017 continuation with behavior-level findings only after inspecting the raw output. No runtime, redirect, or external-service test was performed.

**Related files:** [FCB-017 dossier](Phase1-Identity-Profile-Deep-Dive-FCB-017.md); [private raw analysis repository](https://github.com/Dea4KM/Fortnite-OT65-Ghidra-Analysis).

### 2027-01-02 — FCB-017: Private export upload verification and semantic review

**Type:** Artifact verification / Static-analysis review  
**Status:** Upload verified; selected semantic review completed; Phase 1 remains active  
**Goal:** Verify archival of the 2027-01-01 focused Ghidra export and record source-supported identity, backend-version, profile-update, and profile-side MCP routing findings.  
**Client/build identity:** Main-root Fortnite OT6.5 client, UE 4.12.0 / CL 2870186 / x86; language `x86:LE:32:default`.  
**Tools and versions:** Ghidra 12.2; Amazon Corretto OpenJDK 25.0.5.1; `OT65_Phase1_DeepDiveExport.java`; Git client used by the owner; GitHub repository commit/tree verification.  
**Local verification time:** 2027-01-02, approximately 01:16 EET (Tallinn).

**Procedure**

The owner committed the staged `phase1-deepdive-20270101-223348` export in the private analysis clone and pushed `main` to `origin`. The owner compared the local `HEAD` SHA with the remote `refs/heads/main` SHA and supplied the command output. The public project review then fetched the private GitHub commit and inspected the changed-file listing, summary, both indexes, selected decompilations, and corresponding reference contexts.

Reproducible verification commands (run from PowerShell; replace the placeholder with the local staging clone path):
```powershell
git -C <staging-clone> diff --cached --check
git -C <staging-clone> commit -m "Add Phase 1 deep-dive Ghidra export"
git -C <staging-clone> push origin main
$local = (git -C <staging-clone> rev-parse HEAD).Trim()
$remote = ((git -C <staging-clone> ls-remote origin refs/heads/main) -split '\s+')[0]
$local -eq $remote
git -C <staging-clone> status -sb
```

**Results — upload and integrity**
- Private repository: [`Dea4KM/Fortnite-OT65-Ghidra-Analysis`](https://github.com/Dea4KM/Fortnite-OT65-Ghidra-Analysis).
- Verified commit: [`753f9e83717a0fe8f21eb5d6f444824a607255ab`](https://github.com/Dea4KM/Fortnite-OT65-Ghidra-Analysis/commit/753f9e83717a0fe8f21eb5d6f444824a607255ab), message `Add Phase 1 deep-dive Ghidra export`.
- The owner's local and remote branch SHA values matched exactly; the supplied status was `## main...origin/main`.
- The GitHub commit lists 60 added files and 7,473 insertions: 15 function decompilations, 42 reference-context files, two CSV indexes, and `SUMMARY.txt`.
- The export summary reports 15/15 function decompilations successful, 19/19 reference targets with xrefs, 42 context rows, and no Ghidra program modifications.
- Raw function exports remain in the private repository. No game executable, PAK, DLL, Ghidra database, save, credential, token, or personal absolute path was added to the public repository.

**Results — selected semantic findings**
- `FUN_01e1df90` constructs form-encoded identity payloads for password, internal/external-auth, authorization-code, exchange-code, and refresh-token grant types; it appends `includePerms=true`. These branches do not reveal which grant is selected on startup.
- Reference contexts confirm code references to `OnlineIdentity.CreateAccount`, `OnlineIdentity.Login`, `OnlineIdentity.RefreshAuth`, and `OnlineIdentity.VerifyAuth`. The xrefs do not establish request ordering or the complete authentication state machine.
- `FUN_01e2bdb0` is the `BaseServiceMcp.QueryBackendVersion` request path. It prepares a callback and an `application/json` request with a `Content-Type` header; its diagnostic describes the request as an application-client request. `FUN_020397d0` is the completion handler and logs backend branch, build, and changelist data. `FUN_021bc870` is a distinct reflected `QueryGameBackendVersion` path.
- `FUN_01ed8970` processes full profile data containing `version`, `wipeNumber`, `stats`, `attributes`, and `items`. `FUN_01edaf20` processes incremental profile changes: `itemAdded`, `itemRemoved`, `itemAttrChanged`, `statModified`, and `itemQuantityChanged`. These are client-side profile-state handlers; this evidence does not establish durable disk persistence.
- `FUN_007a69a0` corresponds to `UMyTownManager::InitializeManagerForProfile` and waits for McpProfile availability using callback/delegate handles. This is a profile-availability dependency, not proof of the profile-fetch request.
- Profile-side `FUN_01ed6770` conditionally prepares either `McpDedicatedServerCommandUrl` or `McpClientCommandUrl`, based on a flag read from an object at offset `+0x3C`, then calls `FUN_01ed6530`. The flag's meaning and runtime route semantics are unknown.
- Profile-side `FUN_01edf970` prepares `McpClientCommandUrl`, resolves a reflected function, and invokes a receiver's virtual slot `+0xD0`. This is another reflected-dispatch path, but it does not identify the concrete receiver or prove a connection to HTTP transport.
- `FUN_00da4200` was initially labeled as a global UObject/context accessor by the export plan. The decompilation instead validates and resolves a weak UObject reference against the global object array. The semantic description is refined to **weak UObject-reference resolver**.

**Interpretation**

The export now provides concrete evidence for identity grant-body formats, backend-version request/completion handling, full and incremental profile update processing, a profile-availability dependency, and a profile-side client-versus-dedicated MCP URL selection branch. This narrows the research questions but does not produce a verified startup sequence or working local backend contract.

**Unresolved questions / next step**
- Determine clean-start ordering and triggers for identity, backend-version, profile, catalog, and session operations; identify the first unauthenticated bootstrap call and required response fields.
- Resolve the concrete receiver class and implementation for virtual slot `+0xD0`, then trace the reflected operation through HTTP construction to WinINet transport.
- Identify the source of runtime client/dedicated MCP base URL values.
- Determine whether and how the profile update handlers feed durable local storage.
- Validate a redirect on the exact CL2870186 build using a disposable client copy and a local-only HTTP logger. No retired production endpoint should be contacted.

**Related commits and files:** [Private raw export commit](https://github.com/Dea4KM/Fortnite-OT65-Ghidra-Analysis/commit/753f9e83717a0fe8f21eb5d6f444824a607255ab); [FCB-017 dossier](Phase1-Identity-Profile-Deep-Dive-FCB-017.md); [project overview](../README.md).


---

### 2027-01-02 — FCB-018: Profile query triggers and HTTP consumer call-graph triage

**Type:** Read-only static-analysis review / call-graph triage  
**Status:** Completed from existing export; Phase 1 remains active  
**Goal:** Identify concrete profile-query triggers and determine whether the exported direct-call graph connects profile helpers directly to the generic HTTP subsystem.  
**Client/build identity:** Main-root UE 4.12.0 / CL 2870186 / x86.  
**Source material:** Private Ghidra repository; bulk dataset introduced at commit `0cfda289f1da757bb121629be679e61402119df4`; current verified repository state at commit `753f9e83717a0fe8f21eb5d6f444824a607255ab`.  
**Scope:** All 17 call-edge CSV parts (743,767 direct-call rows), all three function-index parts (98,059 function rows), and already-exported decompilations for the profile-world, profile-query, profile-completion, and reflected-dispatch functions described in the FCB-018 dossier.

**Procedure**
- Fetched all 17 call-edge parts and filtered caller/callee relationships for the profile query helpers, HTTP subsystem accessor, and related identity functions.
- Cross-checked function addresses and sizes against the exported function index.
- Reviewed the existing decompilations for FUN_007c20b0, FUN_007c2600, FUN_01ed6770, FUN_01ed6530, FUN_01edcc70, FUN_01edf970, and the available related profile functions.
- This was a repository-based review of already-exported material. No new local Ghidra script execution or program modification is claimed.

**Results**
- FUN_007c2600 identifies the ProfileWorld::BindToPlayerController path and calls FUN_01ed6770 at 0x007c26a1 while handling inventory/profile-world binding or reinitialization.
- FUN_007c20b0 identifies UFortMcpProfileWorld::BatchUpdateInventory_Completed. Its revision_outdated branch calls FUN_01ed6770 at 0x007c2358, establishing a second profile-query trigger associated with outdated inventory state.
- FUN_01ed6770 selects McpClientCommandUrl or McpDedicatedServerCommandUrl based on a byte read at the object reached through this+0xA4, offset +0x3C, then calls FUN_01ed6530. The selector byte's semantic meaning and runtime route choice remain unknown.
- FUN_01ed6530 tracks in-flight profile activity at +0xBC, has an overlapping-query path, and checks an MCP-related pointer at +0xA0. Its missing-MCP diagnostic is “Unable to query profile due to no Mcp”. When the MCP pointer is present, it enters callback/task helper paths, including FUN_01f2be40; the concrete request operation is not resolved.
- FUN_01edcc70 contains OnQueryProfileComplete success/failure diagnostics with HTTP status and error-code information, decrements profile-query activity state, and notifies callbacks/delegates.
- FUN_01ed5f70 has direct calls to FUN_01edf970 and FUN_01ed6770 (twice). FUN_01edf970 prepares McpClientCommandUrl and performs reflected lookup plus virtual +0xD0 dispatch; its name globals and concrete receiver class remain unresolved.
- FUN_01eda0d0 reads profileRevision, profileChangesBaseRevision, and profileChanges, processes fullProfileUpdate/incremental change paths, and also calls FUN_01ed6770.
- The reviewed profile helper group has no direct static call edge to FUN_01205580, the generic HTTP subsystem accessor, in the exported call graph. This does not exclude virtual calls, function pointers, delegate/task execution, or reflection.
- Identity/auth functions form a separate direct HTTP-subsystem consumer cluster. Their presence does not establish the profile query's transport edge or startup order.

**Interpretation and limitations**
Two concrete profile-query triggers are now documented: player-controller/profile-world binding and an outdated-inventory revision recovery path. The query helper's in-flight guard, MCP-object availability check, URL-key selector, and completion callback are also characterized. These findings do not establish which request runs first on a clean start, the effective MCP base URL, a concrete profile-request-to-WinINet path, or durable persistence.

No game process was launched; no configuration, PAK, executable, or client file was modified; and no external service was contacted.

**Next targeted inspection**
Export FUN_01ed5f70 and FUN_008651c0 with Listing/register context; FUN_01f2be40 and FUN_01f2c450; FUN_00565c00; and the initializer/references for DAT_0327794c/DAT_03277950. Resolve the profile reflected receiver's class/vtable +0xD0 and trace the selected URL key to its exact CL2870186 config/default source. Avoid another broad function/call-edge export.

**Related file:** [FCB-018 dossier](Phase1-Profile-Query-Triggers-FCB-018.md).


### 2027-01-02 — FCB-018 continuation: existing MCP wrapper and reflected dispatch branch

**Type:** Existing-export review / call-graph refinement  
**Status:** Completed from committed private exports; Phase 1 remains active  
**Scope:** Reused the private Ghidra repository's already-exported functions and direct-call index; no new local Ghidra execution.  

**New observations**
- `FUN_008651E0` checks the nested pointer at `[this+0x18]+0xb6c`, creates an MCP callback wrapper with `FUN_00562D60(..., FUN_008636C0)`, prepares `McpClientCommandUrl`, then calls `FUN_009702C0`.
- `FUN_009702C0` prepares `McpClientCommandUrl`, copies operation data, resolves a reflected function keyed by `DAT_0318B30C` / `DAT_0318B310`, and invokes the receiver's virtual slot `+0xD0`. This is consistent with the prior ProcessEvent-shaped dispatch path.
- Call-edge rows associate `FUN_008651E0` with caller `FUN_00A44760`; the corresponding registered action name is not present in the available detailed exports.
- Nearby wrappers include `FUN_00865140` (caller `FUN_00A44720`, delegates to the profile URL selector), `FUN_008651C0` (caller `FUN_00A44740`, calls `FUN_01ED5F70`, body export unavailable), and `FUN_00865D10` (dedicated-server URL, `Cheat Consume Items` label, reflected helper `FUN_00924710`).
- `FUN_00924710` resolves reflected name storage `DAT_0318A6F4` / `DAT_0318A6F8` and invokes virtual slot `+0xD0`; exact reflected function name for the `FUN_00865D10` wrapper is not yet decoded.

**Interpretation boundary**
These are concrete Fortnite-side URL-key preparation and reflected-operation dispatch paths. They do not prove a direct HTTP-subsystem accessor call or an actual WinINet send. The profile-to-HTTP edge and effective base URL remain unknown.

**Next narrowed export**
Full function bodies and Listing context for `FUN_01ED5F70`, `FUN_008651C0`, `FUN_01F2BE40`, `FUN_01F2C450), and `FUN_00565C00); name-initializer/xref context for `DAT_0318B30C` / `DAT_0318B310` and `DAT_0327794C` / `DAT_03277950`; plus the handler-name mapping for callers `FUN_00A44720), `FUN_00A44740), and `FUN_00A44760` in the FortCheatManager registration callback.

No game process was launched, no client configuration was modified, and no external service was contacted.


### 2027-01-02 — FCB-018 continuation: focused dispatch-resolution export prepared

**Type:** Existing-export analysis / read-only Ghidra helper preparation  
**Status:** Existing-export analysis complete; new script committed but not yet run  

**Scope:** Reviewed the private bulk call-edge index, existing target-function exports, FCB-015 registration findings, and the 120-instruction `LAB_00962820` context fragment.

**Additional verified call edges**
- `FUN_00A44720` → `FUN_00865140` at `0x00A44734`; the latter calls the known profile URL-key selector `FUN_01ED6770`.
- `FUN_00A44740` → `FUN_008651C0` at `0x00A44754`; the latter calls `FUN_01ED5F70`, whose body is not present in the detailed export.
- `FUN_00A44760` calls `FUN_00DB0930`, `FUN_00DB0950`, `FUN_008651E0`, and `FUN_00C9CAD0`. The first two helpers also appear in the already reviewed `FUN_00A44130` wrapper; their value semantics remain unassigned.

**Repository work**
- Added read-only Ghidra script `ghidra_scripts/OT65_FCB018_DispatchResolve.java` to the private Ghidra-analysis repository.
- Script scope: missing MCP dispatch/helper functions, direct references to candidate handler addresses `00A44720/40/60`, reflected-name globals `0318B30C/10`, `0327794C/50`, `0318A6F4/8`, nearby instruction context, and source-function exports.
- Verified private repository main HEAD: `71f4811c56ad443b3f211a52cc0078741d803317`.
- Verified script blob SHA: `08e24b72354890b079b54fe6e4959bbc3830e725`.
- Updated [FCB-018 dossier](Phase1-Profile-Query-Triggers-FCB-018.md) with the call-edge refinement and exact next export scope.

**Verification limits**
- The script was fetched back from GitHub and its committed path/content hash were verified. It has not been run in Ghidra 12.2, so script execution/compilation is not claimed.
- No game process was launched; no executable, PAK, configuration, or program database was modified; no external service was contacted.
- No raw decompilation dataset was copied to the public project repository.

**Next step**
Run the focused script once in the existing Ghidra program, select an output folder, and upload the generated folder to the private Ghidra-analysis repository. The output will be reviewed and cross-referenced; no manual reverse-engineering interpretation is required from the user.
