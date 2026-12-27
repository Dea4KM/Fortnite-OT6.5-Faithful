# Fortnite OT 6.5 Faithful — Single-player

A preservation and development project to make an owner-supplied copy of **Fortnite OT 6.5 (UE 4.12, CL 2870186)** playable as a local single-player experience.

The goal is a faithful, self-hosted setup: one player, one local backend, local save data, and normal progression. It is not intended to grant every item, inflate currencies, or unlock the entire game at account creation.

## Project goal

- Run the OT6.5 client against services hosted on the same PC.
- Play alone, without relying on Epic's retired production services or a public community server.
- Keep each player's account and progress on that player's own PC.
- Preserve the original progression experience instead of creating an overpowered test account.
- Make the setup reusable by other people who already have their own compatible copy of the same build.

**Another player uses the same project files but runs their own local backend and keeps their own save data.** No shared account or public server is required for single-player use.

## Target build

The active target is the root build at C:\Fortnite OT6.5 Faithful:

| Item | Confirmed value |
|---|---|
| Engine | Unreal Engine 4.12.0 |
| Changelist | 2870186 |
| Branch | ++Fortnite+Release-Live |
| Client executable | FortniteGame/Binaries/Win32/FortniteClient-Win64-Shipping.exe |
| Main PAK | FortniteGame/Content/Paks/FortniteGame-WindowsClient.pak |
| Main PAK size | 13,434,345,568 bytes |

The separate .lysEB/Install tree reports UE 4.14 / CL 3240987. Its PAK has not passed validation with the available UE4.12 or UE4.14 UnrealPak tools, so it is **not** the active target. It is retained as evidence and must not be mixed into the CL 2870186 setup.

## Current status

| Component | Status |
|---|---|
| Identify the target client/build | Confirmed |
| Preserve the original build and inventory | In place |
| Identify a backend reference for CL 2870186 | Fortify-Alpha matches the version identifier |
| Faithful local account/profile initialization | Not implemented yet |
| Local API backend wired to the client | Not implemented yet |
| Local mission/zone server capable of running gameplay | Not implemented yet |
| End-to-end single-player test | Not completed |

A backend that only answers login, profile, and lobby requests is not enough to make a mission playable. The project needs both the API/profile side and a working local gameplay/zone server. See [the single-player plan](docs/Singleplayer-Plan.md) and [backend compatibility audit](docs/Backend-Compatibility.md).

## Design rules

1. **Use CL 2870186 as the only active target** unless a separate build is deliberately added and tested.
2. Keep the original game directory unchanged. Test launch configuration and service changes in separate project/work folders.
3. Do not upload Fortnite executables, PAKs, cooked assets, or other game payloads to this repository. Each user supplies their own game files.
4. Bind the single-player backend to loopback (127.0.0.1) by default. Do not expose it to the public internet.
5. Keep each player's account/save data local to their own machine.
6. Start with ordinary progression. Do not pre-grant every schematic, hero, weapon, resource, token, or currency.
7. Clearly label features that are incomplete. Do not describe a lobby/login response as playable mission support.

## Build and asset reference

This repository also retains the forensic inventory used to identify and validate the client:

- [Build file inventory](build-index.csv) — CSV of 1,484 files and 111 directories.
- [Build structure](docs/Build-Structure.md) — root layout and the distinction between root folders and .lysEB/Install.
- [Asset and file locations](docs/Asset-Locations.md) — known locations for PAKs, executables, DLLs, configuration, media, fonts, and other file groups.
- [Searching the index](docs/Searching-the-Index.md) — PowerShell examples for finding paths and file sizes.
- [PAK diagnostics](docs/Pak-Diagnostics.md) — observed results from both Fortnite-named PAKs.
- [Internal PAK asset index](fortnite-pak-assets.csv) — 42,280 internal paths from the root PAK, all tagged SourcePak=root.
- [PAK indexing script](tools/Index-FortnitePaks.ps1) — regenerate the internal asset listing from a local build.

The main PAK has a count-verified listing of 42,280 files. The .lysEB/Install PAK is not indexed because both stock UE 4.12 and UE 4.14 UnrealPak reject its footer.

## Legal and preservation note

This repository contains documentation, inventory metadata, and project code only. It does not distribute Fortnite game files and is not affiliated with or endorsed by Epic Games. Users must supply their own legally obtained game files and are responsible for complying with applicable laws and terms.
