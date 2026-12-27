# Fortnite OT6.5 Faithful

A clean starting point for researching and developing a faithful, local single-player setup for an owner-supplied Fortnite OT6.5 client.

## Project goal

Make the game playable locally by one player, without depending on Epic's retired production services or a public community server. Each user should run their own local services and keep their own save/progression data.

The intended experience is normal progression, not an account preloaded with every item, resource, currency, or unlock.

## Current state

This repository has been reset for a fresh client baseline.

- Fresh client: **not yet inventoried**
- Exact engine version and changelist: **pending verification**
- Client launch and startup behavior: **not yet tested**
- Local API backend: **not started**
- Local gameplay/zone server: **not implemented**
- End-to-end single-player playability: **not established**

Do not rely on details from the previous local client copy. Its build inventory, PAK index, configuration notes, and compatibility research have been removed from the current branch because they may not describe the fresh copy.

## First milestone: establish the client baseline

Before backend development, record and verify:

1. Engine version, changelist, and branch from the fresh client's `Engine/Build/Build.version`.
2. Exact client and launcher executable paths, architecture, and file versions.
3. Launcher arguments and initial startup behavior.
4. PAK filenames, sizes, and hashes.
5. Relevant configuration files and runtime logs.

Only verified facts about the fresh client should be added to the repository. Keep personal absolute paths out of committed documentation.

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
