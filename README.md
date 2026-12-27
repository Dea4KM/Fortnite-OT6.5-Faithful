# Fortnite OT 6.5 Faithful

Reference repository for the extracted Fortnite OT 6.5 build. The full game build remains local; this repository stores its file inventory, path documentation, and project notes rather than the 14.5 GiB game payload.

## Build reference

- [Build file inventory](build-index.csv) — CSV of 1,484 files and 111 directories.
- [Build structure](docs/Build-Structure.md) — root layout and the distinction between root folders and `.lysEB/Install`.
- [Asset and file locations](docs/Asset-Locations.md) — known locations for PAKs, executables, DLLs, configuration, media, fonts, and other file groups.
- [Searching the index](docs/Searching-the-Index.md) — PowerShell examples for finding paths and file sizes.

## Important: preserve `.lysEB`

The index includes all three top-level branches: `.lysEB`, `Engine`, and `FortniteGame`. Keep `.lysEB` in future inventories and analysis. Evidence suggests `.lysEB` is an Epic Games Launcher installation-staging directory: a community-documented recovery workflow places existing game files in `.lysEB/Install` and resumes Launcher verification. Treat it as staging/installer evidence rather than a second authoritative game root, but do not delete or exclude it. See [PAK diagnostics](docs/Pak-Diagnostics.md).

## Index snapshot

| Branch | Files | Directories |
|---|---:|---:|
| `.lysEB` | 224 | 43 |
| `Engine` | 1,223 | 58 |
| `FortniteGame` | 37 | 10 |
| **Total** | **1,484** | **111** |

Total indexed file data: **15,572,850,937 bytes** (about **14.50 GiB / 15.57 GB**).

## Internal PAK index

- [How to generate the internal PAK asset index](docs/Pak-Asset-Indexing.md)
- [PAK indexing script](tools/Index-FortnitePaks.ps1)
- [Internal Fortnite asset index](fortnite-pak-assets.csv) — uploaded 42,280-entry listing from the root Fortnite PAK. All current rows are tagged `SourcePak=root`.

The indexer defaults to the local build root `C:\Fortnite OT6.5 Faithful`. Both the root Fortnite PAK and `.lysEB/Install` Fortnite PAK are included in the indexing workflow. Keep both branches in scope.

## Scope and limitations

The CSV records file and directory paths, extensions, and file sizes. It does not list the internal contents of Unreal PAK archives. The root Fortnite PAK has a committed internal asset-path listing: [fortnite-pak-assets.csv](fortnite-pak-assets.csv). The `.lysEB/Install` PAK is not indexed because both stock UE 4.12 and UE 4.14 UnrealPak reject its footer; see [PAK diagnostics](docs/Pak-Diagnostics.md).

This is a reference snapshot. If files are added, removed, or changed in the local build, regenerate `build-index.csv` and update any affected documentation.