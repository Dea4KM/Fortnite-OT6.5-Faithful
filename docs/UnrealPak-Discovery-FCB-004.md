# UnrealPak Discovery — FCB-004

**Record ID:** FCB-004  
**Operation:** UnrealPak discovery and command-line startup probe  
**Scan timestamp:** 2026-12-28T00:02:09.0709903+02:00  
**Status:** Completed; two tools located, no PAK compatibility test performed  
**Evidence:** [Generated discovery report](../reports/Fortnite-UnrealPak-Discovery-20261228-000209.md)

## 1. Scope

The committed scanner searched two common existing roots:
- Epic Games installation folder
- Unreal Projects folder

It did not perform a full-disk search. No PAK file was opened, listed, extracted, hashed, or modified during FCB-004.

Environment:
- Windows PowerShell 5.1.26100.10248
- 2 existing search roots
- 2 UnrealPak candidates found
- No recursive search warning groups recorded

## 2. Candidate tools

### Candidate 1 — UE 4.12 toolchain

Relative path under the Epic Games root:

`UE_4.12/Engine/Binaries/Win64/UnrealPak.exe`

| Property | Value |
|---|---|
| Size | 6,216,640 bytes |
| PE architecture | x64 |
| Associated Engine version | **4.12.5** |
| Changelist | **3039270** |
| Branch | `++UE4+Release-4.12` |
| Build.version SHA-256 | `F35D6F09F53678C9D0BF12C998A8578835A2EF7FEEE002CDE72F0976E3F70E84` |
| File/product version | Not reported |

This is the closest installed tool candidate for the target UE 4.12.0 / CL 2870186 client, but it is not an exact engine changelist/branch match. Compatibility must be tested against the actual game PAK.

### Candidate 2 — UE 4.14 toolchain

Relative path under the Epic Games root:

`UE_4.14/Engine/Binaries/Win64/UnrealPak.exe`

| Property | Value |
|---|---|
| Size | 6,272,448 bytes |
| PE architecture | x64 |
| Associated Engine version | 4.14.3 |
| Changelist | 3249277 |
| Branch | `++UE4+Release-4.14` |
| Build.version SHA-256 | `DB5183EC1A6B7A518A5F411E8A6B129D9AC3DAF5D405F4E675A96ECF654634CA` |
| File/product version | Not reported |

This is a less closely matched candidate for the main UE4.12 target. It is not to be used first.

## 3. Correct interpretation of the help probe

The scanner invoked each executable with `-Help`. Both processes:
- Started and completed.
- Returned exit code 1.
- Printed:
  - `LogPakFile:Display: Added 0 entries to add to pak file.`
  - `LogPakFile:Error: No files specified to add to pak file.`

**Correction:** This output is not command-line help and is not a successful help test. The `-Help` argument was not recognized as a standalone help mode by these builds; the process fell through to a no-input/create-related code path and returned an error.

What is confirmed is limited to the fact that both executable files can be started as processes on this system and emit UnrealPak log output. PAK functionality remains untested.

## 4. Next technical decision

Use Candidate 1, UE 4.12.5 / CL 3039270, for a read-only `-List` test against the main root game PAK only.

The listing command form is:

```powershell
& $unrealPak $mainPak -List
```

This command syntax is documented in Unreal Engine community examples, including the Epic Developer Community usage output and examples. See:
- [Epic Developer Community — UnrealPak usage](https://forums.unrealengine.com/t/how-to-use-unrealpak-exe-to-build-pak/403533/2)
- [Epic Developer Community — listing PAK entries](https://forums.unrealengine.com/t/trying-to-build-a-standalone-mod-dlc-pak-file/427413/6)

A successful process start or help-like output alone is not proof of package compatibility. The PAK listing result must be inspected for a mount point, asset entries, and any index/footer errors.

## 5. Limits

FCB-004 did not test:
- Whether UE 4.12.5 UnrealPak can read the CL2870186 Fortnite PAK.
- Whether the PAK index is encrypted.
- Whether the package is corrupted or truncated.
- Whether an exact Fortnite-custom UnrealPak binary exists elsewhere.
- Whether the nested CL3240987 PAK can be read by either candidate.

## 6. Related records

- [FCB-001 baseline](Client-Baseline-2026-12-27.md)
- [FCB-002 module audit](Client-Module-Audit-FCB-002.md)
- [FCB-003 build-layer audit](Client-Build-Layer-Audit-FCB-003.md)
- [FCB-004 generated discovery report](../reports/Fortnite-UnrealPak-Discovery-20261228-000209.md)
- [FCB-005 read-only PAK listing tool](../tools/List-FortnitePak.ps1)


## Tool revision — usage probe corrected

After reviewing the FCB-004 output, the discovery tool was revised. The original scan passed `-Help`, which produced the recorded no-files-to-add error. The revised `tools/Find-UnrealPak.ps1` invokes UnrealPak with no arguments when displaying usage, matching the documented CLI behavior. The original FCB-004 report remains unchanged as the historical record; this source correction does not change its results and has not been re-run as a new scan.

The next substantive operation remains FCB-005: test the actual `<PakFile> -List` command against the main CL2870186 PAK.


## FCB-005 follow-up

FCB-005 has now tested the UE 4.12.5 / CL3039270 candidate against the main UE4.12.0 / CL2870186 game PAK. UnrealPak listed 42,280 entries and emitted its final file-count summary, including 47 INI entries. The process exited with code 1; the reason remains unexplained, so this is recorded as successful index enumeration with a nonzero-exit anomaly, not a clean process pass or full payload validation.

The PAK index also exposed FortniteGame/FortniteGame.uproject, OnlineGameplayFramework.uplugin, and Social.uplugin, all absent from the loose filesystem inventory because they are packaged. See the [FCB-005 dossier](PAK-Listing-FCB-005.md) and its archived [summary](../reports/Fortnite-PAK-Listing-20261228-010925.md) / [raw output](../reports/Fortnite-PAK-Listing-20261228-010925-full-output.txt).

The next operation is FCB-006: capture the exact UE4.12.5 UnrealPak usage using the revised no-argument probe in tools/Find-UnrealPak.ps1, then confirm whether selective path filtering is supported before extracting any entries.


## FCB-006 follow-up — exact extraction syntax

The FCB-006 no-argument probe captured the installed UE4.12.5 / CL3039270 tool's own usage output. It documents UnrealPak <PakFilename> -Extract <ExtractDir> and does not list -Filter=<filename> or another entry-selection option. The UE4.14.3 candidate printed the same extraction syntax and remains unsuitable as the primary tool for the main UE4.12 target.

The no-argument process exit code 1 is expected for this usage probe because no PAK filename is supplied; this is separate from the FCB-005 PAK-list result, whose exit code 1 remains unexplained despite a complete listing.

Do not run a full extraction or guess a filter flag. The next step is FCB-007: evaluate a byte-preserving reader that supports individual entry paths and the actual PAK format/version. See the [FCB-006 dossier](UnrealPak-Usage-FCB-006.md) and [captured usage report](../reports/Fortnite-UnrealPak-Discovery-20261228-014543.md).
