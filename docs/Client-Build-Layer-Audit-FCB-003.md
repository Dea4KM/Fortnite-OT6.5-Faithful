# Client Build-Layer Audit — FCB-003

**Record ID:** FCB-003  
**Operation:** Recursive build descriptor, executable, content-container, and INI inventory  
**Scan timestamp:** 2026-12-27T23:35:18.3052470+02:00  
**Status:** Completed; two separate engine/client layers established  
**Evidence:** [Generated FCB-003 report](../reports/Fortnite-Client-Build-Layers-20261227-233518.md)

## 1. Scope and provenance

The scan recursively searched the supplied client root. It read and SHA-256 hashed every discovered `Build.version`, inventoried selected Fortnite client/launcher/server/UnrealPak executables, listed PAK/IoStore containers and every INI path, and did not launch or modify any game binary.

Environment:
- Windows PowerShell 5.1.26100.10248
- No external services contacted
- No client files modified
- Large content containers and executables were not hashed

The generated report is archived unchanged in `reports/`. It records the client-root folder label and relative paths, not the user's full local path.

## 2. Two distinct build descriptors

### Main root

Path: `Engine/Build/Build.version`

| Field | Value |
|---|---|
| Engine | UE 4.12.0 |
| Changelist | **2870186** |
| Branch | `++Fortnite+Release-Live` |
| IsLicenseeVersion | 0 |
| Descriptor size | 154 bytes |
| SHA-256 | `3AB3B0FBED28F9E28587605B6DE43DBC8B9D7EE791AFA1A22C6EAB837AB88B3C` |

### Nested installation

Path: `.lysEB/Install/Engine/Build/Build.version`

| Field | Value |
|---|---|
| Engine | UE 4.14.0 |
| Changelist | **3240987** |
| CompatibleChangelist | 0 |
| Branch | `++Fortnite+Release-Live` |
| IsLicenseeVersion | 0 |
| Descriptor size | 197 bytes |
| SHA-256 | `1DD23C8B628577012610C5E74E56FDA530C97379DB01D1B2A469597293DC2D1C` |

**Confirmed resolution:** The main root and nested `.lysEB/Install` are separate engine/build layers. The folder suffix ends in `3240987`, which matches the nested descriptor. The leading value `2252016` is not the main root descriptor's changelist and remains unexplained. Do not assign a build identity based on the folder name.

## 3. Client executable comparison

| Relative path | Bytes | PE architecture |
|---|---:|---|
| `FortniteGame/Binaries/Win32/FortniteClient-Win64-Shipping.exe` | 50,140,608 | x86 |
| `.lysEB/Install/FortniteGame/Binaries/Win64/FortniteClient-Win64-Shipping.exe` | 70,151,104 | x64 |

Both trees also contain a FortniteLauncher.exe of 147,968 bytes, PE x86, file/product version 1.0.0.0.

**Important:** The main executable's filename contains `Win64`, but its PE machine is x86. Use the PE header, not the name, when identifying architecture.

The scan did not launch either client and does not establish which binary a distribution-level launcher or external shortcut selects.

## 4. Game content containers

The scan found exactly two Fortnite game-content PAK files:

| Relative path | Bytes | Last modified UTC |
|---|---:|---|
| `FortniteGame/Content/Paks/FortniteGame-WindowsClient.pak` | 13,434,345,568 | 2026-12-27T20:32:34.5977115Z |
| `.lysEB/Install/FortniteGame/Content/Paks/FortniteGame-WindowsClient.pak` | 864,813,522 | 2026-12-27T20:31:19.6252176Z |

The scan also listed many Chromium Embedded Framework resource PAKs beneath each Engine CEF Resources directory (such as `cef.pak`, `devtools_resources.pak`, and locale PAKs). Those are not additional Fortnite game-content PAKs.

No `.utoc` or `.ucas` files were reported.

Neither game PAK was hashed, opened, validated, or extracted in FCB-003. The presence and size of each file do not establish that the package is complete or compatible with its corresponding executable.

## 5. INI file paths

The scan found four INI files, all under CrashReportClient program configuration:

| Relative path | Bytes |
|---|---:|
| `.lysEB/Install/Engine/Programs/CrashReportClient/Config/DefaultEngine.ini` | 285 |
| `.lysEB/Install/Engine/Programs/CrashReportClient/Config/NotForLicensees/DefaultEngine.ini` | 403 |
| `Engine/Programs/CrashReportClient/Config/DefaultEngine.ini` | 264 |
| `Engine/Programs/CrashReportClient/Config/NotForLicensees/DefaultEngine.ini` | 478 |

**Finding:** No game-level `FortniteGame/Config` INI directory was identified in the recursive path inventory. The four discovered files configure CrashReportClient; their presence does not provide the game's packaged runtime configuration.

The most relevant game configuration may be packaged inside the Fortnite game PAK. That remains to be inspected.

## 6. Server and UnrealPak executable inventory

The selected executable inventory includes the two client binaries and two launchers. It found no filename matching the scanner's FortniteServer or UnrealPak patterns anywhere under the supplied client root.

This result does **not** establish that UnrealPak is not installed elsewhere on the PC. It only means no matching UnrealPak executable was found within this client folder.

Combined with FCB-002, no separately named dedicated-server executable has been identified in the scanned client tree. This remains a bounded negative finding, not proof that server functionality cannot be reconstructed or is not embedded in another binary.

## 7. Interpretation and target decision

1. The target relevant to the OT6.5 project is the **main root UE 4.12.0 / CL 2870186** layer.
2. The nested `.lysEB/Install` layer is a separate **UE 4.14.0 / CL 3240987** installation with its own x64 client and smaller game PAK.
3. Do not mix the nested client's executable, DLLs, launcher, engine files, or PAK with the main CL2870186 layer.
4. The folder suffix's upper value corresponds to the nested build; the lower value 2252016 remains unexplained.
5. The main game's PAK is large and appears to be the principal asset container, but it has not yet been validated.
6. All four loose INIs are CrashReportClient settings, not Fortnite gameplay configuration.
7. No conclusion about successful launch, online-service compatibility, or playable missions has been established.

## 8. Next investigations

- **FCB-004:** Verify the available UnrealPak tool outside the client folder and test its read-only ability to list the main CL2870186 PAK. Do not extract the entire PAK by default.
- List the main PAK's internal file entries and locate only necessary runtime config files, then selectively extract those files into a separate work area.
- Preserve the original PAK and record the tool version, command, exit code, and output.
- After PAK compatibility is established, inspect the main client's packaged config for service endpoints and net-driver/server configuration.
- Conduct launch and network observations only after a controlled launch plan is documented.

## 9. Related evidence

- [FCB-001 baseline dossier](Client-Baseline-2026-12-27.md)
- [FCB-002 module audit dossier](Client-Module-Audit-FCB-002.md)
- [FCB-003 generated report](../reports/Fortnite-Client-Build-Layers-20261227-233518.md)
- [Scan and Build Log](Scan-and-Build-Log.md)
- [FCB-003 scanner](../tools/Scan-ClientBuildLayers.ps1)
