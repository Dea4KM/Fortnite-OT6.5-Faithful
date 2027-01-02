# Fortnite OT6.5 Faithful

An owner-supplied-client preservation project focused on restoring Fortnite OT6.5 as a **faithful local single-player experience**. The intended result is a locally hosted game with normal profile persistence and progression—not a public server and not a pre-unlocked inventory.

## Start here

| Need | Open |
|---|---|
| Understand the project and current status | This page |
| Find a technical research record | [Documentation index](docs/README.md) |
| Review what happened, in order | [Scan and Build Log](docs/Scan-and-Build-Log.md) |
| Find generated scan outputs | [Reports catalogue](reports/README.md) |
| Find a PowerShell utility | [Tools catalogue](tools/README.md) |
| Read the current MCP/Ghidra investigation | [FCB-018 dossier](docs/Phase1-Profile-Query-Triggers-FCB-018.md) |

## Project target

The active target is the **main-root UE 4.12.0 / CL 2870186 / x86 client**, branch `++Fortnite+Release-Live`.

| Client layer | Engine build | PE architecture | Role |
|---|---|---|---|
| Main root | UE 4.12.0 / CL 2870186 | x86 | Active OT6.5 research target |
| Nested `.lysEB/Install` | UE 4.14.0 / CL 3240987 | x64 | Separate build layer; do not mix with the active target |

The main game PAK is `FortniteGame-WindowsClient.pak` (13,434,345,568 bytes). Its V3 index has been enumerated (42,280 entries); the footer/index SHA-1 check passed, and eight selected payloads were extracted and checked across FCB-008 and FCB-009. **This validates the index and selected files, not every PAK payload.**

The executable's filename contains `Win64`, but its PE header is x86. Use the verified PE architecture and build descriptor, not the filename or enclosing folder label, to identify the target.

## Project phases

The project is tracked across five phases. Status below distinguishes research from implementation.

| Phase | Scope | Current status |
|---|---|---|
| **1. Research** | Build/configuration, MCP service contract, client call paths, redirect feasibility, auth/profile startup, and gameplay-server feasibility | **Active — identity/profile triggers are partly mapped; clean-start ordering, MCP-to-HTTP transport, host selection, exact-build redirect, and gameplay feasibility remain open** |
| **2. Local Backend** | Local API/profile services, persistence, bootstrap routes | Not started |
| **3. Client Integration** | Verified client configuration/redirect and local-service integration | Not started |
| **4. Gameplay** | Mission hosting, game mode, AI, replication, objectives, and progression | Not started |
| **5. Polish** | Reliability, usability, documentation, and release preparation | Not started |

The 80% figure is a planning estimate from the 2027-01-01 checkpoint, not a measured completion metric. Phase 1 is **not complete**. Its remaining work is listed below.

## What has been established

### Client and packaged content
- The main and nested installations are separate builds; only the main-root CL2870186 x86 client is the active target.
- The main PAK index was listed and verified. Selected configuration, project/plugin descriptors, and the dedicated-map asset were extracted without modifying the original PAK.
- Packaged configuration declares MCP/profile, storefront, matchmaking, homebase/outpost, notification, and XMPP-related routes/settings.
- The project descriptor declares a `FortniteServer` `ServerOnly` module and server game-mode classes. A bounded full main-root PE inventory found no separately named FortniteServer executable/module manifest or server/game-mode identifiers in the scanned PEs. This is a bounded negative finding, **not proof that no reconstructable server code exists**.

### MCP and reflected operation path
- FCB-015 has identified Fortnite-specific client operations associated with `McpClientCommandUrl` and `McpDedicatedServerCommandUrl`, including `AssignWorkerToBuilding` and `ConsumeItems`.
- The action registration name `McpHeroAssignToBuilding` is associated with a wrapper that prepares an `AssignWorkerToBuilding` operation. These are distinct names observed at different layers; do not assume they are interchangeable.
- The `FortCheatManager` native-function registration/binding table has been examined. Its entries map a two-word function name to a native handler pointer. The CoreUObject binder searches that table and installs a matching function pointer. This is **Unreal native-function binding**, not an inbound MCP request queue.
- `FUN_0091f790` performs a reflected-function lookup and then invokes the target object's virtual slot `+0xD0`. The call layout strongly matches `ProcessEvent(UFunction*, Parameters)`; the concrete vtable implementation and target object's class remain to be verified.
- The direct connection from this Fortnite operation path to HTTP request construction/send remains unresolved.

### Identity and profile behavior (FCB-017 static review)

- `FUN_01e1df90` assembles form-encoded identity payloads for password, internal/external-auth, authorization-code, exchange-code, and refresh-token grant types, then appends `includePerms=true`. These branches do not establish which path executes at startup.
- `FUN_01e2bdb0` builds an `application/json` `BaseServiceMcp.QueryBackendVersion` request and identifies it in its log as an application-client request. `FUN_020397d0` consumes backend branch/build/changelist information in the completion path. `QueryGameBackendVersion` is a separate reflected-operation path.
- `FUN_01ed8970` processes full profile data including version, wipe number, stats, attributes, and items. `FUN_01edaf20` processes incremental changes for item add/remove, item attributes, stats, and item quantities. These routines show client-side in-memory profile processing, not durable disk persistence.
- `UMyTownManager::InitializeManagerForProfile` waits for McpProfile availability through callback/delegate handles. This is a dependency observation, not proof of the profile-fetch request or its ordering.
- Profile-side code conditionally selects `McpClientCommandUrl` or `McpDedicatedServerCommandUrl` and also contains a reflected call through virtual slot `+0xD0`. The branch meaning, receiver class, and connection to HTTP transport remain unresolved.
- FCB-018 traced two concrete profile-query triggers: `UFortMcpProfileWorld::BindToPlayerController` and an inventory `revision_outdated` recovery path both call `FUN_01ed6770`. The helper selects the client/dedicated MCP URL key and delegates to a query gate that tracks overlapping requests and checks MCP-object availability. This does not establish clean-start ordering or the HTTP send edge; see [FCB-018](docs/Phase1-Profile-Query-Triggers-FCB-018.md).
- Existing targeted exports also show a separate Fortnite MCP wrapper path: `FUN_008651e0` validates the nested context, creates the MCP callback wrapper, prepares `McpClientCommandUrl`, and delegates to `FUN_009702c0`, which performs reflected lookup and virtual `+0xD0` dispatch. This remains short of a proven HTTP send edge; FCB-018 records the new call path and the narrowed export targets.
- `FUN_00da4200` is a weak UObject-reference resolver; this refines the earlier broad exporter description. See [FCB-017](docs/Phase1-Identity-Profile-Deep-Dive-FCB-017.md) for scope and limitations.

### HTTP and local redirect
- The generic Unreal WinINet HTTP implementation, request URL storage/getter, SetURL path, verb setter, and ProcessRequest transport were identified.
- The Fortnite MCP base hostname has **not** been identified.
- FCB-016 documents a local `OnlineSubsystemMcp.BaseServiceMcp` redirect used by a related OT6.5 build. It has **not** been validated on the exact CL2870186 target. Any test must use a disposable client copy and a local HTTP logger only.



**Phase 1 checkpoint — 2027-01-01:** the private bulk Ghidra dataset is now available for dataset-driven function and call-edge analysis. The review refined the reflected-operation receiver chain: the `+0xD0` target is a nested pointer loaded through `[param_1+0x18]+0xb6c`, not proven to be the outer FortCheatManager receiver. This is a clarification, not a Phase 1 closure. The historical ~80% figure remains a planning estimate and has not been recalculated. See [FCB-015](docs/Ghidra-MCP-Call-Path-Analysis-FCB-015.md) and the [Scan and Build Log](docs/Scan-and-Build-Log.md).

**FCB-017 checkpoint — 2027-01-02:** the second read-only Ghidra export is now uploaded and verified in the private [Ghidra analysis repository](https://github.com/Dea4KM/Fortnite-OT65-Ghidra-Analysis) at commit [`753f9e8`](https://github.com/Dea4KM/Fortnite-OT65-Ghidra-Analysis/commit/753f9e83717a0fe8f21eb5d6f444824a607255ab). The commit contains 60 files: 15 function decompilations, 42 reference contexts, two indexes, and a summary (7,473 insertions). Selected review confirms identity grant-body variants, a BaseServiceMcp backend-version request/completion path, separate full and incremental profile-update handlers, profile-availability callbacks, and profile-side selection between client and dedicated-server MCP URL keys. These findings do not establish auth/profile startup order, the first unauthenticated request, the runtime base host, the concrete reflected-call receiver, durable local persistence, or the MCP-to-HTTP send edge. Raw decompilations remain private and are not copied into this repository. See [FCB-017](docs/Phase1-Identity-Profile-Deep-Dive-FCB-017.md).

**FCB-018 checkpoint — 2027-01-02:** read-only analysis of the existing private bulk call-edge export identified two profile-query triggers: player-controller/profile-world binding and the `revision_outdated` inventory recovery path. The profile query gate tracks overlapping requests and checks whether an MCP object is available. The profile helpers have no direct static call edge to the generic HTTP subsystem accessor in the reviewed call graph; virtual/delegate dispatch remains unresolved. This narrows the lifecycle but does not establish the first startup request, host value, or transport. See [FCB-018](docs/Phase1-Profile-Query-Triggers-FCB-018.md).

## Open work before Phase 1 can close

1. **Identify the operation object/class.** Trace the object passed through `FUN_0091f790` back to its creation/caller and establish its concrete class.
2. **Resolve the `+0xD0` virtual implementation and HTTP edge.** Map the concrete method for the operation object's vtable slot `+0xD0`, then follow the operation into request construction/transport. Do not equate reflected event invocation with a proven HTTP send.
3. **Verify local redirection on CL2870186.** Use a disposable copy, confirm the client sends only to `127.0.0.1`, and do not contact retired production endpoints.
4. **Establish auth/profile bootstrap.** Profile-query triggers are now partly mapped, but clean-start order remains unknown. Trace the first unauthenticated call and the minimum response fields for identity, backend-version, profile, catalog, and session stages.
5. **Close the gameplay/server feasibility assessment.** Distinguish what the client contains from what would need to be implemented locally for actual missions.

A working menu, login, profile response, or lobby is not proof of playable missions. API/profile emulation and authoritative gameplay simulation remain separate requirements.

## Repository layout

The current structure is intentionally conservative: the existing dossier, report, and script paths are retained so historical links and scan references continue to work. Use the index files for the logical grouping.

```text
Fortnite-OT6.5-Faithful/
├── README.md                         # Project landing page and live status
├── docs/
│   ├── README.md                     # Dossier index, grouped by workstream
│   ├── archive/
│   │   └── README-before-cleanup-2027-01-01.md
│   ├── Client-*.md                   # Baseline, build layers, module inventory
│   ├── Complete-MainRoot-*.md        # Full PE inventory
│   ├── Configuration-*.md            # PAK extraction and config triage
│   ├── External-OT65-Research-*.md   # External redirect research (FCB-016)
│   ├── FortniteServer-*.md           # Server feasibility investigation
│   ├── Ghidra-MCP-*.md               # MCP call-path / HTTP analysis (FCB-015)
│   ├── Phase1-*.md                  # Focused Phase 1 research records (including FCB-017)
│   ├── MCP-Client-*.md               # Client service-contract research (FCB-013)
│   ├── PAK-*.md                      # PAK listing, reader, extraction
│   ├── Static-Analysis-*.md          # Tool inventory (FCB-014)
│   ├── UnrealPak-*.md                # UnrealPak discovery and usage
│   └── Scan-and-Build-Log.md         # Append-only chronology
├── reports/
│   ├── README.md                     # Generated-report catalogue and rules
│   └── Fortnite-*                    # Sanitized reports and retained raw outputs
└── tools/
    ├── README.md                     # PowerShell script catalogue
    └── *.ps1                         # Reproducible inventory and inspection tools
```

No backend source tree exists yet. Add implementation directories only when Phase 2 begins and their purpose is established.

## Working and evidence rules

- Preserve the original client files. Conduct experiments against a separate workbench/disposable copy.
- Do not mix the UE 4.14.0 / CL 3240987 nested layer into the active UE 4.12.0 / CL 2870186 target.
- Bind local services to `127.0.0.1` by default.
- Keep profile/progression data local and preserve normal progression and validation.
- Keep observations, interpretations, hypotheses, and unresolved questions clearly separated.
- A dossier is the interpreted technical record; a generated report is the corresponding scan/output artifact; the scan/build log is the chronology.
- Preserve old results when corrected. Add a dated correction rather than silently rewriting history.
- Do not commit executables, PAKs, DLLs, cooked assets, Ghidra databases, saves, credentials, tokens, private account data, or personal absolute paths.
- Do not treat strings, config declarations, or a missing filename as proof of runtime behavior.

## Current working checkpoint

The direct superclass of `/Script/FortniteGame.FortCheatManager` is now established as `/Script/Engine.CheatManager`. The FortCheatManager superclass callback is `FUN_009548A0` (callee-entry stack `+0x34`); it calls `FUN_019F6CB0(L"/Script/Engine")`, which obtains the Engine `CheatManager` class pointer and returns it to `FUN_00D507B0` for parent assignment at virtual slot `+0x114`. The constructor chain also reaches the UObject base-constructor path, though two intermediate class names remain unknown. Next resume operational tracing at receiver vtable `+0xD0`, then connect the reflected operation to HTTP request construction/send. Incoming MCP request parser remains open. See [FCB-015](docs/Ghidra-MCP-Call-Path-Analysis-FCB-015.md), [FCB-018](docs/Phase1-Profile-Query-Triggers-FCB-018.md), its [evidence report](reports/Fortnite-Ghidra-MCP-Call-Path-Analysis-FCB-015-20261229.md), and [the scan/build chronology](docs/Scan-and-Build-Log.md).
