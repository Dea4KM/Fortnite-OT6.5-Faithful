# Indexing the internal PAK contents

The repository's build-index.csv describes files on disk. It cannot show the Unreal assets inside the PAK archives. This workflow creates a separate inventory of internal entries in both Fortnite archives.

## Archives included

The script always targets both indexed archives:

1. Root build: **FortniteGame/Content/Paks/FortniteGame-WindowsClient.pak**
2. Installer branch: **.lysEB/Install/FortniteGame/Content/Paks/FortniteGame-WindowsClient.pak**

The .lysEB archive is intentionally included. Do not remove it from this process.

## Required tool

Use UnrealPak.exe from a trusted Unreal Engine installation that can read this build's PAK format. The supplied build inventory does not contain UnrealPak.exe, so the tool must be provided separately.

The command used is:

~~~powershell
& "C:\Path\To\UnrealPak.exe" "C:\Path\To\FortniteGame-WindowsClient.pak" -List
~~~

UnrealPak's -List mode lists entries without extracting the archive. See [Epic's command-line reference](https://dev.epicgames.com/documentation/en-us/unreal-engine/unreal-engine-commandline-arguments-reference) and [Epic Developer Community's UnrealPak usage example](https://forums.unrealengine.com/t/how-to-use-unrealpak-exe-to-build-pak/403533).

## Run the indexer

Clone or pull this repository on the same Windows machine that has the extracted OT 6.5 build. Open PowerShell in the repository folder.

Your extracted build root is `C:\Fortnite OT6.5 Faithful`; the three required folders (`.lysEB`, `Engine`, and `FortniteGame`) are directly inside it.

Run this from the cloned repository folder:

~~~powershell
Set-ExecutionPolicy -Scope Process Bypass

.\tools\Index-FortnitePaks.ps1
~~~

The script now defaults to your exact build root. It also looks for `UnrealPak.exe` on PATH. If it is not on PATH, run the script with its actual path:

~~~powershell
.\tools\Index-FortnitePaks.ps1 `
  -UnrealPakPath "C:\Path\To\UnrealPak.exe"
~~~

The script writes its output to this repository's `pak-index/` directory by default.

To retain raw listing output even when indexing succeeds, add -KeepRawLogs:

~~~powershell
.\tools\Index-FortnitePaks.ps1 -KeepRawLogs
~~~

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
