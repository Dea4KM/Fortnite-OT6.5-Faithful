# Backend compatibility audit

This page records the candidates checked for the active local single-player target.

## Active client: UE 4.12 / CL 2870186

The root installation's Engine/Build/Build.version reports:

- MajorVersion: 4
- MinorVersion: 12
- PatchVersion: 0
- Changelist: 2870186
- BranchName: ++Fortnite+Release-Live

The active client executable is FortniteGame/Binaries/Win32/FortniteClient-Win64-Shipping.exe.

## Candidate: Fortify-Alpha

Repository: https://github.com/vopswtf/Fortify-Alpha

**Compatibility evidence:** src/routes/misc.js returns the following build metadata from GET /fortnite/api/version:

- cln: "2870186"
- version: "4.12.0-2870186+++Fortnite+Release-Live"
- branch: "++Fortnite+Release-Live"
- buildDate: "2016-02-17T11:16:51.000Z"

This is an exact version/changelist match for the active root client.

**Why it is not adopted unchanged:**

- src/routes/auth.js creates new profiles with 100,000 of each currency, account resource, resource and ingredient group, 10,000 tokens and weapons, all schematics, broad trap/worker sets, and a pre-created homebase building set. That is not the normal progression target for this project.
- src/routes/worlds.js currently responds to /fortnite/api/matchmaking/session/matchMakingRequest with an empty array. That does not provide a playable mission/zone.
- The upstream README also notes that the outpost mission is skipped and lists incomplete systems.

**Decision:** use Fortify-Alpha as an exact-build API/protocol reference. Do not describe it as a complete single-player server or ship its default preloaded profile as the project's intended starting state.

The upstream repository's root listing does not show a LICENSE file. Do not copy or redistribute its implementation into this repository unless its author grants permission. The compatibility findings here are used to inform an independent implementation and are not a code import.

## Candidate: Limbo

Repositories:

- https://github.com/ArielS-gif/Limbo
- https://github.com/ArielS-gif/Limbo-Backend

Limbo's README names its target as **OT6.5, build 2252016-3240987**. The second local tree at .lysEB/Install reports UE 4.14 / CL 3240987, while the active root client reports CL 2870186.

Limbo is therefore not the correct starting client target for this repository. Its description also says that the homebase is fully built/top power level, which conflicts with the ordinary-progression objective.

**Decision:** do not mix the Limbo launcher/backend or its build assumptions into the CL 2870186 project.

## Candidate: OT6.5 Revive

Information:

- https://ot65revive.com/guide
- https://ot65revive.com/about

The player guide asks for the OT6.5 build 2870186, so it is evidence that this client can be used in a later preservation project. Its about page explains that the project needed a second, hidden copy of the game running server code and rebuilt components to get native missions working.

The current site status says public servers are down. It also says the project is not releasing its server for self-hosting.

**Decision:** use it as architectural evidence that mission gameplay needs a real zone/server component, not just HTTP endpoints. It is not an available self-hosted single-player backend.

## Separate local tree: .lysEB/Install

The local .lysEB/Install/Engine/Build/Build.version reports UE 4.14.0 / CL 3240987. Its Fortnite PAK is 864,813,522 bytes and was rejected by the stock UE 4.12 and UE 4.14 UnrealPak tools with the same invalid footer value. Its exact state is unresolved.

**Decision:** retain it for reference only. Do not use it as the active client, overwrite its PAK, or use its files to complete the root CL 2870186 installation.

## Conclusion

The exact-build API reference is Fortify-Alpha, but none of the checked public candidates provides a verified, faithful, local-only mission server for this specific project.

The implementation must be tested in stages:

1. establish CL 2870186 local login/profile;
2. replace the over-granted default profile with normal starting progression;
3. provide a genuine local gameplay/zone host;
4. verify a complete mission from launch to reward and return.

Until those tests pass, this repository is a development project, not a ready-to-play server package.


## Additional game-server candidates checked

### Yet-another-fortnite-backend

Repository: https://github.com/Unmust/Yet-another-fortnite-backend

Its README explicitly says it is early development and does not work. Its version endpoint currently identifies build CL 17951730 / Fortnite 18.30, not CL 2870186. Its matchmaking response is also an empty array.

**Decision:** not a usable server for this client.

### Project Reboot

Repository: https://github.com/Milxnor/Project-Reboot

Its README lists support for Season 5 through Season 12, with limited/untested support for Seasons 3 and 4. OT6.5 CL 2870186 predates those supported versions.

**Decision:** not a compatible OT6.5 server.

### Core

Repository: https://github.com/PongooDev/Core

Its current README lists full gameserver support for Fortnite 1.7.2 through 8.00 and labels Save the World experimental and unfinished. OT6.5 CL 2870186 is a February 2016 pre-Battle-Royale build, outside that stated support range.

**Decision:** not a verified OT6.5 solution. Do not assume its later-BR server hooks or gameplay systems work with this older client.

### Erbium

Repository: https://github.com/plooshi/Erbium

Its README describes a WIP universal gameserver, with supported builds starting at 3.4 and partial support for 1.7.2–3.3. It does not claim support for OT6.5 CL 2870186.

**Decision:** not a compatible server based on its published version matrix.

## What the local build itself contains

The repository's outer build inventory lists the Fortnite executables present in the two local trees. It contains FortniteClient-Win64-Shipping.exe and FortniteLauncher.exe, but no separately named FortniteServer executable. The extracted project descriptor refers to a FortniteServer module, but the corresponding source/build outputs are not present in the extracted workbench.

This does not prove that the client executable cannot host any local networking mode. It does mean there is no verified, ready-to-run dedicated-server binary in the supplied installation.

## Current conclusion

No public candidate checked so far provides a verified, ready-to-run mission server for this exact CL 2870186 build. The only exact-build backend reference found is Fortify-Alpha, and it is an API/profile backend rather than a working zone server. A faithful local single-player solution still requires the missing gameplay-server functionality to be implemented or obtained from a compatible source with permission.
