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
- Game runtime configuration: **47 INI entries identified. DedicatedServerEngine.ini, DefaultEngine.ini, and DefaultGame.ini were extracted and reviewed. They define FortniteEmptyDedicated, the ServerOnly FortniteServer game modes, IP/Beacon networking, MCP profile routes, XMPP notifications, and matchmaking route templates. The actual server-mode implementation and effective config precedence remain unresolved**.
- FCB-007: **repak 0.2.3 successfully read and listed the main PAK (V3, 42,280 entries, unencrypted index, no compression methods reported). FCB-008 subsequently completed the corrected footer/index SHA-1 verification.**
- [FCB-008](docs/PAK-Selective-Extraction-FCB-008.md): **passed**. Footer/index SHA-1 matched; repak extracted exactly one 317-byte DedicatedServerEngine.ini and its SHA-256 was recorded. Its server map reference was correlated with the archived `FortniteEmptyDedicated.umap` asset (5,938 bytes).
- [FCB-009](docs/Configuration-and-Dependency-Inspection-FCB-009.md): **passed**. The same footer/index identity matched; repak extracted exactly seven allow-listed files (301,000 bytes total): BaseEngine.ini, DefaultEngine.ini, DefaultGame.ini, FortniteGame.uproject, OnlineGameplayFramework.uplugin, Social.uplugin, and FortniteEmptyDedicated.umap. All seven sizes matched and output SHA-256 values were recorded. The six text inputs were subsequently reviewed in FCB-010; the binary map remains local.
- [FCB-010](docs/Configuration-and-Module-Triage-FCB-010.md): **complete for the six extracted text inputs**. The project declares a `FortniteServer` `ServerOnly` module and several server game-mode classes; project config selects MCP and defines relative profile/matchmaking routes. Runtime availability is unverified.
- [FCB-011](docs/FortniteServer-Binary-Investigation-FCB-011.md): **completed bounded scan of the standard main-root binary directories**. It found four x86 PE files; its ThirdParty/nonstandard-location gap was closed by FCB-012.
- [FCB-012](docs/Complete-MainRoot-Binary-Inventory-FCB-012.md): **completed full main-root PE inventory and identifier scan**. All 64 EXE/DLL files outside `.lysEB` were inventoried and string-scanned (63 x86, one x64; zero skipped). No `.modules`/`.target` manifests, FortniteServer/game-mode-named files, or FortniteServer/Zone/Keep/Manor/Outpost/PvP-base identifiers were found. MCP, `FortGameModeEmptyDedicated`, and `FortGameModeFrontEnd` identifiers remain in the client shipping EXE; generic `DedicatedServer` strings also occur in two support EXEs and are not server evidence.
- [FCB-013](docs/MCP-Client-Service-Contract-FCB-013.md): **complete 346-string PE listing reviewed; MCP API hostname unresolved**. The second pinned UE 4.12.0 / CL 2870186 scan emitted all 346 matches with no cap. Candidate hosts are certificate-validation and Google Talk/Jingle/XMPP references; none identifies the Fortnite MCP REST host. `OnlineIdentity.QuerySSODomains` is present, but its endpoint/result is not resolved. The FCB-009 workbench was unavailable, so FCB-010 remains the verified configuration source. Next: offline static analysis of MCP URL properties and SSO-domain discovery. No executable launch or network request occurred.
- [FCB-014](docs/Static-Analysis-Tool-Inventory-FCB-014.md): **tool inventory completed; no disassembler or Java command detected in the checked locations**. The scan checked PATH and bounded install locations, including Downloads, without launching tools or touching Fortnite files. Ghidra 12.2 and a 64-bit JDK 25 are the selected analysis environment; install and verify them before the targeted x86 PE reference pass.
- [FCB-014](docs/Static-Analysis-Tool-Inventory-FCB-014.md): **tool and procedure prepared; local inventory pending**. The read-only script checks PATH and limited conventional install folders for Ghidra and alternative PE disassemblers. It does not inspect or launch the Fortnite client. Next: run the inventory and select a tool for offline x86 PE analysis.
- [FCB-015](docs/Ghidra-MCP-Call-Path-Analysis-FCB-015.md): targeted Ghidra analysis confirmed the raw URL storage/getter, HTTP verb setter, WinINet transport, and LAB_0120cb20 as SetURL from its argument and destination dataflow. It traced HTTP subsystem initialization and request-factory selection, and identified FortniteGame GET health checks for Internet, FortniteService, and IdentityService. The Internet URL is hard-coded; the two service health-check URLs are dynamically supplied. None is yet identified as an MCP endpoint. A Fortnite-side reflected-operation dispatch wrapper for McpClientCommandUrl and AssignWorkerToBuilding is now confirmed; its object virtual call at +0xD0 has not yet been connected to HTTP transport. The AssignWorkerToBuilding MCP path is gated by local hero/building lookups. The apparent type conflict was resolved at the call site: MOV ECX,ESI supplies FUN_0091f790's hidden this pointer, while &local_24 and &local_30 are explicit hero/building string arguments. The +0xD0 virtual call dispatches on the original caller object in ESI; its class and concrete implementation remain unresolved. The direct MCP-to-HTTP edge remains unresolved.
- [FCB-016](docs/External-OT65-Research-FCB-016.md): public SDK and OT6.5 restoration research cross-validated the `SetURL` vtable slot and identified a documented local MCP config redirect using a `_p.pak`; target-build validation is pending.
- Selective extraction with the installed UE4.12.5 UnrealPak: **not demonstrated; its own usage output does not list a filter option**.
- Alternative reader: **repak v0.2.3; the main archive is PAK V3 with no encrypted index and no used compression methods reported. FCB-008 verified one configuration payload and FCB-009 verified seven additional payload extractions. Full PAK payload integrity remains unverified**.
- FCB-007/008/009 PAK-reader verification: **version/info/list passed; footer/index SHA-1 matched; eight selected payload files were extracted successfully across FCB-008 and FCB-009. Full PAK payload integrity remains unverified.**
- Local API backend: **not started**.
- Local gameplay/zone server: **not implemented**.
- End-to-end single-player playability: **not established**.

## Key observations

- The recursive scan found 166 DLLs and 9 EXEs, but no `.modules`, `.target`, `.uproject`, or `.uplugin` files.
- No obvious separately named Fortnite dedicated-server executable was found under the scanned client root. This is a bounded negative finding, not proof that server functionality cannot be reconstructed or embedded in differently named code.
- Four loose INI files were found; all belong to Engine CrashReportClient configuration. No loose FortniteGame gameplay INI was identified.
- The main PAK index contains 47 INI entries plus FortniteGame/FortniteGame.uproject and two plugin descriptors (OnlineGameplayFramework and Social). These descriptors were absent from the loose filesystem scan but were selectively extracted in FCB-009 and analyzed in FCB-010.
- Two Fortnite game-content PAKs exist, one in each build layer. Numerous other PAK files are Chromium Embedded Framework resource/locale packs, not additional game-content PAKs.
- No UnrealPak executable was found inside the scanned client root. This says nothing about whether UnrealPak is installed elsewhere on the PC.

See [FCB-001 baseline dossier](docs/Client-Baseline-2026-12-27.md), [FCB-002 module audit](docs/Client-Module-Audit-FCB-002.md), [FCB-003 build-layer audit](docs/Client-Build-Layer-Audit-FCB-003.md), the [archived scan reports](reports/), and the [chronological Scan and Build Log](docs/Scan-and-Build-Log.md).

## Current next step: validate local MCP redirect and begin backend bootstrap

Ghidra 12.2 and Amazon Corretto JDK 25 were installed and launched by the owner. The pinned main-root x86 client was imported and selected functions were decompiled offline. FCB-015 confirms the Fortnite MCP operation paths, the WinINet transport, and the SetURL implementation, and traces the generic HTTP subsystem through initialization and request-factory selection. FUN_01205580 is an engine-level accessor for the HTTP subsystem. DAT_02af81a8 is now confirmed to begin with the ASCII literal HTTP, which the accessor passes to FUN_00d0ab40 before registry lookup. The HTTP accessor constructs an 8-byte name pair from the literal HTTP. FUN_01482670 forwards both words to the registry; FUN_00d040d0 is identified as Unreal Core ModuleManager static module-loading logic from embedded ModuleManager.cpp diagnostics. This establishes retrieval/loading of the statically linked HTTP module. FUN_01480040 is classified as Unreal AnalyticsET telemetry, not MCP. FUN_0070dbd0 is identified as FortniteGame/Private/FortGlobals.cpp health-ping HTTP code. Listing confirms its request-vtable +0x28 call is SetURL with one explicit stack argument. Its caller FUN_006fafd0 builds an Internet ping to http://www.unrealengine.com and dynamically obtains FortniteService and IdentityService health-check URLs through service-object virtual calls. DAT_026efbfc is confirmed UTF-16LE GET followed by a null terminator. These health-check endpoints are not yet identified as MCP. FCB-016 also records external evidence for a [OnlineSubsystemMcp.BaseServiceMcp] redirect packaged in a FortniteGame-WindowsClient_p.pak; the redirect procedure comes from a related but different build and still needs target-build testing.

Research has produced enough evidence to begin Phase 2 (Local Backend). The health-check verb subtask is complete. FUN_0091f790 now confirms a reflected MCP operation-dispatch stage associated with McpClientCommandUrl and AssignWorkerToBuilding, but its +0xD0 virtual call is not yet linked to HTTP transport. FUN_0091b370 is classified as an object/string assignment helper, not HTTP transport. The only caller found supplies EDI as the hidden this pointer to FUN_00864400; that same object is forwarded to FUN_0091f790, whose +0xD0 vtable call dispatches on it. FUN_00a44130 is now identified as an outer value-preparation wrapper: it builds temporary string-like structures from fields at +0x0C/+0x54 depending on state at +0x10, then invokes FUN_00864400. The exact values and object type remain unknown. FUN_00a44130 is now directly associated with the registered FortniteGame MCP action McpHeroAssignToBuilding; adjacent registrations include McpGrantSchematicXP, McpHeroCreate, McpHeroDelete, and McpHeroRename. FUN_00d59420 is a thin wrapper to FUN_00d47270. The latter maintains a dynamic array of 12-byte entries containing a two-word action-name key and handler pointer. Listing confirms FUN_00d0ab40 writes that key at &local_8 before it is stored with the handler. FUN_0093a270 lazily obtains the FortCheatManager class object in /Script/FortniteGame; the returned class pointer owns the 12-byte action/handler registry populated by FUN_00d47270. Next: trace references to DAT_0318c108 and readers of the registry array (+0x178/+0x17C/+0x180) to find runtime action lookup/invocation. The FortniteService and IdentityService health-ping URL providers can be revisited if their endpoint values become relevant. In parallel, use a disposable copy of the main-root CL2870186 client to test the documented BaseServiceMcp _p.pak redirect with a local HTTP logger. Do not modify the original PAK or contact retired production services. Once redirection works, build the local API/profile service foundation against FCB-010's route templates, keeping gameplay-host functionality separate.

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

## Latest FCB-015 continuation — 2026-12-31

Ghidra analysis has now identified the reader/binder for the class-owned name-to-handler array. `FUN_00d47c50` is part of Unreal CoreUObject's native-function binding path: it scans 12-byte entries from the array at `+0x178), compares the two-word function name against each entry, and installs the stored handler pointer at function-object offset `+0x74). This matches the array written by `FUN_00d47270` and strengthens the registration/binding model for `FortCheatManager`. The candidate registry object is selected by `FUN_00d4fd50`, which traverses an object chain and checks `/Script/CoreUObject` metadata; its exact returned type is still unresolved because Ghidra's current signature conflicts with the caller's use of EAX. Next inspect `FUN_00d4fe50`. The incoming MCP request-to-handler invocation path remains unproven; Phase 1 is not marked complete.

Latest FCB-015 continuation — 2026-12-31: `FUN_00d4fe50` lazily initializes and caches the CoreUObject `Class` metadata pointer at `DAT_031c22d8`. It builds the name `Class`, resolves package-related metadata using `/Script/CoreUObject`, performs virtual initialization calls, and stores an additional value at `+0x7C`. This is consistent with Unreal's static class metadata accessor for the `Class` type, although individual virtual methods/field semantics are not identified. The remaining immediate task is to inspect the Listing at the call from `FUN_00d47c50` to `FUN_00d4fd50`: Ghidra currently shows the callee as returning `void`, but the caller consumes EAX as a pointer, so its ABI/prototype must be reconciled. The incoming MCP request-to-handler path remains unproven.

Latest FCB-015 continuation — 2026-12-31: Listing confirms `FUN_00d4fd50` returns the registry-bearing pointer despite Ghidra's displayed `void` return type. In `FUN_00d47c50`, ECX is saved in ESI, the helper is called, EAX is copied to EBP, and the caller reads the registry array/count from EBP +0x178/+0x17C. This resolves the input/return ABI question. `FUN_00d47c50` is a native-function binding reader, not the inbound MCP request dispatcher. Next trace invocation of the native function pointer installed at function-object offset +0x74, or find the Fortnite-side caller that resolves/invokes the named `FortCheatManager` functions. The CoreUObject `Class` metadata initializer branch is sufficiently understood and does not need further generic expansion.

Latest FCB-015 continuation — 2026-12-31: Listing confirms `FUN_00d4fd50` returns the registry-bearing pointer despite Ghidra's displayed `void` return type. In `FUN_00d47c50`, ECX is saved in ESI, the helper is called, EAX is copied to EBP, and the caller reads the registry array/count from EBP +0x178/+0x17C. This resolves the input/return ABI question. `FUN_00d47c50` is a native-function binding reader, not the inbound MCP request dispatcher. Next trace invocation of the native function pointer installed at function-object offset +0x74, or find the Fortnite-side caller that resolves/invokes the named `FortCheatManager` functions. The CoreUObject `Class` metadata initializer branch is sufficiently understood and does not need further generic expansion.

## FCB-015 interpretation refinement — 2026-12-31

The FortCheatManager array previously described as an MCP gameplay-handler registry is more precisely an Unreal **native-function lookup/binding table**. `FUN_00d47270` stores reflected function-name keys and native implementation pointers; `FUN_00d47c50`, in CoreUObject's `Class.cpp` binding path, matches the function name and installs the native pointer into the reflected function object at `+0x74`. This is not an inbound MCP request dispatcher.

Fortnite's `McpHeroAssignToBuilding` entry maps to native implementation `FUN_00a44130`, which reaches `FUN_00864400` and prepares an **outbound** MCP client operation using `McpClientCommandUrl` and operation `AssignWorkerToBuilding`. The two layers must remain distinct. Next investigate the indirect vtable call through offset `+0xD0` in `FUN_0091f790`; it is the current candidate edge between the prepared MCP operation and the concrete outbound request dispatch. Its implementation is not yet established.

Latest FCB-015 continuation — 2026-12-31: Listing in `FUN_0091f790` now shows the reflected-function invocation stage. The code prepares a parameter-data pointer, resolves a UFunction-like pointer through `FUN_00da3580` using `DAT_0318a424`/`DAT_0318a428`, then calls the object's virtual slot `+0xD0` with the resolved function and parameter pointer. This strongly matches Unreal `UObject::ProcessEvent(UFunction*, void*)`; the slot's exact symbol is not directly recovered. The local reflected MCP operation invocation is therefore identified, but its implementation-to-HTTP request edge and MCP base hostname remain unresolved. Next trace the reflected operation's concrete implementation toward the HTTP request builder/transport.

FCB-015 clarification — 2026-12-31: `FUN_00479c60` is only a generated reflected-name initializer: its visible body calls `FUN_00d0ac30(L"AssignWorkerToBuilding", 1, 1)` and returns. It is not the gameplay implementation or HTTP sender. The outbound path separately resolves a reflected function through `DAT_0318a424`/`DAT_0318a428` and invokes it on `EBX` through vtable slot `+0xD0` (strongly matching ProcessEvent). The actual UFunction object, owning class, and native implementation are still unknown. Next inspect Listing around `FUN_00479c60` to identify the ECX destination passed to the name-construction helper, then trace references to the two name globals.

Latest FCB-015 continuation — 2026-12-31: Listing confirms that `0x00479c60` initializes the reflected name `AssignWorkerToBuilding` into global storage beginning at `DAT_0318a424` via `FUN_00d0ac30`. A neighbouring generated initializer uses the same helper to initialize `ApplyAlteration` at `DAT_0318a41c`. The exact `DAT_0318a424`/`DAT_0318a428` pair is then passed by `FUN_0091f790` to `FUN_00da3580`, whose result is invoked through the object's virtual slot `+0xD0`. This directly links the initialized operation name to the reflected lookup/invocation sequence; it does not identify the implementation. Next inspect `FUN_00da3580` to verify its lookup target and return type. The MCP request's HTTP construction/send path and base hostname remain unresolved.

Latest FCB-015 continuation — 2026-12-31: `FUN_00da3580` is identified as a reflected-function lookup wrapper. It delegates to `FUN_00d4cd90(...,1)`, returns the pointer, and on lookup failure may log `Failed to find function %s in %s` from Unreal `ScriptCore.cpp`. In the call site, target object `EBX` is supplied in ECX, the `AssignWorkerToBuilding` name pair is supplied from `DAT_0318a424)/`DAT_0318a428`, and the returned UFunction-like pointer is passed to the object's virtual `+0xD0` call with prepared parameters. This strongly matches reflected function lookup followed by ProcessEvent-style invocation. The exact lookup symbol/search algorithm remains unverified. Next inspect `FUN_00d4cd90`. The downstream HTTP request construction/send and MCP base hostname remain open.
