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

