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

### 2026-12-27 — Fresh client baseline scanner prepared

**Type:** Tool preparation (not a client scan)  
**Status:** Successful  
**Goal:** Prepare a repeatable, read-only first-pass inventory for a fresh client copy.  
**Client/build identity:** Unknown; must be discovered from the fresh copy.  
**Scope:** The supplied client root only; expected engine/game binary roots, build metadata, PAK directory, config directories, and launcher batch files.  
**Tools and versions:** Windows PowerShell; exact version will be captured by the scan report.

**Procedure**

Run the committed script with the root directory of the fresh client:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\\Scan-ClientBaseline.ps1" -ClientRoot "D:\\Path\\To\\FreshClient"
```

**Results**
- Added `tools/Scan-ClientBaseline.ps1`.
- The script records the build descriptor, executable metadata, module/target manifests, PAK names and sizes, INI locations, and root/binary launcher batch files.
- It hashes only the small `Engine/Build/Build.version` file in this first pass.
- It does not hash large PAKs or executables, extract content, change game files, alter launch configuration, or contact network services.
- No fresh client has been scanned yet; no technical client findings are claimed in this entry.

**Interpretation:** This is the first evidence-collection instrument. Its output will establish the actual baseline instead of relying on prior client copies.

**Unresolved questions / next step:** Obtain the fresh client root and run the scanner. Review the report, separate observations from hypotheses, and add verified findings in a new dated entry.

**Related commit or files:** `tools/Scan-ClientBaseline.ps1`

