# PowerShell Tools Catalogue

These scripts are repository utilities for repeatable inventory and offline inspection. Read the corresponding FCB dossier before running a script. A script being present does not mean it has been run successfully; execution status belongs in the relevant dossier and [Scan and Build Log](../docs/Scan-and-Build-Log.md).

## Client inventory

| Script | Record | Purpose |
|---|---|---|
| [Scan-ClientBaseline.ps1](Scan-ClientBaseline.ps1) | FCB-001 | First-pass client build, executable, PAK, config, and launcher inventory |
| [Scan-ClientModules.ps1](Scan-ClientModules.ps1) | FCB-002 | Recursive native-binary and Unreal descriptor inventory |
| [Scan-ClientBuildLayers.ps1](Scan-ClientBuildLayers.ps1) | FCB-003 | Compare build descriptors, executable architecture, PAKs, and INI paths |
| [Scan-FortniteServerBinaries-FCB011.ps1](Scan-FortniteServerBinaries-FCB011.ps1) | FCB-011 | Bounded server-binary and identifier scan |
| [Scan-AllMainRootBinaries-FCB012.ps1](Scan-AllMainRootBinaries-FCB012.ps1) | FCB-012 | Full main-root PE inventory and embedded identifier scan |

## PAK tools

| Script | Record | Purpose |
|---|---|---|
| [Find-UnrealPak.ps1](Find-UnrealPak.ps1) | FCB-004/006 | Find UnrealPak candidates and capture CLI usage |
| [List-FortnitePak.ps1](List-FortnitePak.ps1) | FCB-005 | Read-only PAK listing |
| [Test-FortnitePakReader.ps1](Test-FortnitePakReader.ps1) | FCB-007 | PAK reader compatibility and footer/index verification |
| [Extract-FortnitePakFile.ps1](Extract-FortnitePakFile.ps1) | FCB-008 | Guarded, narrowly scoped PAK entry extraction |
| [Extract-FortniteDependencies-FCB009.ps1](Extract-FortniteDependencies-FCB009.ps1) | FCB-009 | Allow-listed config, descriptor, and dedicated-map extraction |

## Configuration, service, and analysis-tool inventory

| Script | Record | Purpose |
|---|---|---|
| [Inspect-FortniteConfig-FCB010.ps1](Inspect-FortniteConfig-FCB010.ps1) | FCB-010 | Filtered inspection of extracted INI and project/plugin descriptors |
| [Inspect-MCPClientServiceContract-FCB013.ps1](Inspect-MCPClientServiceContract-FCB013.ps1) | FCB-013 | Read-only scan of client strings and service-contract clues |
| [Test-StaticAnalysisTools-FCB014.ps1](Test-StaticAnalysisTools-FCB014.ps1) | FCB-014 | Bounded inventory of static-analysis tools and Java installations |

## Safe-use rules

- Inspect the script and its matching dossier before execution.
- Supply paths from the current machine; do not assume paths from an older workbench still exist.
- Do not point extraction tools at the original client directory as an output destination.
- Do not run broad/full extraction when the dossier specifies exact allow-listed entries.
- Preserve output reports and record the command, tool version, timestamp, result, errors, and hashes where appropriate.
- Use the process-scope execution-policy workaround only when required; do not change the machine-wide PowerShell policy for this project.
- Do not commit client binaries, PAKs, DLLs, cooked assets, Ghidra databases, saves, tokens, or personal absolute paths.

The project currently contains inventory/inspection/extraction helpers only. There is no local backend or gameplay server implementation in this directory.
