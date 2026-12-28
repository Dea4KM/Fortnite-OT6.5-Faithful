# PAK Reader Evaluation — FCB-007

**Record ID:** FCB-007  
**Operation:** Evaluate a read-only, path-selective Unreal PAK reader for the main UE4.12 target  
**Status:** repak info/list passed on the target PAK; footer-check script correction required before index SHA-1 verification  
**Target:** Main root UE 4.12.0 / CL 2870186 only  
**No extraction performed in this research step.**

## 1. Candidate

Project: [trumank/repak](https://github.com/trumank/repak)  
Release: [v0.2.3](https://github.com/trumank/repak/releases/tag/v0.2.3)  
CLI binary: repak_cli x86_64 Windows MSVC ZIP

Official release asset:
https://github.com/trumank/repak/releases/download/v0.2.3/repak_cli-x86_64-pc-windows-msvc.zip

Release-published SHA-256:
6720d602144d75df477a99d5bedb6ea780997546afc335901d4937cafeaa73fa

This checksum is the digest published in GitHub's release asset metadata. Verify the downloaded ZIP against it before extraction.

## 2. Compatibility evidence

The repak project documents:
- PAK version 3 read support for UE4.3 through UE4.15.
- Compression and encrypted-data reading support. The Windows CLI release enables Oodle by default, but first use of Oodle decompression may fetch a separate Oodle DLL; this is not needed for the metadata-only test.
- Read-only metadata/listing capability.
- A CLI unpack command with repeatable --include file/directory glob filters.
- A CLI get command that reads one file to standard output.

Source references:
- [repak README and compatibility table](https://github.com/trumank/repak/blob/master/README.md)
- [CLI implementation: include filters and safe output path checks](https://github.com/trumank/repak/blob/master/repak_cli/src/main.rs)
- [CLI build features: Oodle enabled by default](https://github.com/trumank/repak/blob/master/repak_cli/Cargo.toml)
- [Oodle loader: on-demand download and SHA-256 verification](https://github.com/trumank/repak/blob/master/oodle_loader/src/lib.rs)
- [Reader implementation: lazy payload access by path](https://github.com/trumank/repak/blob/master/repak/src/pak.rs)
- [PAK version/footer definitions](https://github.com/trumank/repak/blob/master/repak/src/lib.rs)

UE4.12 falls inside the documented UE4.3–4.15 range for PAK version 3. This is a compatibility indication, not yet proof that this specific Fortnite archive uses version 3 or uses only supported compression methods. The actual archive metadata must be read locally.

The Windows release is x86_64, appropriate for the x64 Windows environment evidenced by the installed UE4.12.5 x64 UnrealPak tool. Its CLI build enables the Oodle feature by default. The Oodle loader source indicates that an Oodle DLL may be downloaded on first Oodle decompression and written alongside repak.exe after a hard-coded SHA-256 check. The FCB-007 info/list operations do not decompress payloads and should not invoke this loader. Before an Oodle-based extraction, record and explicitly account for this runtime dependency; do not allow an unrecorded DLL download.

## 3. FCB-007 execution result — 2026-12-28 02:52:32 +02:00

The owner ran the test against the main CL2870186 PAK. Archived outputs:
- [FCB-007 summary](../reports/Fortnite-PAK-Reader-Test-20261228-025232.md)
- [Full 42,280-entry listing](../reports/Fortnite-PAK-Reader-Test-20261228-025232-full-list.txt)

Verified by repak:
- repak_cli 0.2.3, executable size 4,541,952 bytes, SHA-256 `FCD538E5994B9BB833622D425AE346F4E0692F02D4B0025114A559F9B6286022`.
- Target PAK size: 13,434,345,568 bytes.
- PAK format V3; mount point `../../../`; encrypted index false; used compression methods `None`.
- 42,280 file entries reported and 42,280 paths listed; both info and list exited 0.
- Required paths found include DedicatedServerEngine.ini, DefaultEngine.ini, DefaultGame.ini, DefaultGameUserSettings.ini, DefaultInput.ini, DefaultScalability.ini, DefaultDeviceProfiles.ini, FortniteGame.uproject, OnlineGameplayFramework.uplugin and Social.uplugin.

The independent footer inspection did **not** complete: PowerShell 5.1 selected an Int32 overload for `[Math]::Min(256, $fileLength)` and could not convert the 13,434,345,568-byte file length. This is a test-script bug, not a PAK failure. The footer/index SHA-1 is therefore still unverified. The script has been corrected to choose 256 directly for files at least 256 bytes long; rerun the corrected script to complete the footer/index check.

The earlier UnrealPak listing independently reports `FortniteGame/Config/DedicatedServerEngine.ini` at 317 bytes. Its presence and size are confirmed in the earlier full listing. The repak list confirms its path but does not independently report payload size.

## 4. Read-only test tool

Added tools/Test-FortnitePakReader.ps1. It:
1. Opens the target PAK with read sharing only.
2. Searches the last 256 bytes for the Unreal PAK magic.
3. When the legacy 44-byte v1–v3 footer is present exactly at end-of-file, records version, index offset/size, and compares the SHA-1 of the index bytes with the footer's stored SHA-1. The check is bounded to a 256 MiB index-read safety limit.
4. Runs repak --version, repak info, and repak list using the PAK mount point reported by repak info.
5. Records parsed version, mount point, encrypted-index flag, used compression methods, entry count, target path matches, executable SHA-256, full listing output SHA-256, and command exit codes.
6. Writes a Markdown report plus a full path listing to Documents/Fortnite-Research-Reports.

No PAK data payload is extracted or decompressed. Because the test only executes version/info/list operations, it should not call the Oodle loader or trigger its DLL download. The original PAK is not modified. The footer/index SHA-1 result is only an index check, not a complete archive or payload integrity verification.

## 5. Install and verify repak v0.2.3

Run in Windows PowerShell 5.1:

~~~powershell
$zip = Join-Path $env:USERPROFILE 'Downloads\repak_cli-x86_64-pc-windows-msvc.zip'
$url = 'https://github.com/trumank/repak/releases/download/v0.2.3/repak_cli-x86_64-pc-windows-msvc.zip'
$expected = '6720d602144d75df477a99d5bedb6ea780997546afc335901d4937cafeaa73fa'

Invoke-WebRequest -Uri $url -OutFile $zip
$actual = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant()
if ($actual -ne $expected) { throw "repak ZIP SHA-256 mismatch: $actual" }

$destination = Join-Path $env:USERPROFILE 'Tools\repak-0.2.3'
New-Item -ItemType Directory -Path $destination -Force | Out-Null
Expand-Archive -LiteralPath $zip -DestinationPath $destination -Force

$repak = Get-ChildItem -LiteralPath $destination -Filter 'repak.exe' -File -Recurse |
    Select-Object -First 1 -ExpandProperty FullName
if (!$repak) { throw 'repak.exe was not found inside the verified release ZIP.' }
& $repak --version
~~~

The expected ZIP digest is pinned above. Do not run a binary if the hash check fails.

## 6. Run the corrected FCB-007 footer verification

Download tools/Test-FortnitePakReader.ps1 to Downloads, then run the following complete block in one PowerShell window. It re-discovers repak.exe instead of relying on a variable from an earlier PowerShell session:

~~~powershell
$ErrorActionPreference = 'Stop'

$toolRoot = Join-Path $env:USERPROFILE 'Tools\repak-0.2.3'
$repakItem = Get-ChildItem -LiteralPath $toolRoot -Filter 'repak.exe' -File -Recurse |
    Select-Object -First 1

if (!$repakItem) {
    throw "repak.exe was not found under $toolRoot. Complete the verified ZIP installation step first."
}

$repak = $repakItem.FullName
& $repak --version
if ($LASTEXITCODE -ne 0) {
    throw 'repak --version failed.'
}

$script = Join-Path $env:USERPROFILE 'Downloads\Test-FortnitePakReader.ps1'
$scriptUrl = 'https://raw.githubusercontent.com/Dea4KM/Fortnite-OT6.5-Faithful/main/tools/Test-FortnitePakReader.ps1'
Invoke-WebRequest -Uri $scriptUrl -OutFile $script

$clientRoot = 'C:\Fortnite OT6.5 Faithful\Fortnite (2252016-3240987)'
$pak = Join-Path $clientRoot 'FortniteGame\Content\Paks\FortniteGame-WindowsClient.pak'

if (!(Test-Path -LiteralPath $pak)) {
    throw "Main CL2870186 PAK not found: $pak"
}

& $script -RepakPath $repak -PakPath $pak -ClientRoot $clientRoot
~~~

The script performs metadata and listing operations only. Upload both generated files — the Markdown summary and -full-list.txt — to the GitHub reports/ folder. Do not upload the PAK itself or any extracted game payloads.

### Invocation correction

An earlier invocation used a `$repak` variable that was assigned in a separate PowerShell block/session. When that variable was empty, PowerShell reported a missing argument for `-RepakPath` before the test script body ran. This was an argument-binding issue, not a PAK-reader failure. The complete command above now re-discovers `repak.exe`, checks its version and passes the full path in the same session. No PAK read occurred during the failed invocation.

## 7. Pass criteria and next decision

Proceed to a one-file extraction test only after the corrected footer check confirms a matching index SHA-1, and if:
- repak info returns exit code 0 and reports a supported version, expected mount point, and understandable compression/encryption state.
- repak list returns exit code 0 and its listed entry count/path inventory is consistent with the earlier UnrealPak listing.
- The required non-empty INI and descriptor paths are present.
- If the footer is version 1–3, the script's index SHA-1 check matches. If it reports another footer format, stop and evaluate the reason rather than assuming failure.

If the reader identifies an unsupported compression method, do not attempt extraction. Evaluate an appropriate decoder or matching UnrealPak build. If the used method is Oodle, note that first decompression may download a separately hashed DLL next to repak.exe; treat that as a separate external dependency and do not proceed without explicitly accounting for it. If the index is encrypted or the reader requests a key, do not guess or source unknown keys; record the result.

Next operation after a successful footer/index verification: FCB-008, extract only FortniteGame/Config/DedicatedServerEngine.ini (317 bytes in the UnrealPak listing) into a separate workbench, then verify its output size and SHA-256. Do not run a broad unpack, do not overwrite the client, and do not alter the original PAK.

**FCB-008 integration:** The committed [FCB-008 extraction tool](../tools/Extract-FortnitePakFile.ps1) now repeats the footer/index SHA-1 check as a fail-closed precondition immediately before extraction. It also checks the exact main PAK filename and size, PAK metadata, output isolation, and one-file scope. Therefore, the owner can run FCB-008 directly; a separate rerun of the FCB-007 listing script is not required first. The original FCB-007 report remains unchanged as the historical record of the initial footer-probe script defect. A successful FCB-008 report will provide the corrected footer/index verification evidence.

## 8. Related records

- [FCB-005 PAK listing dossier](PAK-Listing-FCB-005.md)
- [FCB-006 UnrealPak usage dossier](UnrealPak-Usage-FCB-006.md)
- [Generated FCB-005 PAK list](../reports/Fortnite-PAK-Listing-20261228-010925-full-output.txt)
- [FCB-006 usage report](../reports/Fortnite-UnrealPak-Discovery-20261228-014543.md)
- [Chronological scan/build log](Scan-and-Build-Log.md)
