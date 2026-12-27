# Searching the build index

`build-index.csv` is a list of paths relative to the OT 6.5 build root. It lets us find files by name, extension, parent folder, or size without uploading the 14.5 GiB build to GitHub.

**Important:** Search the entire index, including `.lysEB`. Do not filter that branch out; it may contain files relevant to a change or comparison.

Source: [`build-index.csv`](../build-index.csv)

## PowerShell search examples

Download `build-index.csv` from the repository and put it in the folder where you run these commands.

### Find a filename or partial name

```powershell
$index = Import-Csv .\build-index.csv

$index | Where-Object {
    $_.RelativePath -like '*FortniteClient*'
} | Format-Table Type, RelativePath, Extension, SizeBytes -AutoSize
```

### Find all files with an extension

```powershell
$index | Where-Object {
    $_.Extension -eq '.dll'
} | Select-Object -ExpandProperty RelativePath
```

Change the extension to `.pak`, `.ini`, `.mp4`, or another type.

### Search a specific directory

```powershell
$index | Where-Object {
    $_.RelativePath -like '.lysEB\*'
} | Format-Table Type, RelativePath, Extension, SizeBytes -AutoSize
```

Use `Engine\*` or `FortniteGame\*` to search the other root branches. Do not omit `.lysEB` when looking for duplicates, installer files, binaries, or patch-related material.

### Find the largest files

```powershell
$index |
    Where-Object { $_.Type -eq 'File' } |
    Sort-Object { [long]$_.SizeBytes } -Descending |
    Select-Object -First 30 Type, RelativePath, Extension, SizeBytes
```

### Convert file sizes to GiB

```powershell
$index |
    Where-Object { $_.Type -eq 'File' } |
    ForEach-Object {
        [PSCustomObject]@{
            RelativePath = $_.RelativePath
            GiB = [math]::Round(([double]$_.SizeBytes / 1GB), 3)
        }
    } |
    Sort-Object GiB -Descending |
    Select-Object -First 30
```

## How to record a finding

When a file is used or modified, record:

1. The exact relative path from the build root.
2. Which branch it belongs to: root `Engine`, root `FortniteGame`, or `.lysEB`.
3. The file's purpose, but only after its contents or behaviour have been confirmed.
4. Any comparison result if a corresponding file exists in another branch.

The CSV proves a path and file size existed in the indexed snapshot. It does not prove that two similarly named files are identical, that either copy is loaded at runtime, or what assets are stored inside a PAK.