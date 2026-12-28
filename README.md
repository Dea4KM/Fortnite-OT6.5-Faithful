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
- Main game PAK index: **enumerated; footer version 3 and stored/computed index SHA-1 match verified in FCB-008**. This verifies the index, not every payload.
- Game runtime configuration: **47 INI entries identified; the 317-byte DedicatedServerEngine.ini payload was selectively extracted and hashed in FCB-008. Its contents remain to be inspected**.
- FCB-007: **repak 0.2.3 successfully read and listed the main PAK (V3, 42,280 entries, unencrypted index, no compression methods reported). FCB-008 subsequently completed the corrected footer/index SHA-1 verification.**
- [FCB-008](docs/PAK-Selective-Extraction-FCB-008.md): **passed**. Footer/index SHA-1 matched; repak extracted exactly one 317-byte DedicatedServerEngine.ini and its SHA-256 was recorded.
- Selective extraction with the installed UE4.12.5 UnrealPak: **not demonstrated; its own usage output does not list a filter option**.
- Alternative reader: **repak v0.2.3; the main archive was identified as PAK V3 with no encrypted index and no used compression methods reported. Actual payload readability remains to be tested**.
- FCB-007/008 PAK-reader verification: **version/info/list passed; corrected footer/index SHA-1 matched; one selected payload extracted successfully. Full PAK payload integrity remains unverified.**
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

## Next milestone: inspect FCB-008 configuration and map runtime dependencies

FCB-008 passed. Its [execution report](reports/Fortnite-PAK-Selective-Extraction-FCB-008-20261228-033616.md) records a matching footer/index SHA-1 and successful extraction of exactly one 317-byte `FortniteGame/Config/DedicatedServerEngine.ini`. The extracted payload SHA-256 is `527EEE35A59F7FCDFFB8BADD27A5CA2CB445346EB3A44E22F863362FDF0E1A2D`.

The INI itself was intentionally not uploaded. The next step is to inspect it locally, then use its actual settings to decide which additional archived configuration and descriptors to retrieve. Candidate descriptors already identified in the PAK index include `FortniteGame.uproject`, `OnlineGameplayFramework.uplugin`, and `Social.uplugin`; their contents have not yet been extracted.

Keep the service work split into (1) local API/profile/progression persistence and (2) actual mission/gameplay server functionality. Neither has been implemented or verified. Client launch and end-to-end single-player playability remain untested.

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
