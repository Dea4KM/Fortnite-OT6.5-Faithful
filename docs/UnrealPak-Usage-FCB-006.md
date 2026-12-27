# UnrealPak Usage Probe — FCB-006

**Record ID:** FCB-006  
**Operation:** No-argument CLI usage capture for installed UnrealPak candidates  
**Scan timestamp:** 2026-12-28T01:45:43.4719053+02:00  
**Status:** Completed; target UE4.12.5 usage captured; no extraction performed  
**Evidence:** [Generated discovery report](../reports/Fortnite-UnrealPak-Discovery-20261228-014543.md)

## 1. Scope and environment

- PowerShell: 5.1.26100.10248
- Search roots: two existing common roots — Epic Games and Unreal Projects
- Recursive search warnings: none
- PAK files opened: none
- Extraction or client modifications: none

Two UnrealPak candidates were found, matching the prior FCB-004 inventory.

## 2. Target tool — UE4.12.5 / CL3039270

| Property | Value |
|---|---|
| Relative path | UE_4.12/Engine/Binaries/Win64/UnrealPak.exe |
| Size | 6,216,640 bytes |
| PE architecture | x64 |
| Engine version | 4.12.5 |
| Changelist | 3039270 |
| Branch | ++UE4+Release-4.12 |
| Build.version SHA-256 | F35D6F09F53678C9D0BF12C998A8578835A2EF7FEEE002CDE72F0976E3F70E84 |

The tool was launched with no arguments. It returned exit code 1 and emitted a usage listing beginning with:

~~~text
LogPakFile:Error: No pak file name specified. Usage:
LogPakFile:Error:   UnrealPak <PakFilename> -Test
LogPakFile:Error:   UnrealPak <PakFilename> -List
LogPakFile:Error:   UnrealPak <PakFilename> -Extract <ExtractDir>
LogPakFile:Error:   UnrealPak <PakFilename> -Create=<ResponseFile> [Options]
LogPakFile:Error:   UnrealPak <PakFilename> -Dest=<MountPoint>
~~~

The exit code 1 is expected for a no-argument probe: the executable reports that a PAK filename was not provided and prints usage. It is not a PAK parse result.

**Critical finding:** This exact installed UE4.12.5 binary documents only the -Extract <ExtractDir> form. Its usage output does not list -Filter=<filename>, an entry include-list, or a single-file extraction command.

## 3. Secondary candidate — UE4.14.3 / CL3249277

| Property | Value |
|---|---|
| Relative path | UE_4.14/Engine/Binaries/Win64/UnrealPak.exe |
| Size | 6,272,448 bytes |
| PE architecture | x64 |
| Engine version | 4.14.3 |
| Changelist | 3249277 |
| Branch | ++UE4+Release-4.14 |
| Build.version SHA-256 | DB5183EC1A6B7A518A5F411E8A6B129D9AC3DAF5D405F4E675A96ECF654634CA |

This candidate emitted the same usage syntax, including -Extract <ExtractDir> without a documented filter option. It is not selected for the main UE4.12 / CL2870186 target.

## 4. Version-specific interpretation

The actual target tool's own usage output is the controlling evidence for this installed executable. Do not copy extraction flags from later UnrealPak builds.

For comparison:
- An Epic Developer Community usage example from February 2018 lists UnrealPak <PakFilename> -Extract <ExtractDir> without a filter option: https://forums.unrealengine.com/t/how-to-use-unrealpak-exe-to-build-pak/403533
- Later UnrealPak usage references include -Filter=<filename>, for example the Epic Developer Community discussion: https://forums.unrealengine.com/t/inspecting-pak-files/108559

The later syntax is not evidence that the earlier UE4.12.5 binary implements it. FCB-006's captured target usage does not expose it.

## 5. Decision

**Do not run the target PAK with -Extract as the next default operation.** The documented form targets an extraction directory and gives no documented way to limit extraction to the seven relevant INIs and three small descriptors. A full extraction could write a large portion of the 13.4 GB archive, with the final uncompressed size not yet known.

Do not attempt an undocumented -Filter flag against the 13.4 GB project PAK: if the binary ignores it, a full extraction may begin unexpectedly.

## 6. Next step — FCB-007

Evaluate a read-only, byte-preserving PAK reader/extractor that supports individual entry paths and the archive format actually used by this PAK. Before use:
1. Determine the PAK format/version and compression details from a trusted parser or the archive header.
2. Confirm the candidate supports that legacy UE4 PAK format and its compression methods.
3. Run metadata/list-only mode first.
4. Extract one small known INI entry to a dedicated workbench and verify the resulting file path, byte length, and SHA-256.
5. Only after that test passes, extract the required non-empty runtime INIs and project/plugin descriptors.

No extraction was performed in FCB-006. The original PAK must remain unchanged.

## 7. Related records

- [FCB-004 UnrealPak discovery dossier](UnrealPak-Discovery-FCB-004.md)
- [FCB-005 main PAK listing dossier](PAK-Listing-FCB-005.md)
- [FCB-006 generated report](../reports/Fortnite-UnrealPak-Discovery-20261228-014543.md)
- [FCB-005 raw listing](../reports/Fortnite-PAK-Listing-20261228-010925-full-output.txt)
- [UnrealPak discovery tool](../tools/Find-UnrealPak.ps1)
- [Chronological scan/build log](Scan-and-Build-Log.md)
