# Client Baseline Record — 2026-12-27

**Record ID:** FCB-001  
**Operation:** First-pass client baseline inventory  
**Scan timestamp:** 2026-12-27T23:10:18.3009932+02:00  
**Status:** Completed; baseline partially established  
**Evidence type:** User-supplied output from the committed read-only scanner

## Addendum — FCB-003 build-layer clarification

FCB-001 initially identified the root descriptor as UE 4.12.0 / CL 2870186 but could not explain the enclosing folder label. FCB-003 later found a second descriptor at `.lysEB/Install/Engine/Build/Build.version`, identifying that nested layer as UE 4.14.0 / CL 3240987. The upper folder-label value therefore matches the nested descriptor, while the leading value 2252016 remains unexplained. The main target remains the root UE 4.12.0 / CL 2870186 build. See [FCB-003](Client-Build-Layer-Audit-FCB-003.md) for both descriptor hashes and the executable/PAK comparison.


## 1. Scope and provenance

The scan was run against a client folder whose final directory name was `Fortnite (2252016-3240987)`. The user's personal absolute Windows path is intentionally not reproduced here.

The report states:
- PowerShell: `5.1.26100.10248`
- The scan was metadata/configuration-path discovery only.
- No client files were modified.
- Large PAK files were not hashed.

The scan used the repository tool [`tools/Scan-ClientBaseline.ps1`](../tools/Scan-ClientBaseline.ps1). The scanner's purpose and search scope are documented in that script. The submitted report does not include the exact command line used to invoke it, so no exact historical command is claimed here.

### Evidence artifact

- Original report filename: `Fortnite-Client-Baseline-20261227-231018.txt`
- Original size: `1,868 bytes`
- Original SHA-256: `21632736c82bb0d247b462c4b3ea02e16b145462784d6806b9f042e0cfc50158`
- Sanitized GitHub archive: [`reports/Fortnite-Client-Baseline-20261227-231018.txt`](../reports/Fortnite-Client-Baseline-20261227-231018.txt)
- Sanitized archive size: `1,854 bytes`
- Sanitized archive SHA-256: `89e778210b50526a37366f104faf524b195ca6c7c86e8bb7fe253e3161964a30`

The archived report is identical to the supplied evidence except that its absolute local client path has been replaced with a redaction notice. The original source report remains in the conversation; the sanitized copy is the repository's archival record.

## 2. Observations

### 2.1 Root layout

The scanned client root contained these top-level directories:

- `.lysEB`
- `Engine`
- `FortniteGame`

### 2.2 Build descriptor

The file `Engine/Build/Build.version` was found and reported:

| Field | Observed value |
|---|---|
| MajorVersion | 4 |
| MinorVersion | 12 |
| PatchVersion | 0 |
| Changelist | 2870186 |
| IsLicenseeVersion | 0 |
| BranchName | `++Fortnite+Release-Live` |

SHA-256 of `Build.version`:

```text
3AB3B0FBED28F9E28587605B6DE43DBC8B9D7EE791AFA1A22C6EAB837AB88B3C
```

**Verified build descriptor:** Unreal Engine 4.12.0, CL 2870186, branch `++Fortnite+Release-Live`.

**Discrepancy to preserve:** The containing directory is named `Fortnite (2252016-3240987)`, but the descriptor says CL 2870186. The directory label is not sufficient evidence to override the file descriptor. The reason for the label mismatch remains unknown.

### 2.3 Executables found

The scanner found these five executables under the expected Engine and FortniteGame binary roots:

| Relative path | Size (bytes) | Reported file version |
|---|---:|---|
| `Engine/Binaries/ThirdParty/CEF3/Win32/wow_helper.exe` | 67,072 | Not reported |
| `Engine/Binaries/Win32/CrashReportClient.exe` | 11,168,768 | Not reported |
| `Engine/Binaries/Win32/UnrealCEFSubProcess.exe` | 7,363,584 | Not reported |
| `FortniteGame/Binaries/Win32/FortniteClient-Win64-Shipping.exe` | 50,140,608 | Not reported |
| `FortniteGame/Binaries/Win32/FortniteLauncher.exe` | 147,968 | 1.0.0.0 |

The report provides no file version for the main client executable.

**Bounded finding:** No separately named dedicated-server executable appeared among the executables found under the two scanned binary roots. This does not prove that no server implementation exists elsewhere or under a different name.

### 2.4 Module and target manifests

No `.modules` or `.target` files were found under the expected Engine and FortniteGame binary roots.

This is a scoped negative result only. It does not establish that no server code or build metadata exists elsewhere.

### 2.5 PAK inventory

One PAK was found in `FortniteGame/Content/Paks`:

| File | Size (bytes) | Last modified (UTC) |
|---|---:|---|
| `FortniteGame-WindowsClient.pak` | 13,434,345,568 | 2026-12-27T20:32:34.5977115Z |

The PAK was not hashed or opened during this scan. Its contents and compatibility have not yet been verified.

### 2.6 Loose configuration files

No `.ini` files were found under the expected on-disk directories:
- `FortniteGame/Config`
- `Engine/Config`

This does not mean the build has no configuration. Configuration may be packaged inside the PAK, stored in another location, or generated at runtime. That possibility remains untested.

### 2.7 Launcher batch files

No `.bat` files were found at the client root or directly under `FortniteGame/Binaries`, matching the scanner's scope.

The scan did not inventory every shortcut, script, registry entry, or launcher outside those locations.

## 3. Interpretation — clearly separated from observations

1. The build descriptor is the strongest version evidence collected so far: UE 4.12.0 / CL 2870186.
2. The folder suffix `2252016-3240987` conflicts with the descriptor and needs an explanation. It must not be used by itself to identify the running client build.
3. The first-pass inventory exposes a client executable and launcher, but no dedicated-server executable by an obvious separate filename in the searched binary roots.
4. The absence of loose INI files is consistent with the need to inspect packaged configuration, but does not yet prove that configuration is stored in the PAK.
5. Nothing in this scan demonstrates successful launch, successful authentication, backend compatibility, or playable mission support.

## 4. Limitations

This first pass did not:
- Hash the PAK or executables.
- Inspect binary strings, imports, exports, or network activity.
- Extract or list the PAK contents.
- Search the entire client tree for DLLs or arbitrarily named server modules.
- Read runtime logs or launch the game.
- Modify client files or settings.
- Contact external services.

These omissions are deliberate; they define the boundary of this evidence record.

## 5. Next investigations

1. Confirm the directory-label/build-descriptor discrepancy from additional independent metadata, without assuming either value is correct beyond what it directly represents.
2. Query the PAK's listing and extract only selected configuration metadata into a separate work area; do not overwrite or patch the original PAK.
3. Perform a second, explicitly scoped inventory for DLLs and module-related files, recording its search roots and filename filters.
4. After the baseline is stable, conduct a controlled launch test and capture logs before investigating endpoint behavior.
5. Update this record with a dated addendum if any later evidence changes these conclusions.

## 6. Related repository evidence

- Baseline scanner: [`tools/Scan-ClientBaseline.ps1`](../tools/Scan-ClientBaseline.ps1)
- Scan/build log: [`Scan-and-Build-Log.md`](Scan-and-Build-Log.md)
