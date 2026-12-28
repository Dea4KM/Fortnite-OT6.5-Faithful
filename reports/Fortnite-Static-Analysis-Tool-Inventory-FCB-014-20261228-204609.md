# FCB-014 Static-Analysis Tool Inventory

- Timestamp (local, ISO 8601): 2026-12-28T20:46:09.5535660+02:00
- PowerShell: 5.1.26100.10248
- Operation: read-only tool discovery for offline analysis of the verified main-root x86 PE.
- No discovered executable was launched; no game file was opened; no network request was made.

## Search scope

- PATH: checked the command names listed below with Get-Command -CommandType Application.
- Install roots: checked only immediate child directory names under Program Files, Program Files (x86), LocalAppData Programs, User Tools, C:\Tools, C:\Ghidra, and any explicitly supplied AdditionalSearchRoot.
- Candidate executable files: checked only known filenames at the candidate directory root or documented one-level subpaths.
- No recursive directory scan, registry query, package-manager query, installation, PATH change, or version command execution was performed.
- Search root: Program Files | C:\Program Files
- Search root: Program Files (x86) | C:\Program Files (x86)
- Search root: User Tools | %USERPROFILE%\Tools
- Search root: Additional root 1 | %USERPROFILE%\Downloads

## PATH command checks

- ghidraRun, analyzeHeadless, rizin, rz-bin, radare2, rabin2, ida, ida64, idat, idat64, binaryninja, retdec-decompiler, llvm-objdump, llvm-readobj, objdump, dumpbin, java

## Discovered tools

- No matching command or candidate executable was found in the checked locations.

## Interpretation

- No full disassembler was identified in the checked locations. This is not proof that none is installed; custom folders outside the search scope were not scanned.
- The main target is a 32-bit x86 PE. Any selected tool must support 32-bit Windows PE input.

## Safety and next step

- This inventory does not inspect the Fortnite executable or any proprietary game data.
- It does not read registry settings, local saves, logs, credentials, tokens, or process command lines.
- Review the report before uploading it. User-profile path prefixes are replaced with %USERPROFILE%.
- Based on the discovered tool inventory, select a suitable disassembler and prepare a separate hash-pinned FCB-014 static-analysis pass for MCP URL property references.

