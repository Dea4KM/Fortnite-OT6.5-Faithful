# FCB-014 — Static-Analysis Tool Inventory

**Record ID:** FCB-014  
**Operation:** Read-only inventory of installed disassembler and PE inspection tools  
**Status:** First local inventory completed; no disassembler or Java command was identified in the checked paths. Ghidra 12.2 and a supported 64-bit JDK 25 have been verified as the next install pair.  
**Target:** Main root UE 4.12.0 / CL 2870186; 32-bit x86 shipping client  
**Purpose:** Establish whether an existing Ghidra, Rizin/radare2, IDA, Binary Ninja, RetDec, LLVM, GNU binutils, or Microsoft PE inspection tool is available before attempting static analysis of MCP URL-resolution code.

## 1. Evidence carried forward

FCB-013 scanned the hash-pinned shipping client and emitted all 346 matching printable string candidates. It did not identify a Fortnite MCP REST hostname. Relevant symbols/source-path markers include McpClientCommandUrl, McpDedicatedServerCommandUrl, FortMcpConfig.cpp, and OnlineIdentity.QuerySSODomains.

The target executable is an x86 PE, despite the Win64 filename. FCB-014 must identify an analysis tool that accepts 32-bit Windows PE files.

## 2. Scope

The committed tool tools/Test-StaticAnalysisTools-FCB014.ps1:

- Checks a fixed list of command names on PATH with Get-Command -CommandType Application.
- Checks immediate child directory names (one level only) under Program Files, Program Files (x86), LocalAppData Programs, User Tools, C:\Tools, C:\Ghidra, and optional user-supplied additional roots.
- Checks a fixed list of known executable/launcher filenames in those candidate folders.
- Reads file version metadata only; it does not execute a discovered tool to request its version.
- Writes a timestamped Markdown report under Documents\Fortnite-Research-Reports.
- Replaces user-profile path prefixes with %USERPROFILE% in the report.

No recursive drive or folder scan is performed.

## 3. Safety boundaries

- No Fortnite executable, DLL, PAK, cooked asset, configuration, save, or log is opened.
- No discovered disassembler or other executable is launched.
- No network request, registry query, package-manager query, install, PATH mutation, or system configuration change is performed.
- No credentials, account/session tokens, process command lines, environment-variable values, or local save data are collected.
- The script only writes its own report file to the selected report directory.
- If the tool is installed in a custom folder (for example an extracted folder under Downloads), pass that folder as -AdditionalSearchRoot. Only its immediate child directories and known candidate filenames are checked.

## 4. Run procedure

Run in Windows PowerShell 5.1:

    $ErrorActionPreference = 'Stop'
    $script = Join-Path $env:USERPROFILE 'Downloads\Test-StaticAnalysisTools-FCB014.ps1'
    $url = 'https://raw.githubusercontent.com/Dea4KM/Fortnite-OT6.5-Faithful/main/tools/Test-StaticAnalysisTools-FCB014.ps1'
    Invoke-WebRequest -Uri $url -OutFile $script
    Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
    & $script

If Ghidra or another tool was extracted under Downloads, include that folder in the bounded search:

    & $script -AdditionalSearchRoot (Join-Path $env:USERPROFILE 'Downloads')

The report is saved under Documents\Fortnite-Research-Reports with a name beginning Fortnite-Static-Analysis-Tool-Inventory-FCB-014-. Upload only the reviewed Markdown report to the repository's reports/ directory.

## 5. Executed inventory result — 2026-12-28

**Run:** 2026-12-28T20:46:09.5535660+02:00; Windows PowerShell 5.1.26100.10248.  
**Status:** Successful bounded inventory; no matching tools found in checked locations.  
**Report:** [FCB-014 inventory report](../reports/Fortnite-Static-Analysis-Tool-Inventory-FCB-014-20261228-204609.md); Git blob SHA `d6a26ee154ee38d8e4daf1e3df3977db55d1b055`.

### Scope actually checked

- PATH command checks included Ghidra, Rizin/radare2, IDA, Binary Ninja, RetDec, LLVM, GNU binutils, Microsoft PE tools, and `java`.
- Existing immediate child directories were checked under Program Files, Program Files (x86), User Tools, and Downloads (Downloads was explicitly supplied as an additional root).
- No recursive scan, registry query, package-manager query, or executable launch was performed.

### Result

- No matching command or candidate executable was found in the checked locations.
- `java` was not found as an application command on PATH.
- This does not prove that no tool exists elsewhere; only the declared locations and bounded filename patterns were checked.
- The report's profile-root paths are represented as `%USERPROFILE%`.

### Selected analysis environment

The official Ghidra release page currently identifies **Ghidra 12.2** as the latest release. Its prebuilt archive is:

- File: `ghidra_12.2_PUBLIC_20261016.zip`
- Size: 569,712,708 bytes
- Official release: https://github.com/NationalSecurityAgency/ghidra/releases/tag/Ghidra_12.2_build
- Direct download: https://github.com/NationalSecurityAgency/ghidra/releases/download/Ghidra_12.2_build/ghidra_12.2_PUBLIC_20261016.zip
- Published SHA-256: `2c2cd776db3c1f6a097ba418922378ac3649cadd5e844a6f5f088ae628a7be67`

Ghidra 12.2 requires **JDK 25 64-bit**. The official Amazon Corretto 25 release currently listed is **25.0.5.1.2** for Windows x64:

- MSI: https://corretto.aws/downloads/resources/25.0.5.1.2/amazon-corretto-25.0.5.1.2-windows-x64.msi
- Published SHA-256: `ded32dedfc8a2e3d15017700e29ecb08edb29b3a852c82ee3d6443dc9c354b61`
- Official Windows installation guide: https://docs.aws.amazon.com/corretto/latest/corretto-25-ug/windows-install.html

These are install recommendations, not installed or verified on the user's PC. Verify each downloaded artifact's SHA-256 before running/extracting it. Install the JDK MSI using its normal installer, extract Ghidra to a new directory (do not merge it into an existing installation), then launch `ghidraRun.bat`. The client under study is a 32-bit x86 PE; Ghidra is the selected static-analysis framework, not a component to copy into the game directory.

## 6. Decision after execution

- If Ghidra, IDA, Rizin/radare2, Binary Ninja, or RetDec is available, verify the tool's version and x86 PE import support, then plan the targeted offline analysis.
- LLVM/GNU objdump or Microsoft tools can help inspect headers, imports, and disassembly, but may be less convenient for cross-references and decompilation.
- If no suitable tool is present, decide whether to install Ghidra or use another available static-analysis environment. Do not install anything automatically.
- The next static pass should target only the references and consumers for McpClientCommandUrl, McpDedicatedServerCommandUrl, FortMcpConfig.cpp, and OnlineIdentity.QuerySSODomains. Keep MCP REST, SSO/auth, XMPP, analytics, and purchase-flow services distinct.
- Do not contact retired production endpoints or start the local backend before the address-resolution evidence is understood.

## 7. Related records

- FCB-013 dossier: docs/MCP-Client-Service-Contract-FCB-013.md
- FCB-013 complete report: reports/Fortnite-MCP-Service-Contract-FCB-013-20261228-200013.md
- FCB-014 inventory tool: tools/Test-StaticAnalysisTools-FCB014.ps1
- Scan/build chronology: docs/Scan-and-Build-Log.md


## 8. Owner installation and Ghidra import verification — 2026-12-29

The earlier inventory result remains accurate for the locations and time it checked. In a later owner-operated session:
- Amazon Corretto JDK 25.0.5.1.2 was installed; `java -version` reported OpenJDK 25.0.5.1 / Corretto 25.0.5.1.2.
- Ghidra 12.2 was extracted and launched.
- The pinned main-root client was imported as PE x86, little-endian, 32-bit; the Ghidra metadata SHA-256 matched FCB-013.
- The first Auto Analysis attempt exhausted the Java heap. A later Ghidra launch used a 15 GB GUI heap on a machine reporting 31.8 GB RAM. A subsequent analysis summary showed a missing-PDB warning; no matching PDB was supplied.
- This later installation and import work is not part of the original bounded inventory script. The owner-provided static-analysis observations are documented separately in [FCB-015](Ghidra-MCP-Call-Path-Analysis-FCB-015.md).

No game files were modified, no network requests were made, and no proprietary files or Ghidra project database were committed.
