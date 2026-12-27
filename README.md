# Fortnite OT6.5 Faithful

A clean starting point for researching and developing a faithful, local single-player setup for an owner-supplied Fortnite OT6.5 client.

## Project goal

Make the game playable locally by one player, without depending on Epic's retired production services or a public community server. Each user should run their own local services and keep their own save/progression data.

The intended experience is normal progression, not an account preloaded with every item, resource, currency, or unlock.

## Current state

This repository has been reset for a fresh client baseline.

- Fresh client: **first-pass inventory completed (FCB-001)**
- Recursive DLL/server-candidate audit: **completed (FCB-002)**
- Nested build-layer identification: **scanner prepared (FCB-003 pending)**
- Main-tree build descriptor: **UE 4.12.0 / CL 2870186** (directory-label discrepancy unresolved)
- Client binaries: **main tree PE x86; nested `.lysEB/Install` PE x64**
- Client launch and startup behavior: **not yet tested**
- Local API backend: **not started**
- Local gameplay/zone server: **not implemented**
- End-to-end single-player playability: **not established**

Do not rely on details from the previous local client copy. Its build inventory, PAK index, configuration notes, and compatibility research have been removed from the current branch because they may not describe the fresh copy.

## Client baseline

The first scan is recorded in [Client Baseline Record FCB-001](docs/Client-Baseline-2026-12-27.md). Its build descriptor reports UE 4.12.0 / CL 2870186. The directory name contains `2252016-3240987`, which conflicts with the descriptor and remains unexplained. The first-pass scan did not test launch, backend connectivity, or mission playability.

The recursive audit found two distinct binary trees: the main client PE is x86, while the nested `.lysEB/Install` client PE is x64. No `.modules`, `.target`, `.uproject`, or `.uplugin` descriptors, or obvious server-named executable, were found. See [FCB-002 dossier](docs/Client-Module-Audit-FCB-002.md) and its [generated report](reports/Fortnite-Client-Module-Audit-20261227-232603.md). The nested build identity and its PAK payload remain unverified. FCB-003 is prepared to inventory every build descriptor, PAK/IoStore container, executable and INI path. Generated reports belong in [reports/](reports/), with each operation logged in [Scan-and-Build-Log.md](docs/Scan-and-Build-Log.md).

## Baseline verification checklist

Before backend development, record and verify:

1. Engine version, changelist, and branch from the fresh client's `Engine/Build/Build.version`.
2. Exact client and launcher executable paths, architecture, and file versions.
3. Launcher arguments and initial startup behavior.
4. PAK filenames, sizes, and hashes.
5. Relevant configuration files and runtime logs.

Only verified facts about the fresh client should be added to the repository. Keep personal absolute paths out of committed documentation.

## Scan and build documentation

Every meaningful scan, inventory, build, test, or verification that changes our understanding of the project must be documented in GitHub. Record the exact command or procedure, tool/version, scope, timestamp, outcome, relevant errors, and output filenames/hashes where useful. Keep records reproducible and distinguish observed facts from hypotheses. Use the [scan and build log](docs/Scan-and-Build-Log.md) as the format. Update the documentation whenever new results supersede earlier findings.

Do not upload game payloads, private saves, credentials, or personally identifying local paths. Summarize findings and record safe metadata instead.

## Development principles

- Keep the original client files unchanged; use a separate working copy for experiments.
- Design local services to bind to `127.0.0.1` by default.
- Keep each user's profile and progression data on that user's own machine.
- Do not grant artificial inventories, currencies, or unlocks to bypass progression.
- Treat API/profile emulation and actual mission gameplay as separate requirements. A working login or lobby is not proof that missions are playable.
- Mark unimplemented and unverified features clearly.

## Repository contents

This repository is for project code and documentation only. Do not commit Fortnite executables, PAKs, DLLs, cooked assets, personal saves, credentials, or other proprietary game payloads. Each user must supply their own game files.

## Legal and preservation note

This is an independent fan preservation/development project and is not affiliated with or endorsed by Epic Games. Users are responsible for supplying their own game files and complying with applicable laws and terms.
