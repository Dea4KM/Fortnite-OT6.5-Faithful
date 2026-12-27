# Asset and file locations

This guide is based on the paths, extensions, and sizes in [`build-index.csv`](../build-index.csv). It identifies where files are located; it does not decode archives or prove the internal purpose of an individual binary.

## High-value locations

| What you are looking for | Indexed location | Notes |
|---|---|---|
| Main Fortnite content container | `FortniteGame/Content/Paks/FortniteGame-WindowsClient.pak` | 13,434,345,568 bytes (about 12.51 GiB); largest indexed file. |
| `.lysEB` Fortnite content container | `.lysEB/Install/FortniteGame/Content/Paks/FortniteGame-WindowsClient.pak` | 864,813,522 bytes (about 824.75 MiB); keep this branch in scope. |
| Root Fortnite executables | `FortniteGame/Binaries/Win32/` | Client executable, launcher executable, and launcher batch file. |
| `.lysEB` Fortnite executables | `.lysEB/Install/FortniteGame/Binaries/Win64/` | Client and launcher executables plus runtime DLLs. |
| Root Engine binaries | `Engine/Binaries/` | Win32 engine executables and third-party dependencies. |
| `.lysEB` Engine binaries | `.lysEB/Install/Engine/Binaries/` | Win64 engine executables and third-party dependencies. |
| Engine UI images | `Engine/Content/Slate/` | Indexed PNG images are concentrated in Slate UI folders. |
| Engine fonts | `Engine/Content/Slate/Fonts/` | TTF and TPS font-related files. |
| Internationalization data | `Engine/Content/Internationalization/icudt53l/` | ICU locale and region data; many RES files are here. |
| Root Fortnite videos | `FortniteGame/Content/Movies/` | Includes OnBoarding and POC subfolders. |
| `.lysEB` Fortnite videos | `.lysEB/Install/FortniteGame/Content/Movies/` | Includes general movies and VictoryMovies. |
| Splash image | `FortniteGame/Content/Splash/Splash.bmp` | One BMP in the inventory. |
| Crash reporter configuration | `Engine/Programs/CrashReportClient/Config/` | The indexed INI files are CrashReportClient configs, not confirmed gameplay configs. |
| Build metadata | `Engine/Build/Build.version` | A second copy exists under `.lysEB/Install/Engine/Build/Build.version`. |
| Standalone renderer shaders | `Engine/Shaders/StandaloneRenderer/` | D3D HLSL and OpenGL GLSL files. |

## PAK files: Fortnite archives versus CEF resources

The CSV contains 117 files with the `.pak` extension. Do not treat all 117 as Fortnite content archives.

The two Fortnite-named packages are:

1. `FortniteGame/Content/Paks/FortniteGame-WindowsClient.pak`
2. `.lysEB/Install/FortniteGame/Content/Paks/FortniteGame-WindowsClient.pak`

The other 115 indexed `.pak` files are located in Chromium Embedded Framework resource directories, based on their paths and names:

- `Engine/Binaries/ThirdParty/CEF3/Win32/Resources/`
- `.lysEB/Install/Engine/Binaries/ThirdParty/CEF3/Win64/Resources/`

These include `cef.pak`, `cef_100_percent.pak`, `cef_200_percent.pak`, `devtools_resources.pak`, and locale packages under `Resources/locales/`. These are CEF resources, not the main Fortnite content PAK.

To locate a particular in-game asset, the next step is to list or inspect the contents of the relevant Fortnite PAK with a compatible Unreal Engine PAK inspection tool. The current CSV does not contain the PAK's internal file listing.

## Executables

There are 9 indexed `.exe` files:

| Path | Files |
|---|---|
| `.lysEB/Install/Engine/Binaries/Win64/` | `CrashReportClient.exe`, `UnrealCEFSubProcess.exe` |
| `.lysEB/Install/FortniteGame/Binaries/Win64/` | `FortniteClient-Win64-Shipping.exe`, `FortniteLauncher.exe` |
| `Engine/Binaries/Win32/` | `CrashReportClient.exe`, `UnrealCEFSubProcess.exe` |
| `Engine/Binaries/ThirdParty/CEF3/Win32/` | `wow_helper.exe` |
| `FortniteGame/Binaries/Win32/` | `FortniteClient-Win64-Shipping.exe`, `FortniteLauncher.exe` |

There is also a `Launcher.bat` in each FortniteGame binaries branch. The root FortniteGame folder is named `Win32`, but its Fortnite executable filenames include `Win64`. Use exact indexed paths; do not infer actual process architecture from names alone.

## DLLs

The index contains 166 `.dll` files. They are primarily under binary/runtime folders:

- `Engine/Binaries/ThirdParty/ICU/` — ICU libraries, including separate VS2012, VS2013, and VS2015 directories.
- `Engine/Binaries/ThirdParty/CEF3/Win32/` — CEF runtime libraries.
- `Engine/Binaries/ThirdParty/Ogg/`, `PhysX/`, and `Vorbis/` — third-party engine dependencies.
- `.lysEB/Install/Engine/Binaries/Win64/` and `.lysEB/Install/FortniteGame/Binaries/Win64/` — `.lysEB` runtime DLLs.

Do not replace a DLL based on its name alone. Confirm which executable loads it and which build branch is being used.

## Configuration and build metadata

The index contains 4 `.ini` files. All are in CrashReportClient configuration folders:

- `Engine/Programs/CrashReportClient/Config/DefaultEngine.ini`
- `Engine/Programs/CrashReportClient/Config/NotForLicensees/DefaultEngine.ini`
- `.lysEB/Install/Engine/Programs/CrashReportClient/Config/DefaultEngine.ini`
- `.lysEB/Install/Engine/Programs/CrashReportClient/Config/NotForLicensees/DefaultEngine.ini`

It also contains two `Build.version` files:

- `Engine/Build/Build.version`
- `.lysEB/Install/Engine/Build/Build.version`

No loose `FortniteGame/Config/` directory or gameplay INI file is listed in this snapshot. This does not mean the game has no configuration: relevant settings may be packaged, stored elsewhere at runtime, or outside the indexed build root.

## Other asset groups

| Extension | Count | Observed location / likely role |
|---|---:|---|
| `.mp4` | 60 | FortniteGame Content Movies; onboarding, POC and `.lysEB` VictoryMovies. |
| `.wav` | 5 | `FortniteGame/Content/Movies/OnBoarding/`; tutorial audio files. |
| `.png` / `.PNG` | 200 | `Engine/Content/Slate/` UI artwork and icons. |
| `.ttf` | 11 | Engine Slate font folders. |
| `.tps` | 9 | Engine Slate font-related files. |
| `.bmp` | 1 | `FortniteGame/Content/Splash/Splash.bmp`. |
| `.res` | 855 | Predominantly ICU internationalization data. |
| `.brk` | 7 | ICU break-iterator data. |
| `.nrm` | 4 | ICU normalization data. |
| `.hlsl` / `.glsl` | 7 | Standalone renderer shader source under `Engine/Shaders/`. |
| `.pdb` | 7 | Debug symbol files alongside some third-party binaries. |
| `.bin` / `.dat` | 6 | Runtime data files, including CEF-related data. |

The extension counts preserve case distinctions in the original CSV (`.png` and `.PNG` are separate rows in the extension summary).

## Special case: `.lysEB/Install` is likely Launcher staging data

A community-documented Epic Games Launcher recovery workflow describes `.lysEB` as a randomly named directory created during installation, with pre-existing Fortnite files copied into its `Install` child before resuming Launcher verification. This makes the current `.lysEB/Install` tree likely installation-staging content, not a second authoritative game root. This is community guidance rather than an official Epic specification; preserve it in the inventory and consult [PAK diagnostics](Pak-Diagnostics.md) before treating its contents as usable assets.

The staged `.lysEB/Install/FortniteGame/Content/Paks/FortniteGame-WindowsClient.pak` is 864,813,522 bytes. Both stock UE 4.12 and UE 4.14 UnrealPak rejected its footer. The last 256 bytes inspected did not contain the standard PAK magic. Do not rename, patch, truncate, or replace it. The canonical root package at `FortniteGame/Content/Paks/FortniteGame-WindowsClient.pak` is the package from which the current asset-path listing was successfully obtained.
