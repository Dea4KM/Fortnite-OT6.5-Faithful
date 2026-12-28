# Configuration and Module Triage — FCB-010

**Record ID:** FCB-010  
**Operation:** Read-only, filtered inspection of the FCB-009 extracted INI files and Unreal project/plugin descriptors  
**Status:** Reviewed — second run completed all three INI files at a 500-match cap. See [first report](../reports/Fortnite-Configuration-Inspection-FCB-010-20261228-042651.md) and [complete report](../reports/Fortnite-Configuration-Inspection-FCB-010-20261228-043218.md).  
**Target:** Main root UE 4.12.0 / CL 2870186 only  
**Inputs:** FCB-009 workbench output; three JSON descriptors and three INI files

## 1. Purpose

The previous console-dump command produced too much text to paste into chat. FCB-010 writes a compact Markdown report directly to the user's Documents folder instead of printing the configuration contents to the console.

The committed tool:
- Parses `FortniteGame.uproject`, `OnlineGameplayFramework.uplugin`, and `Social.uplugin` as JSON and records their structured contents.
- Scans `BaseEngine.ini`, `DefaultEngine.ini`, and `DefaultGame.ini` for relevant networking, OnlineSubsystem, MCP, Beacon, server, game-mode, map, endpoint, and gameplay configuration.
- Records source line numbers and relevant section headers.
- Limits the combined INI matches to 220 by default; the limit can be raised with `-MaxMatches`.
- Records size and SHA-256 for each input file.
- Redacts common credential-like keys and common URL query secrets before writing the report.
- Does not inspect or convert the binary `.umap`, change extracted files, launch the game, or contact any service.

## 2. Run procedure

Use Windows PowerShell 5.1. Run all commands in one window:

```powershell
$ErrorActionPreference = 'Stop'

$script = Join-Path $env:USERPROFILE 'Downloads\Inspect-FortniteConfig-FCB010.ps1'
$url = 'https://raw.githubusercontent.com/Dea4KM/Fortnite-OT6.5-Faithful/main/tools/Inspect-FortniteConfig-FCB010.ps1'

Invoke-WebRequest -Uri $url -OutFile $script

Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force

& $script
```

The default input directory is:

`Documents\Fortnite-OT6.5-Workbench\FCB-009-20261228-041941`

If the workbench folder is in a different location, supply it explicitly:

```powershell
& $script -WorkbenchRoot 'D:\Path\To\FCB-009-20261228-041941'
```

The tool prints only the report path, file size, SHA-256, and match count. It writes the actual report to:

`Documents\Fortnite-Research-Reports\Fortnite-Configuration-Inspection-FCB-010-<timestamp>.md`

## 3. Report handling

Review the generated Markdown report before uploading it. Although common credential-like fields are redacted automatically, manually verify that it contains no credentials, account/session tokens, or other private values.

Upload only the generated Markdown report to the repository's `reports/` directory. Do not upload the extracted INI files, JSON descriptors, map, or other game payloads.

If the report says the match limit was reached, rerun with a higher cap, for example:

```powershell
& $script -MaxMatches 500
```

If the tool reports missing input files, check the FCB-009 workbench path and pass the correct `-WorkbenchRoot`. Do not re-extract or modify the client just to fix a path typo.

## 4. Complete second run

**Run timestamp:** 2026-12-28T04:32:18.6081804+02:00.  
**Report:** [Fortnite-Configuration-Inspection-FCB-010-20261228-043218.md](../reports/Fortnite-Configuration-Inspection-FCB-010-20261228-043218.md)  
**Git blob SHA:** `3246e0689f475193b045eb7098ca58080f06ce2e`  
**Match limit:** 500; no truncation message. Match counts: BaseEngine 189; DefaultEngine 82; DefaultGame 198.

The second run used `-MaxMatches 500`, emitted candidates from all three INI files, and did not hit the global truncation message. Match counts were 189 for BaseEngine.ini, 82 for DefaultEngine.ini, and 198 for DefaultGame.ini. The six input sizes and SHA-256 values match those recorded by FCB-009.

### Additional findings from complete DefaultEngine.ini
- The project explicitly sets `[OnlineSubsystem] DefaultPlatformService=MCP` and `bHasVoiceEnabled=false`.
- Project MCP settings enable the subsystem, XMPP, notification handler, notification transport manager, and XMPP notification transport; `bEnableDefaultServiceTracker=true`.
- MCP profile routes are relative paths: `/api/game/v2/profile/{accountId}/client/{fname}?profileId={profileId}`, `/dedicated_server/...`, and `/cheat/...`. The account config also defines catalog, Homebase, and Outpost routes. The report retains Unreal's backtick parameter placeholders.
- `OnlineIdentityMcp` enables XMPP reconnect; `OnlineSessionMcp` and `OnlineGameAccessMcp` carry HTTP retry settings; `OnlineStoreMcp` uses namespace `fn`; the XMPP configuration limits private chat to friends.
- The configuration supplies API route templates but the inspected candidates do not identify a base hostname for those relative routes. A service host/base URL still needs to be discovered from other configuration, command-line inputs, code, or runtime behavior.
- `DefaultEngine.ini` sets `bEnableDefaultServiceTracker=true`, while the separately inspected `DedicatedServerEngine.ini` sets it to `false`. The effective value depends on which config set is loaded for the runtime; do not assume one value globally.

### Additional findings from DefaultGame.ini
- Game-mode aliases map `ded` to `FortniteGame.FortGameModeEmptyDedicated`, `zone` to `FortniteServer.FortGameModeZone`, and also reference `FortGameModeKeep`, `FortGameModeManor`, and `FortGameModeOutpost` in the `FortniteServer` package.
- `FortGameModeZone` is marked `bCriticalMissionEligible=true`; `FortGamePvPBase` and `FortGameModeOutpost` are marked false.
- The configuration sets lobby wait time, `FortMcpWorlds.EnumerateWorldsUrl=/api/matchmaking/session/search`, `FortGameInstance` UI manager path, game session max players 4, and default party size 5.
- The remaining many `CheatScript` entries include QA/playtest grant commands. They are configuration entries, not a basis for the intended normal-progression behavior; the project should not invoke or reproduce those grant commands as defaults.

### Updated interpretation
- The project has a clearly declared server-only module and multiple server game-mode class references in the `FortniteServer` script package. This is stronger evidence of a separate server code boundary than the earlier `FortGameModeEmptyDedicated` reference alone.
- It still does not prove a server implementation is installed in the supplied client directory. FCB-002 found no `.modules` or `.target` manifests, and its main-root native-binary inventory listed the client executable but no separately named server target.
- The next investigation is a bounded search of the main client PE images for module/class registration strings and another precise inventory of the main target binary directories. Absence of strings will be treated as evidence, not proof of absence.

## 5. First-run findings and supersession note

This historical first run remains archived unchanged. Its output-cap limitation is superseded by the complete second run in Section 4; the MCP values and DefaultGame candidates are now present in that second report.

**Run:** 2026-12-28T04:26:51.1108953+02:00; Windows PowerShell 5.1.26100.10248.  
**Report:** [Fortnite-Configuration-Inspection-FCB-010-20261228-042651.md](../reports/Fortnite-Configuration-Inspection-FCB-010-20261228-042651.md)  
**Git blob SHA:** `c9337072ce9e8e9860cc38c4325992e8cdfcb6fd`

### Project and plugin descriptors
- `FortniteGame.uproject` declares six modules: `GameplayTagsEditor` (Editor), `FortniteGame` (Runtime), `FortniteGameplayDebugger` (Developer), `FortniteLoadingScreen` (Runtime), `FortniteEditor` (Developer), and **`FortniteServer` (ServerOnly)**.
- The project explicitly lists `Social` as enabled. The `Social.uplugin` descriptor declares a `Social` Runtime module and describes friends, chat, parties, and game invites.
- `OnlineGameplayFramework.uplugin` has `EnabledByDefault: true` and describes shared code for online gameplay services, but its extracted `Modules` array declares only `ExcelBridgeEditor` and `LootTables`, both Editor modules. The descriptor does not declare a Runtime module.
- The `.uproject` plugin list in this report does not explicitly list `OnlineGameplayFramework`; its descriptor's `EnabledByDefault` flag is separate metadata and does not by itself prove a runtime module was packaged.

### Engine and project configuration
- Generic `BaseEngine.ini` defaults include `GameNetDriver` using `OnlineSubsystemUtils.IpNetDriver`; it also declares `DemoNetDriver`.
- Generic BaseEngine defaults set `OnlineSubsystemMcp` `bEnabled=false`, `OnlineSubsystemSteam` `bEnabled=false`, and `OnlineSubsystemNull` `bEnabled=true`. The generic URL section lists ports 7777 and 7778; these are defaults, not yet verified Fortnite runtime listeners.
- The BaseEngine Beacon host default listen port is 15000. `[Nadzorca]` records `StartingEnginePort=5000` and `StartingBeaconPort=15000`. The owner-specific meaning and consumer of Nadzorca remain unverified.
- `DefaultEngine.ini` overrides the game instance to `/Script/FortniteGame.FortGameInstance`, game map to `/Game/Maps/FortniteEntry`, server map to `/Game/Maps/FortniteEmptyDedicated`, transition map to `/Game/Maps/FortniteTransition`, and game mode to `/Script/FortniteServer.FortGameModeZone`.
- `DefaultEngine.ini` separately assigns `GlobalDefaultServerGameMode` to `/Script/FortniteGame.FortGameModeEmptyDedicated`, matching the dedicated-server configuration inspected in FCB-008.
- `DefaultEngine.ini` clears the inherited net-driver array and declares both `GameNetDriver` and `BeaconNetDriver` as `OnlineSubsystemUtils.IpNetDriver`.
- Fortnite-specific party/lobby beacon timeout settings are present. This supports that Beacon networking is part of the configured client/server architecture, but does not establish a running server.

### What remains unverified
- The earlier FCB-002 recursive audit found no `.modules` or `.target` manifests and no obvious separately named server executable. It reported the main shipping executable as `FortniteClient-Win64-Shipping.exe`; the project descriptor's `FortniteServer` ServerOnly declaration is not proof that its server target binary is present.
- No implementation or binary containing `FortGameModeZone` or `FortGameModeEmptyDedicated` has yet been confirmed.
- The `DefaultEngine.ini` report identified MCP sections (`McpProfile`, `FortMcpProfileAccount`, `OnlineIdentityMcp`, `OnlineSessionMcp`, `OnlineGameAccessMcp`, `OnlineStoreMcp`, and `Xmpp`), but the global 220-line INI output cap was reached before their settings were emitted.
- `DefaultGame.ini` was not reached. Its absence from this report is caused by the output cap and must not be interpreted as having no relevant settings.

## 6. Interpretation limits and next step

This is a keyword/section triage report, not a complete semantic interpretation of every configuration setting. A missing match does not prove a feature or module is absent. The project/plugin descriptors are recorded as parsed JSON, but descriptor declarations do not prove that the declared native modules exist or can load.

The complete second report has now been reviewed. Next:
1. Establish the project's declared modules and enabled plugins.
2. Identify network driver definitions and OnlineSubsystem configuration.
3. Identify relevant MCP/service endpoints and server/game-mode defaults.
4. Use those declarations to define a bounded binary/module investigation for `FortGameModeEmptyDedicated`, OnlineGameplayFramework, Social, and any referenced OnlineSubsystemMcp implementation.

Keep API/profile emulation separate from authoritative mission/gameplay server work. Do not infer server readiness from configuration alone.

## 7. Related records

- [FCB-009 extraction dossier](Configuration-and-Dependency-Inspection-FCB-009.md)
- [FCB-009 report](../reports/Fortnite-PAK-Dependency-Extraction-FCB-009-20261228-041941.md)
- [FCB-010 inspection tool](../tools/Inspect-FortniteConfig-FCB010.ps1)
- [Chronological scan/build log](Scan-and-Build-Log.md)
