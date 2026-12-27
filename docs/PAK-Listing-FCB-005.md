# Main Fortnite PAK Listing — FCB-005

**Record ID:** FCB-005  
**Operation:** Read-only UnrealPak listing of the main Fortnite game PAK  
**Scan timestamp:** 2026-12-28T01:09:25.2331823+02:00  
**Status:** Index enumeration completed; process exit code was nonzero and remains unexplained  
**Evidence:** [Generated summary](../reports/Fortnite-PAK-Listing-20261228-010925.md) · [Full raw output](../reports/Fortnite-PAK-Listing-20261228-010925-full-output.txt)

## 1. Scope and environment

Only the main project target was tested: UE 4.12.0 / CL 2870186. The nested UE 4.14.0 / CL 3240987 PAK was not selected.

- PowerShell: 5.1.26100.10248
- Operation: UnrealPak read-only -List
- Timeout configured: 30 minutes
- No extraction, rewrite, patch, PAK hashing, or client-file modification occurred.

The invoked command form was:

~~~text
UnrealPak.exe "<main FortniteGame-WindowsClient.pak>" -List
~~~

## 2. Tool and PAK identity

| Property | Value |
|---|---|
| UnrealPak engine build | UE 4.12.5 |
| UnrealPak changelist | 3039270 |
| UnrealPak branch | ++UE4+Release-4.12 |
| UnrealPak PE architecture | x64 |
| UnrealPak size | 6,216,640 bytes |
| UnrealPak SHA-256 | 0C6D323224CA5661D3D21EBD4CFCBD5863C2CC019B139EEE9D7B4F81C01A70BC |
| PAK target | Main root UE 4.12.0 / CL 2870186 |
| PAK size | 13,434,345,568 bytes |
| PAK SHA-256 | Not calculated |

The UnrealPak tool is close to, but not an exact changelist match for, the target engine build.

## 3. Listing result

| Measure | Result |
|---|---:|
| Process status | Completed |
| Process exit code | **1** |
| Parsed file-entry lines | 42,280 |
| INI entries | 47 |
| Explicit mount-point messages | 0 |
| Raw output size | 6,183,472 bytes |
| Raw output SHA-256 | 86AA98564030996FA18A778BFFA63D4A8A71C9D1E1F8064F8BCD15FD0F1B7B54 |

The raw output ends with UnrealPak's own final summary:

~~~text
LogPakFile:Display: 42280 files (13426138260 bytes), (13426138260 filtered bytes).
~~~

The output therefore contains a complete file listing and final count for 42,280 entries. However, the process returned exit code 1. The reason is not established by the available output and must not be guessed. The raw file contains no --- STDERR --- separator and a strict scan found no Log Error, Warning, or Fatal severity lines. No explicit Mount point: message was emitted. The entry paths themselves are present and readable.

**Interpretation:** The main PAK index was successfully enumerated by this tool. This is not a clean process exit, a payload-integrity test, a decompression test, or a successful game-launch test. Do not call the PAK fully validated.

## 4. Runtime configuration entries

The archive contains 47 .ini entries in total. Selected non-empty FortniteGame runtime candidates include:

| Entry | Offset | Stored size |
|---|---:|---:|
| FortniteGame/Config/DedicatedServerEngine.ini | 102,709,642 | 317 bytes |
| FortniteGame/Config/DefaultEngine.ini | 102,741,988 | 61,636 bytes |
| FortniteGame/Config/DefaultGame.ini | 102,803,677 | 39,644 bytes |
| FortniteGame/Config/DefaultGameUserSettings.ini | 102,843,374 | 328 bytes |
| FortniteGame/Config/DefaultInput.ini | 102,843,755 | 11,710 bytes |
| FortniteGame/Config/Fortnite/AssetMigrations.ini | 102,855,571 | 5,880 bytes |
| FortniteGame/Config/LocGatherConfig.ini | 102,864,614 | 1,574 bytes |

DefaultDeviceProfiles.ini and DefaultScalability.ini are listed with size 0. They should not be prioritized for extraction unless a later dependency check establishes a reason.

Other listed entries include editor and localization INIs. The complete candidate list is preserved in the generated report.

## 5. Project and plugin descriptors discovered inside the PAK

The final entries in the raw listing include:

| Entry | Offset | Stored size |
|---|---:|---:|
| FortniteGame/FortniteGame.uproject | 13,428,374,948 | 3,041 bytes |
| FortniteGame/Plugins/OnlineGameplayFramework/OnlineGameplayFramework.uplugin | 13,428,378,042 | 512 bytes |
| FortniteGame/Plugins/Social/Social.uplugin | 13,428,378,607 | 440 bytes |

FCB-002 found no .uproject or .uplugin files in the loose filesystem tree. FCB-005 shows that these descriptors are present as entries inside the main PAK. This does not contradict the earlier loose-tree result; it extends the inventory to packaged content.

These small descriptors are high-value next extraction targets because they can identify project/plugin metadata without requiring a broad content extraction. Their contents remain unknown until extracted.

## 6. Report-parser correction

The generated FCB-005 summary's “Error/warning messages” section includes asset paths such as icon_error_16x.png, Log_Warning.png, and assets with Warning in their names. The original filter searched for words such as error or warning anywhere in a line, so it misclassified ordinary asset-listing entries as diagnostics.

Review of the raw output found:
- 0 lines matching Unreal log Error, Warning, or Fatal severity prefixes;
- no separate --- STDERR --- section;
- multiple ordinary asset paths containing words such as Error or Warning.

The historical generated summary and raw output are preserved unchanged. The source tool tools/List-FortnitePak.ps1 has been corrected to match log severity prefixes rather than arbitrary path substrings. Its interpretation note now treats complete listing output and process exit code as separate observations.

## 7. Limits and next step

FCB-005 did not:
- extract or decompress any file;
- verify all stored PAK payloads;
- calculate the PAK SHA-256;
- establish why UnrealPak returned exit code 1;
- validate the project's startup configuration or server behavior;
- establish that a dedicated-server implementation is present or functional.

**Next operation — FCB-006:** rerun the revised tools/Find-UnrealPak.ps1 to capture the UE4.12.5 UnrealPak usage text with no arguments. Inspect that exact output for a path-filter option. Only after confirming the syntax should a separate extraction operation target the non-empty runtime INIs and the three project/plugin descriptors listed above. Do not full-extract the PAK and do not use the nested UE4.14 toolchain for the main CL2870186 PAK.

## 8. Related records

- [FCB-001 baseline](Client-Baseline-2026-12-27.md)
- [FCB-002 module audit](Client-Module-Audit-FCB-002.md)
- [FCB-003 build-layer audit](Client-Build-Layer-Audit-FCB-003.md)
- [FCB-004 UnrealPak discovery](UnrealPak-Discovery-FCB-004.md)
- [FCB-005 generated summary](../reports/Fortnite-PAK-Listing-20261228-010925.md)
- [FCB-005 full raw output](../reports/Fortnite-PAK-Listing-20261228-010925-full-output.txt)
- [Read-only PAK listing tool](../tools/List-FortnitePak.ps1)
- [UnrealPak discovery / usage tool](../tools/Find-UnrealPak.ps1)
