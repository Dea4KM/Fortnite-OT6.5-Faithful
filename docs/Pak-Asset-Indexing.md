# Indexing the internal PAK contents

The repository's build-index.csv describes files on disk. It cannot show the Unreal assets inside the PAK archives. This workflow creates a separate inventory of internal entries in both Fortnite archives.

## Archives included

The script targets both paths separately so their state is recorded. The root archive is the primary game-content archive. The `.lysEB/Install` path is retained as an installation-staging comparison target; it may not be a standard readable PAK archive.

1. Root build: **FortniteGame/Content/Paks/FortniteGame-WindowsClient.pak**
2. Installer branch: **.lysEB/Install/FortniteGame/Content/Paks/FortniteGame-WindowsClient.pak**

The `.lysEB` path is intentionally included for provenance and diagnostics. Do not remove it from the reference, but do not assume the staged PAK can be parsed as a normal Unreal PAK. See [PAK diagnostics](Pak-Diagnostics.md).

## Required tool

Use UnrealPak.exe from a trusted Unreal Engine installation. The build metadata identifies two different engine versions: UE 4.12 for the root archive and UE 4.14 for the `.lysEB/Install` archive.

The indexer now reads Epic Games Launcher's install manifest at `%ProgramData%\Epic\UnrealEngineLauncher\LauncherInstalled.dat` to discover where each version was installed. It then looks for `Engine\Binaries\Win64\UnrealPak.exe` under each install location, with a fallback search inside that engine's install directory. You do not need to assume that the engines are installed under C:.

If automatic discovery fails, pass the actual paths using `-RootUnrealPakPath` and `-LysebUnrealPakPath`. The older engine versions may provide a generic UnrealPak; if it cannot read the Fortnite-specific archive, the raw logs will show the error and a compatible Fortnite-branch tool may be required.

The command used is:

~~~powershell
& "C:\Path\To\UnrealPak.exe" "C:\Path\To\FortniteGame-WindowsClient.pak" -List
~~~

UnrealPak's -List mode lists entries without extracting the archive. See [Epic's command-line reference](https://dev.epicgames.com/documentation/en-us/unreal-engine/unreal-engine-commandline-arguments-reference) and [Epic Developer Community's UnrealPak usage example](https://forums.unrealengine.com/t/how-to-use-unrealpak-exe-to-build-pak/403533).

## Run the indexer

Clone or pull this repository on the same Windows machine that has the extracted OT 6.5 build. Open PowerShell in the repository folder.

Your extracted build root is `C:\Fortnite OT6.5 Faithful`; the folders `.lysEB`, `Engine`, and `FortniteGame` are directly inside it.

### Install the engine tools

In Epic Games Launcher:

1. Open **Unreal Engine → Library**.
2. Beside **Engine Versions**, click **+**.
3. Open the version dropdown and choose **4.12.x**. Install it.
4. Click **+** again and install **4.14.x**.
5. Let the Launcher finish installing both versions.

Epic's [installation guide](https://dev.epicgames.com/documentation/en-us/unreal-engine/install-unreal-engine) describes adding older Engine versions from the Library version dropdown. UnrealPak is an engine utility normally located under `Engine/Binaries/Win64` inside the engine installation.

The indexer uses your confirmed engine directories directly; it does not require the missing Launcher manifest.

### Run the indexer

Clone or pull this repository on the same Windows machine as the build. Open PowerShell in the repository folder and run:

~~~powershell
Set-ExecutionPolicy -Scope Process Bypass

.\tools\Index-FortnitePaks.ps1 -KeepRawLogs
~~~

The script defaults to your known build root and the two default UnrealPak paths above. It uses UE 4.12 for the root PAK and UE 4.14 for the `.lysEB/Install` PAK.

If automatic discovery fails, you can still specify both tool paths explicitly:

~~~powershell
.\tools\Index-FortnitePaks.ps1 `
  -RootUnrealPakPath "C:\actual\UE_4.12\Engine\Binaries\Win64\UnrealPak.exe" `
  -LysebUnrealPakPath "C:\actual\UE_4.14\Engine\Binaries\Win64\UnrealPak.exe" `
  -KeepRawLogs
~~~

To test both PAKs with one executable instead, pass `-UnrealPakPath`, but the recommended first attempt is to use the matching minor-version tools.

## Generated files

| Output | Purpose |
|---|---|
| pak-index/fortnite-pak-assets.csv | Local generated combined index of internal paths from both PAKs. Includes source PAK, mount point, internal path, filename, extension, offset, size, compressed size (when printed), and SHA-1 (when printed). |
| pak-index/README.md | Per-archive status, entry counts, mount points, and notes. |
| pak-index/logs/ | Raw tool output for failed/unparsed archives, or for all archives when -KeepRawLogs is used. |

The CSV preserves root and lyseb-install as separate sources so paths and assets can be compared without mixing the archives.

## Failure cases

- **Archive missing:** check the -BuildRoot path and confirm the exact PAK path exists. The script reports each archive independently.
- **UnrealPak cannot read the PAK:** try a compatible UnrealPak build. A tool from an unrelated engine version may not support the archive format.
- **Encrypted archive / key required:** use only an authorized key configuration available to you for this build. The script does not bypass encryption or extract data.
- **Zero parsed entries:** inspect pak-index/logs/. Raw output is kept automatically if the command returned no parseable entries or failed.
- **Some sizes or hashes are blank:** the listing format may not print those fields. The internal path is still retained when the path line is recognized.

## Commit the generated index

After both archives show OK in pak-index/README.md and the CSV contains entries for both sources:

~~~powershell
git add pak-index/
git commit -m "Add Fortnite OT 6.5 internal PAK asset index"
git push
~~~

Do not upload the PAK files themselves. Only commit the generated listing and summary.


## Troubleshooting: find the actual engine install paths

Run this in PowerShell to read Epic Games Launcher's install manifest:

~~~powershell
$engineRoots = @(
    "C:\Users\Dea4KM\Epic Games\UE_4.12",
    "C:\Users\Dea4KM\Epic Games\UE_4.14"
)

foreach ($root in $engineRoots) {
    Write-Host "`nSearching: $root"
    Get-ChildItem -LiteralPath $root -Filter "UnrealPak.exe" -File -Recurse -ErrorAction SilentlyContinue |
        Select-Object -ExpandProperty FullName
}
~~~

Then check whether UnrealPak exists under each reported engine location:

~~~powershell
$pakTools = @(
    "C:\Users\Dea4KM\Epic Games\UE_4.12\Engine\Binaries\Win64\UnrealPak.exe",
    "C:\Users\Dea4KM\Epic Games\UE_4.14\Engine\Binaries\Win64\UnrealPak.exe"
)

foreach ($pak in $pakTools) {
    [PSCustomObject]@{
        UnrealPak = $pak
        Exists = Test-Path -LiteralPath $pak
    }
}
~~~

Do not guess a drive letter. Use the actual `InstallLocation` reported by the manifest.


The confirmed install roots were also added as direct search locations in the indexer.

## Current committed index

The currently uploaded [`fortnite-pak-assets.csv`](../fortnite-pak-assets.csv) is stored at the repository root and contains the verified root PAK listing (42,280 entries). It does not contain entries from `.lysEB/Install`; that archive remains unreadable by the stock UE 4.12 and UE 4.14 tools tested so far. The script's local output is still written under `pak-index/` by default; do not overwrite the committed root CSV until a new listing has been verified.
