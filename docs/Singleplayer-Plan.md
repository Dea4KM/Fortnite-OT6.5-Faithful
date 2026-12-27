# Single-player project plan

## Objective

Make the owner-supplied Fortnite OT 6.5 client at **UE 4.12 / CL 2870186** usable as a local single-player game.

Single-player means the client talks to services running on the same PC. It does not require a second player, a public server, shared credentials, or shared save files.

## Reusable by other owners

The repository is intended to support more than one person with the same compatible client:

- Each person obtains and maintains their own game installation.
- Each person downloads or builds the same backend project.
- Each person starts that backend locally on 127.0.0.1.
- Each backend stores that person's accounts and progression locally.
- One player's save directory is not copied to or shared with another player.

The repository must not contain the copyrighted client executable, PAK archives, or cooked Fortnite content. It should contain the backend source, safe configuration templates, setup scripts, troubleshooting notes, and compatibility tests.

## Exact client target

The active target is the root installation, confirmed from its own Engine/Build/Build.version:

- Engine version: 4.12.0
- Changelist: 2870186
- Branch: ++Fortnite+Release-Live
- Client: FortniteGame/Binaries/Win32/FortniteClient-Win64-Shipping.exe
- Main content PAK: FortniteGame/Content/Paks/FortniteGame-WindowsClient.pak

Do not substitute the separate .lysEB/Install copy. It reports UE 4.14 / CL 3240987, and its PAK has not been validated as a normal Unreal PAK by the available tools.

## Required architecture

A menu/API emulator alone is not enough. The completed solution needs two distinct pieces:

### 1. Local API and profile service

Responsibilities:

- Respond to the authentication and account endpoints expected by CL 2870186.
- Supply the version/build metadata expected by the client.
- Create a local account without Epic credentials.
- Keep each account's profile, inventory, quests, and progression on disk.
- Implement profile mutations and quest/reward updates needed by the client.
- Use ordinary starting progression; do not grant large balances or every catalogue item.
- Bind to loopback by default and expose no public listener.

### 2. Local gameplay/zone service

Responsibilities:

- Accept a locally created mission/session.
- Load or host the actual game world using code compatible with this client build.
- Support player spawning, AI/husk behavior, combat, objective progress, rewards, and returning to the homebase/menu.
- Run locally for one player.

This is the difficult part. A backend can make authentication and menus work while missions still fail. The project must not claim gameplay is working until a real mission can be entered and completed.

## Backend research already performed

- [Fortify-Alpha](https://github.com/vopswtf/Fortify-Alpha) publishes CL 2870186 in its /fortnite/api/version response, so it is the closest backend reference found for the active build. It is not a ready-made faithful single-player solution: its new-account initializer adds very large amounts of currencies/resources and broad item catalogues, and its matchmaking route returns an empty array. It is useful as a protocol/code reference, not as a completed local mission server.
- [Limbo](https://github.com/ArielS-gif/Limbo) explicitly targets build 2252016-3240987, which corresponds to the separate UE 4.14 / CL 3240987 tree, not the active CL 2870186 client. Its default homebase/profile is also heavily preconfigured.
- [OT6.5 Revive](https://ot65revive.com/about) documents support for CL 2870186, but its currently published information says its public servers are down and that its custom server source is not being released for self-hosting. It demonstrates that proper mission play requires more than a profile backend; it is not a local server package we can simply reuse.

See [Backend compatibility audit](Backend-Compatibility.md) for the evidence and implications.

## Milestones and acceptance tests

1. **Build detection:** startup tool confirms the game path is CL 2870186 and refuses to silently use the CL 3240987 staging tree.
2. **Local service health:** API binds to 127.0.0.1, has a health endpoint, logs requests, and does not require Epic account credentials.
3. **Client login:** the unmodified client reaches its menu using the local service. Any required routing/launch changes are isolated in a reversible local launcher/configuration.
4. **Faithful profile:** new account begins with only the intended baseline/tutorial state; progression and rewards save across restarts.
5. **Mission launch:** player can select a mission, enter a real local zone, play, and return without a remote game server.
6. **Single-player release:** a second owner with the same CL 2870186 build can follow the docs and get their own isolated local account/save.

No milestone should be marked complete until it has been tested with the actual CL 2870186 client.

## Safety and preservation rules

- Never overwrite the original game directory during development.
- Back up any configuration file before testing a change.
- Never edit or patch the .lysEB PAK to make it look like a valid archive.
- Do not use Epic production credentials or expose a local backend to the public internet.
- Do not include game binaries or cooked assets in releases.
- Record exact client build, backend commit, logs, and test result for every successful milestone.
