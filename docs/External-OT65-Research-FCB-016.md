# External OT6.5 Research and Local MCP Redirect — FCB-016

**Record ID:** FCB-016  
**Date:** 2026-12-29 (research time not recorded)  
**Status:** External research complete; target-build verification pending.  
**Primary target remains:** owner-supplied main-root UE 4.12.0 / CL 2870186 / x86 client.  
**Scope:** Public SDK documentation, public OT6.5 restoration research, and public MCP backend reference implementation. No local client files were changed, no binary was launched, and no retired production service was contacted.

## 1. Executive result

This research provides two actionable leads:

1. A public SDK declaration for FHttpRequestWinInet lists the exact method sequence SetVerb -> SetURL -> SetContent -> SetContentAsString -> SetHeader -> ProcessRequest. The target client's consecutive vtable functions from slot offset +0x24 through +0x38 line up with that sequence. Since neighboring target methods were independently identified from their data flow, LAB_0120cb20 is now a **high-confidence SetURL candidate**. Its own decompiler output still needs a corrected prototype/call-site check before declaring the field writes directly confirmed.

2. A public OT6.5 restoration project documents redirecting all MCP service URL templates to one chosen host with an added INI section:

~~~ini
[OnlineSubsystemMcp.BaseServiceMcp]
Protocol="http"
Domain="127.0.0.1:3551"
~~~

The project packages the setting in FortniteGame-WindowsClient_p.pak and reports that client startup requests reached its local backend directly. This offers a practical path that does **not** require recovering Epic's retired production hostname.

Neither result has yet been tested against this project's exact main-root CL2870186 build. The external restoration project documents a related but different OT6.5 build; no offsets, binaries, or implementation code are assumed portable.

## 2. Public FHttpRequestWinInet method declaration

The Ark Server API public SDK's UE.h declares FHttpRequestWinInet and lists the methods at source lines 1711–1777. In particular, lines 1751–1759 declare:

- SetVerb(FString*)
- SetURL(FString*)
- SetContent(TArray<unsigned char>*)
- SetContentAsString(FString*)
- SetHeader(FString*, FString*)
- ProcessRequest()

The target binary's vtable has the matching consecutive run:

| Target vtable offset | Target function | Cross-checked role | Assessment |
|---:|---|---|---|
| +0x24 | FUN_0120cc90 | SetVerb | Confirmed by writes to verb storage at +0x94/+0x98/+0x9C and by transport use as the WinINet method |
| +0x28 | LAB_0120cb20 | SetURL | High-confidence slot match; direct body/ABI confirmation still required |
| +0x2C | FUN_0120c730 | SetContent | Strong match to payload buffer setter at +0xDC/+0xE0/+0xE4 |
| +0x30 | LAB_0120c8a0 | SetContentAsString | Strong match: converts a UTF-16 string and copies it into the same payload buffer |
| +0x34 | FUN_0120ca70 | SetHeader | Strong match to string-key/string-value map insertion/update; exact header collection linkage remains to be confirmed |
| +0x38 | LAB_0120a5a0 | ProcessRequest | Confirmed by process diagnostics and call into the WinINet transport |

Separately, FUN_025b06c0 is the target's GetURL implementation; it reads URL pointer this+0x0C and UTF-16 length this+0x10. The transport ProcessRequest path consumes that same pair.

**Limit:** The public SDK is a third-party reverse-engineered SDK for another Unreal-based game, not official Epic source and not an exact-build symbol map for CL2870186. The confidence comes from the unusually close method order plus independently matching neighboring function bodies. The remaining confirmation is to fix the target function prototype/calling convention or inspect callers/assembly for LAB_0120cb20 and verify whether it writes the confirmed URL pair.

Source: https://arkserverapi.wiki/ase/_u_e_8h_source.html (class declaration and methods around lines 1711–1777).

## 3. Public OT6.5 MCP local redirect

The public ArielS-gif/Limbo restoration project's DEVLOG documents use of:

~~~ini
[OnlineSubsystemMcp.BaseServiceMcp]
Protocol="http"
Domain="127.0.0.1:3551"
~~~

Its explanation states that the BaseServiceMcp section sends every MCP service to one address. Its tools/build-patch-pak.js builds FortniteGame-WindowsClient_p.pak, using the game's own DefaultEngine.ini and changing the base service protocol/domain. The tool's documented default target is 127.0.0.1:3551. The DEVLOG reports that startup requests reached the backend directly without Fiddler or an HTTP proxy.

This changes the host-resolution requirement. The exact retired Epic hostname does not need to be recovered if this configuration override is honored by the target client. The target's FCB-010 configuration report already establishes that MCP route templates are relative paths, and its FCB-013 scan found BaseServiceMcp.QueryBackendVersion in the executable. However, the target's original DefaultEngine.ini filtered report does not list an existing [OnlineSubsystemMcp.BaseServiceMcp] section. Adding it is therefore a testable configuration override, not a feature already verified on CL2870186.

**Build distinction:** Limbo's DEVLOG describes an OT6.5 folder/build labelled 2252016-3240987 and a 32-bit UE4.12 client. This project's active target is independently verified as main-root UE4.12.0 / CL2870186 / x86; its nested .lysEB/Install is UE4.14.0 / CL3240987 / x64. These are not interchangeable. Reuse only the high-level configuration hypothesis and public research, not Limbo's offsets, binaries, or build-specific hooks.

Sources:
- https://github.com/ArielS-gif/Limbo/blob/main/docs/DEVLOG.md (configuration/Mercury notes around the MCP base-service redirect and patch-Pak name).
- https://github.com/ArielS-gif/Limbo/blob/main/tools/build-patch-pak.js (the public patch-Pak generator).
- https://github.com/ArielS-gif/Limbo (the project README and documented supported OT6.5 folder/build).

## 4. Public backend reference

The public vopswtf/Fortify-Alpha repository describes itself as an OT6.5 backend. Its route structure is directly relevant to FCB-010's discovered route templates:

- POST /fortnite/api/game/v2/profile/:accountId/:operationType/:operation handles client/dedicated profile operations.
- Account/OAuth routes support login and account resolution.
- Homebase and outpost routes provide profile views.
- World/session routes expose world info/validation and matchmaking/session operations.

It is a reference implementation, **not a drop-in backend**. Its own README says it uses MongoDB, skips the outpost mission, has incomplete outpost behavior, and is missing some MCP operations. It also notes the world-info dataset is newer than the intended client version. Use its route shapes and operation handlers as research/reference material, and verify schemas against this client's own configuration, binary strings, and observed requests before implementing equivalent behavior.

Sources:
- https://github.com/vopswtf/Fortify-Alpha
- Specific source files inspected through the public repository: src/routes/mcp.js, src/routes/account.js, src/routes/worlds.js, src/routes/session.js, and src/routes/misc.js.

## 5. Separate MCP backend from mission gameplay

The Limbo project notes that MCP/profile services and mission gameplay server logic are separate concerns. Its DEVLOG describes client-side work needed for mission world generation, game-mode setup, AI director, player inventory replication, and mission objective behavior. This is consistent with this project's own FCB-010/012 findings that the client contains many Zone gameplay classes and assets but no identified FortniteServer runtime module/binary.

Use the public project as a design/evidence reference only. Its exact addresses and hook points are build-specific and must not be copied to CL2870186.

## 6. Recommended next work

Phase 1 research has now produced enough evidence to begin Phase 2 (Local Backend). Remaining research should proceed narrowly in parallel.

1. **Controlled config redirect smoke test:** use a disposable copy/workbench of the main-root CL2870186 client. Build a FortniteGame-WindowsClient_p.pak containing the added BaseServiceMcp protocol/domain setting, pointed at a minimal local HTTP request logger on 127.0.0.1:3551. Verify that the client mounts the patch PAK and that a startup request arrives with a method and route. Do not modify the original PAK/client and do not contact any production endpoint.
2. **Close SetURL confirmation narrowly:** inspect LAB_0120cb20 with a SetURL(FString*)-equivalent prototype or inspect its callers/assembly to verify the URL pointer/length stores. Do not continue through arbitrary HTTP interface methods.
3. **Start local backend foundation:** once the redirect is proven, create a local server with request logging, health/version endpoints, account/OAuth scaffolding, profile persistence, and only the routes required by the client bootstrap. Keep player progression local and preserve profile validation/revision behavior.
4. **Use Fortify-Alpha selectively:** treat it as an operation/route reference, not a final solution. Do not copy its incomplete outpost/world data behavior uncritically.
5. **Keep gameplay separate:** after service bootstrap/profile flow works, address mission hosting, game mode, zone classes, mission generation, AI, inventories, replication, and objective progression as a separate gameplay milestone.

## 7. Evidence boundaries

- No local config patch, test PAK, local HTTP server, backend, or client launch was created/executed during this external research pass.
- No production MCP, SSO, XMPP, matchmaking, or Epic service was contacted.
- No claim is made that the redirect override has already worked on the exact CL2870186 target.
- No official Epic production hostname has been discovered or needs to be assumed.
- No proprietary client data, binary, PAK, DLL, save, credential, or personal path was uploaded.
