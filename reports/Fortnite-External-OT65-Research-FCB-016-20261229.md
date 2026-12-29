# FCB-016 — External OT6.5 Reference Research and Local MCP Redirect

- **Date:** 2026-12-29 (research time not recorded)
- **Status:** External research completed; local target validation pending.
- **Primary target:** Owner-supplied main-root UE 4.12.0 / CL2870186 / x86 client.
- **Scope:** Public FHttpRequestWinInet SDK declaration; public OT6.5 restoration notes and patch-Pak generator; public Fortify-Alpha backend routes.
- **Methods:** Web source review and read-only GitHub repository inspection. No local client scan/build/launch or external service request was performed.

## Findings

### A. Strong candidate for the missing SetURL method

A public SDK declaration for FHttpRequestWinInet lists the method sequence at UE.h lines 1751–1759:

SetVerb(FString*), SetURL(FString*), SetContent(TArray<unsigned char>*), SetContentAsString(FString*), SetHeader(FString*, FString*), ProcessRequest().

The target's vtable has a corresponding run at offsets +0x24 through +0x38:

| Offset | Target function | Candidate method |
|---:|---|---|
| +0x24 | FUN_0120cc90 | SetVerb |
| +0x28 | LAB_0120cb20 | SetURL |
| +0x2C | FUN_0120c730 | SetContent |
| +0x30 | LAB_0120c8a0 | SetContentAsString |
| +0x34 | FUN_0120ca70 | SetHeader |
| +0x38 | LAB_0120a5a0 | ProcessRequest |

The neighboring body implementations match their candidate methods: SetVerb updates the method buffer; SetContent copies a raw payload; SetContentAsString converts and copies a string into the same payload; SetHeader delegates to a key/value map update; ProcessRequest starts the request/transport. The target GetURL getter is independently confirmed at FUN_025b06c0, reading this+0x0C / this+0x10.

**Result:** LAB_0120cb20 is now a high-confidence SetURL candidate. Direct field-store proof is not yet captured because its current decompiler prototype/body representation is incomplete or misleading.

**Source:** https://arkserverapi.wiki/ase/_u_e_8h_source.html (FHttpRequestWinInet, lines 1711–1777).

### B. Local BaseServiceMcp redirect

The public Limbo OT6.5 restoration DEVLOG documents [OnlineSubsystemMcp.BaseServiceMcp] Protocol="http" Domain=... as a single host redirect for all MCP services. It identifies FortniteGame-WindowsClient_p.pak as the extra-Pak naming pattern and states that its patch generator uses the redirect; the DEVLOG reports startup requests reached the local backend directly without Fiddler or -httpproxy.

The public tools/build-patch-pak.js source adds the BaseServiceMcp Protocol/Domain keys and documents 127.0.0.1:3551 as the default local backend address.

**Result:** recovering the retired production MCP hostname may be unnecessary. A local override is a practical hypothesis, but it must be tested on a disposable copy of this project's main-root CL2870186 client. FCB-010's target DefaultEngine.ini report has no existing BaseServiceMcp section, so the test is of an added section, not confirmation of a pre-existing setting.

**Sources:**
- https://github.com/ArielS-gif/Limbo/blob/main/docs/DEVLOG.md
- https://github.com/ArielS-gif/Limbo/blob/main/tools/build-patch-pak.js

### C. Backend route reference

The public Fortify-Alpha repository describes an OT6.5 backend and exposes profile-operation, account, homebase/outpost, world, and matchmaking/session routes. Its README explicitly reports limitations: MongoDB dependency, skipped/incomplete outpost mission support, missing MCP operations, and a world-info dataset from a newer version.

**Result:** useful as a route/schema reference, not a complete backend to deploy unchanged.

**Source:** https://github.com/vopswtf/Fortify-Alpha

### D. Build compatibility limitation

The Limbo DEVLOG describes an older OT6.5 folder/build labelled 2252016-3240987 and a 32-bit UE4.12 client. This project's target is main-root UE4.12.0 / CL2870186 / x86; its nested .lysEB/Install is UE4.14.0 / CL3240987 / x64. These layers must not be conflated. No Limbo binary offsets, hooks, or binary artifacts are treated as transferable.

## Conclusion / next step

Phase 1 research has enough evidence to start Phase 2 (Local Backend). Next action is a controlled _p.pak config-redirect smoke test against a disposable copy of the exact CL2870186 target and a minimal local HTTP request logger. In parallel, confirm LAB_0120cb20 as SetURL via its callers or corrected prototype. After redirect verification, begin a local backend skeleton; keep mission/gameplay server work separate.

## Evidence limitations

- No local patch PAK or backend was built in this pass.
- No game client was launched.
- No retired Epic production service was contacted.
- No proprietary client assets or personal data were uploaded.
- The public SDK and restoration project are third-party references, not official Epic documentation for CL2870186.
