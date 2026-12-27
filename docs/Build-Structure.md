# Build structure

This reference is derived from [`build-index.csv`](../build-index.csv). It documents the complete indexed root, including `.lysEB`. It is a path inventory, not a decoded view of files inside PAK archives.

## Inventory snapshot

| Root branch | Files | Directories | File data |
|---|---:|---:|---:|
| `.lysEB` | 224 | 43 | 1,592,985,008 bytes (about 1.48 GiB) |
| `Engine` | 1,223 | 58 | 259,785,266 bytes (about 247.8 MiB) |
| `FortniteGame` | 37 | 10 | 13,720,080,663 bytes (about 12.78 GiB) |
| **Total** | **1,484** | **111** | **15,572,850,937 bytes (about 14.50 GiB / 15.57 GB)** |

The three top-level directories recorded in the index are `.lysEB`, `Engine`, and `FortniteGame`.

## Directory map

```text
<build-root>/
├── .lysEB/
│   ├── Install/
│   │   ├── Engine/
│   │   │   ├── Binaries/
│   │   │   │   ├── ThirdParty/
│   │   │   │   │   ├── CEF3/Win64/Resources/
│   │   │   │   │   ├── Ogg/Win64/VS2015/
│   │   │   │   │   ├── PhysX/.../Win64/VS2015/
│   │   │   │   │   └── Vorbis/Win64/VS2015/
│   │   │   │   └── Win64/
│   │   │   ├── Build/
│   │   │   ├── Content/
│   │   │   │   ├── Internationalization/icudt53l/
│   │   │   │   └── Slate/Fonts/
│   │   │   └── Programs/CrashReportClient/Config/
│   │   └── FortniteGame/
│   │       ├── Binaries/Win64/
│   │       └── Content/
│   │           ├── Movies/VictoryMovies/
│   │           └── Paks/
│   └── PatchData/
│
├── Engine/
│   ├── Binaries/
│   │   ├── ThirdParty/
│   │   │   ├── CEF3/Win32/Resources/
│   │   │   ├── ICU/icu4c-53_1/Win32/ (VS2012, VS2013, VS2015)
│   │   │   ├── Ogg/Win32/VS2013/
│   │   │   ├── PhysX/.../Win32/VS2013/
│   │   │   └── Vorbis/Win32/VS2013/
│   │   └── Win32/
│   ├── Build/
│   ├── Content/
│   │   ├── Internationalization/icudt53l/
│   │   └── Slate/ (Common, Docking, Fonts, Icons, MessageLog, ...)
│   ├── Programs/CrashReportClient/Config/
│   └── Shaders/StandaloneRenderer/ (D3D, OpenGL)
│
└── FortniteGame/
    ├── Binaries/Win32/
    └── Content/
        ├── Legal/
        ├── Movies/ (OnBoarding, POC)
        ├── Paks/
        └── Splash/
```

The tree is abbreviated for readability. The CSV remains the complete indexed file-and-directory list.

## `.lysEB` is retained as installation-staging evidence

`.lysEB` is retained in the inventory and must not be silently excluded from future analysis. A community-documented Epic Games Launcher recovery workflow describes a randomly named `.lysEB` directory being created during a new installation; existing game files are placed in `.lysEB/Install`, then the Launcher resumes and verifies them. This suggests `.lysEB` is an installation-staging area rather than a second authoritative game root. This is community guidance, not an official Epic specification. See [the documented workflow](https://forum.chip.com.tr/forum/fortnite-format-sonrasi-d-surucusunde-yuklu-oldugu_t326513.html).

The current index records these paths beneath it:

- `.lysEB/Install/Engine/` — an Engine tree with Win64 binaries, third-party dependencies, build metadata, internationalization data, Slate font files, and CrashReportClient configuration.
- `.lysEB/Install/FortniteGame/` — FortniteGame binaries under Win64 and content including movies, VictoryMovies, and a PAK archive.
- `.lysEB/PatchData/` — a PatchData directory is present. No files beneath this directory appear in the current CSV snapshot.

The `Install` name and the community-documented Launcher workflow both point to staging/verification use. The precise state and purpose of this particular copy remain unverified. Keep it and its files in the reference; do not assume they are disposable or interchangeable with the root-level directories.

## Root payload and `.lysEB/Install` are distinct

The index contains two Fortnite-named game-content packages:

| Branch | Relative path | Size |
|---|---|---:|
| Root | `FortniteGame/Content/Paks/FortniteGame-WindowsClient.pak` | 13,434,345,568 bytes (about 12.51 GiB) |
| `.lysEB/Install` | `.lysEB/Install/FortniteGame/Content/Paks/FortniteGame-WindowsClient.pak` | 864,813,522 bytes (about 824.75 MiB) |

The binary trees are also different:

- Root Engine and FortniteGame paths are under `Engine/Binaries/Win32/` and `FortniteGame/Binaries/Win32/`.
- The `.lysEB/Install` Engine and FortniteGame paths are under `.lysEB/Install/Engine/Binaries/Win64/` and `.lysEB/Install/FortniteGame/Binaries/Win64/`.

The root FortniteGame directory contains executable filenames with `Win64` in their names inside the `Win32` folder. Record the exact path and do not infer architecture from the filename or folder name alone. Confirm which executable is actually launched before changing files.

## Path conventions

All CSV paths are relative to the build root and use Windows backslashes. Documentation uses forward slashes for readability. For example, both of these refer to the same location:

- CSV: `FortniteGame\Content\Paks\FortniteGame-WindowsClient.pak`
- Documentation: `FortniteGame/Content/Paks/FortniteGame-WindowsClient.pak`

When recording a change, include the full relative path and identify whether it belongs to the root payload or `.lysEB/Install`.