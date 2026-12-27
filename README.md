# Fortnite OT6.5 Faithful

A preservation and development project to make an owner-supplied Fortnite OT6.5 client playable as a faithful local single-player experience.

## Project goal

Run the game locally without depending on Epic's retired production services or a public community server. Each user runs their own local services and keeps their own save/progression data.

The intended experience is ordinary progression, not an account preloaded with every item, resource, currency, or unlock.

## Verified client layers

The supplied directory contains two separate Unreal Engine/client layers. They must not be mixed.

| Layer | Engine descriptor | Client PE architecture | Fortnite game PAK |
|---|---|---|---:|
| Main root | UE 4.12.0 / CL 2870186 | x86 | 13,434,345,568 bytes |
| Nested `.lysEB/Install` | UE 4.14.0 / CL 3240987 | x64 | 864,813,522 bytes |

**Active project target:** Main root UE 4.12.0 / CL 2870186. This is the build identified for OT6.5. The nested UE 4.14.0 / CL 3240987 installation is a separate layer and must not be mixed into the target.

The enclosing folder name contains `2252016-3240987`. Its upper value matches the nested descriptor's CL3240987; the lower value 2252016 is not explained by either Build.version and remains unresolved. Build identity is taken from each actual descriptor, not the folder label.

The main executable is named `FortniteClient-Win64-Shipping.exe`, but its PE header reports x86. The nested executable's PE header reports x64. PE architecture takes precedence over the filename.

## Current status

- [FCB-001](docs/Client-Baseline-2026-12-27.md): first-pass baseline inventory completed.
- [FCB-002](docs/Client-Module-Audit-FCB-002.md): recursive DLL/module/server-candidate audit completed; no obvious dedicated-server executable or Unreal module manifest identified.
- [FCB-003](docs/Client-Build-Layer-Audit-FCB-003.md): two build layers and their game PAKs identified.
- [FCB-004](docs/UnrealPak-Discovery-FCB-004.md): UnrealPak discovery completed; UE 4.12.5 / CL 3039270 candidate found.
- [FCB-005](docs/PAK-Listing-FCB-005.md): main CL2870186 PAK index enumerated (42,280 entries, 47 INIs); UnrealPak returned exit code 1 despite a complete listing, so the nonzero exit remains unexplained and payload integrity is unverified.
- [FCB-006](docs/UnrealPak-Usage-FCB-006.md): exact UE4.12.5 usage captured; it exposes UnrealPak <PakFilename> -Extract <ExtractDir> but does not document a selective file filter. No extraction was run.
- Client launch and startup behavior: **not tested**.
- Main game PAK index: **enumerated**; full payload integrity and successful extraction remain unverified.
- Game runtime configuration: **47 INI entries identified in the main PAK; not yet extracted or inspected**.
- Selective extraction with the installed UE4.12.5 UnrealPak: **not demonstrated; its own usage output does not list a filter option**.
- Local API backend: **not started**.
- Local gameplay/zone server: **not implemented**.
- End-to-end single-player playability: **not established**.

## Key observations

- The recursive scan found 166 DLLs and 9 EXEs, but no `.modules`, `.target`, `.uproject`, or `.uplugin` files.
- No obvious separately named Fortnite dedicated-server executable was found under the scanned client root. This is a bounded negative finding, not proof that server functionality cannot be reconstructed or embedded in differently named code.
- Four loose INI files were found; all belong to Engine CrashReportClient configuration. No loose FortniteGame gameplay INI was identified.
- The main PAK index contains 47 INI entries plus FortniteGame/FortniteGame.uproject and two plugin descriptors (OnlineGameplayFramework and Social). These descriptors were not present in the loose filesystem scan; their archived presence is now verified, but their contents have not yet been extracted.
- Two Fortnite game-content PAKs exist, one in each build layer. Numerous other PAK files are Chromium Embedded Framework resource/locale packs, not additional game-content PAKs.
- No UnrealPak executable was found inside the scanned client root. This says nothing about whether UnrealPak is installed elsewhere on the PC.

See [FCB-001 baseline dossier](docs/Client-Baseline-2026-12-27.md), [FCB-002 module audit](docs/Client-Module-Audit-FCB-002.md), [FCB-003 build-layer audit](docs/Client-Build-Layer-Audit-FCB-003.md), the [archived scan reports](reports/), and the [chronological Scan and Build Log](docs/Scan-and-Build-Log.md).

## Next milestone: FCB-007 — evaluate single-entry PAK extraction

FCB-006 captured the exact UE4.12.5 UnrealPak usage. The target tool lists UnrealPak <PakFilename> -Extract <ExtractDir> without a filter option. Do not assume -Filter=<filename> from newer UnrealPak builds applies to this UE4.12.5 executable. A full extraction of the 13.4 GB archive is not approved as the next default step.

FCB-007 will evaluate a byte-preserving PAK reader that can address individual entries. It must first identify and support this PAK's actual format/version and compression mode, then extract one small, known entry to a separate workbench for verification. The original PAK must remain unchanged. The FCB-005 nonzero exit code remains unexplained, and index enumeration is not full payload validation.


## Development principles

- Keep the original client files unchanged; use a separate workbench for experiments.
- Target only the verified main CL2870186 client unless another build is deliberately added and independently tested.
- Do not mix the UE4.14/CL3240987 nested layer into the UE4.12/CL2870186 target.
- Bind local services to `127.0.0.1` by default.
- Keep each player's profile and progression data on their own machine.
- Do not grant artificial inventories, currencies, or unlocks to bypass progression.
- Treat API/profile emulation and actual mission gameplay as separate requirements. A working login or lobby is not proof that missions are playable.
- Mark unimplemented and unverified features clearly.

## Research documentation

Every meaningful scan, inventory, build, test, or verification is recorded in GitHub. See [Scan-and-Build-Log.md](docs/Scan-and-Build-Log.md) for the chronology and [reports/README.md](reports/README.md) for report archival rules.

Only sanitized reports and safe metadata should be committed. Do not upload Fortnite executables, PAKs, DLLs, cooked assets, personal saves, credentials, authentication tokens, or personal absolute paths.

## Legal and preservation note

This is an independent fan preservation/development project and is not affiliated with or endorsed by Epic Games. Users must supply their own game files and are responsible for complying with applicable laws and terms.
