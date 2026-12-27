# PAK diagnostics

This page records the observed results from the local OT 6.5 build. It distinguishes verified facts from interpretations.

## Canonical root PAK

Path:

`FortniteGame/Content/Paks/FortniteGame-WindowsClient.pak`

Observed facts:

- File size: **13,434,345,568 bytes**.
- First 16 bytes: `00-00-00-00-00-00-00-00-21-00-00-00-00-00-00-00`.
- Standard Unreal PAK magic `E1-12-6F-5A` is present in the final 64-byte inspection.
- UE 4.12 UnrealPak listed **42,280 files**, ending with its own summary: `42280 files (13426138260 bytes), (13426138260 filtered bytes)`.
- The process returned exit code 1 after listing the entries, but the parser's 42,280 captured paths matched UnrealPak's own 42,280-file summary.
- The generated CSV has been uploaded to the repository root as [`fortnite-pak-assets.csv`](../fortnite-pak-assets.csv) (GitHub-reported size: 9,408,249 bytes).
- The CSV header contains `SourcePak`, `PakRelativePath`, `MountPoint`, `InternalPath`, `Filename`, `Extension`, `Offset`, `SizeBytes`, `CompressedSizeBytes`, and `Sha1`.
- The first and final rows inspected are tagged `SourcePak=root`; the final entries match the end of UnrealPak's listing.

Interpretation: the root package produced a count-verified internal asset-path listing. Keep this CSV even though UnrealPak returned a non-zero exit code. The updated indexer classifies matching tool/parser summary counts as `OK_WITH_WARNING`, rather than treating the listing as incomplete.

## `.lysEB/Install` PAK

Path:

`.lysEB/Install/FortniteGame/Content/Paks/FortniteGame-WindowsClient.pak`

Observed facts:

- File size: **864,813,522 bytes**.
- UE 4.14 UnrealPak exits with code **3**.
- UE 4.12 UnrealPak also exits with code **3**.
- Both report the same footer value: `1673155712d` (hex `0x63BA5480`) instead of the expected Unreal PAK magic.
- The last 64-byte inspection showed `80-54-BA-63` at the location UnrealPak interprets as the leading footer magic.
- A search of the final 256 bytes did not find `E1-12-6F-5A`.
- No internal entries were parsed from this archive.

The standard Unreal PAK footer magic is `0x5A6F12E1` (little-endian bytes `E1 12 6F 5A`). See [Epic's FPakInfo API reference](https://dev.epicgames.com/documentation/en-us/unreal-engine/API/Runtime/PakFile/FPakInfo/PakFile_Magic) and the [Unreal PAK format overview](https://reverseengineering.wiki/index.php/Format%3A_Unreal_Engine_pak_file).

Interpretation: this file is not currently readable as a standard UE 4.12/4.14 PAK. The diagnostics do **not** establish whether it is an incomplete staged copy, a modified container, or another format. Do not alter the file or overwrite it with the root PAK.

## Likely role of `.lysEB`

A community-documented Epic Games Launcher recovery workflow describes the Launcher creating a randomly named `.lysEB` folder while starting an installation. The workflow places an existing Fortnite installation into `.lysEB/Install`, then resumes the Launcher so it can verify and complete the installation. See [CHIP Forum's documented procedure](https://forum.chip.com.tr/forum/fortnite-format-sonrasi-d-surucusunde-yuklu-oldugu_t326513.html), particularly its steps 6–12.

That community example suggests `.lysEB` is a Launcher staging/verification directory, not necessarily a second complete copy of the playable build. It is not an official Epic specification and does not prove the exact origin of this particular folder.

Current inventory also contains:

- `.lysEB/Install/$resumeData` — 64 bytes.
- `.lysEB/PatchData/` — directory present, no files recorded in the current inventory.

Keep all of these paths in the repository index for provenance and possible later investigation.

## Recommended handling

1. Treat the root PAK as the primary source for asset-path work.
2. Preserve the committed [`fortnite-pak-assets.csv`](../fortnite-pak-assets.csv), currently containing the root PAK listing.
3. Keep the `.lysEB` branch in the outer build inventory, but label its PAK as an unreadable staging candidate.
4. Do not modify its footer bytes, rename it as a valid PAK, or replace it with the root PAK.
5. If the staged file's origin needs to be established, compare it with a fresh Epic Launcher staging folder or the original source from which this build was copied. Record hashes and file sizes; do not infer equality from matching filenames.
6. Only claim an asset exists in the root game when the root PAK's internal listing contains its path. Keep source-archive provenance on every indexed entry.
