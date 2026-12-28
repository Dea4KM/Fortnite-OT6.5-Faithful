# FCB-014 — Static-Analysis Tool Inventory

**Record ID:** FCB-014  
**Operation:** Read-only inventory of installed disassembler and PE inspection tools  
**Status:** Tool and procedure prepared; local execution pending  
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

## 5. Decision after execution

- If Ghidra, IDA, Rizin/radare2, Binary Ninja, or RetDec is available, verify the tool's version and x86 PE import support, then plan the targeted offline analysis.
- LLVM/GNU objdump or Microsoft tools can help inspect headers, imports, and disassembly, but may be less convenient for cross-references and decompilation.
- If no suitable tool is present, decide whether to install Ghidra or use another available static-analysis environment. Do not install anything automatically.
- The next static pass should target only the references and consumers for McpClientCommandUrl, McpDedicatedServerCommandUrl, FortMcpConfig.cpp, and OnlineIdentity.QuerySSODomains. Keep MCP REST, SSO/auth, XMPP, analytics, and purchase-flow services distinct.
- Do not contact retired production endpoints or start the local backend before the address-resolution evidence is understood.

## 6. Related records

- FCB-013 dossier: docs/MCP-Client-Service-Contract-FCB-013.md
- FCB-013 complete report: reports/Fortnite-MCP-Service-Contract-FCB-013-20261228-200013.md
- FCB-014 inventory tool: tools/Test-StaticAnalysisTools-FCB014.ps1
- Scan/build chronology: docs/Scan-and-Build-Log.md
