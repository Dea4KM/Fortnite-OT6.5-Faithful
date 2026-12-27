# Indexing the internal PAK contents

The repository's build-index.csv describes files on disk. It cannot show the Unreal assets inside the PAK archives. This workflow creates a separate inventory of internal entries in both Fortnite archives.

## Archives included

The script always targets both indexed archives:

1. Root build: **FortniteGame/Content/Paks/FortniteGame-WindowsClient.pak**
2. Installer branch: **.lysEB/Install/FortniteGame/Content/Paks/FortniteGame-WindowsClient.pak**

The .lysEB archive is intentionally included. Do not remove it from this process.

## Required tool

Use UnrealPak.exe from a trusted Unreal Engine installation. The build metadata identifies two different engine versions, so the indexer defaults to separate tools:

- Root archive: Unreal Engine 4.12, expected default path `C:\Program Files\Epic Games\UE_4.12\Engine\Binaries\Win64\UnrealPak.exe`.
- `.lysEB/Install` archive: Unreal Engine 4.14, expected default path `C:\Program Files\Epic Games\UE_4.14\Engine\Binaries\Win64\UnrealPak.exe`.

The default paths assume the standard Epic Games Launcher install location. If you install Unreal Engine elsewhere, pass the actual executable paths using `-RootUnrealPakPath` and `-LysebUnrealPakPath`. The older engine versions may provide a generic UnrealPak; if it cannot read the Fortnite-specific archive, the raw logs will show the error and a matching Fortnite-branch tool may be required.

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
5. The default UnrealPak locations are:
   - `C:\Program Files\Epic Games\UE_4.12\Engine\Binaries\Win64\UnrealPak.exe`
   - `C:\Program Files\Epic Games\UE_4.14\Engine\Binaries\Win64\UnrealPak.exe`

Epic's [installation guide](https://dev.epicgames.com/documentation/en-us/unreal-engine/install-unreal-engine) describes adding older Engine versions from the Library version dropdown. UnrealPak is an engine utility built from the Unreal Engine source under `Engine/Source/Programs/UnrealPak`.

If the Launcher uses a different install directory, find the actual UnrealPak.exe for each installed version and use those paths in the command below.

### Run the indexer

Clone or pull this repository on the same Windows machine as the build. Open PowerShell in the repository folder and run:

~~~powershell
Set-ExecutionPolicy -Scope Process Bypass

.\tools\Index-FortnitePaks.ps1 -KeepRawLogs
~~~

The script defaults to your known build root and the two default UnrealPak paths above. It uses UE 4.12 for the root PAK and UE 4.14 for the `.lysEB/Install` PAK.

If your engine install path differs, specify both tools:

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
| pak-index/fortnite-pak-assets.csv | Combined index of internal paths from both PAKs. Includes source PAK, mount point, internal path, filename, extension, offset, size, compressed size (when printed), and SHA-1 (when printed). |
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
