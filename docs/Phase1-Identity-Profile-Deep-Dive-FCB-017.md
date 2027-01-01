# FCB-017 — Phase 1 Identity and Profile Bootstrap Deep-Dive Export

**Status:** Raw export uploaded and independently verified in the private repository; selected identity, backend-version, profile-update, and MCP-routing functions/context semantically reviewed. Startup order and transport closure remain open.  
**Run date:** 2027-01-01 (Tallinn local date).  
**Export folder label:** `phase1-deepdive-20270101-223348`.  
**Active client:** Main-root Fortnite OT6.5 client, UE 4.12.0 / CL 2870186 / x86.  
**Program language:** `x86:LE:32:default`.  
**Tools:** Ghidra 12.2; Amazon Corretto OpenJDK 25.0.5.1; read-only script `OT65_Phase1_DeepDiveExport.java`.

## Objective

Create a focused second-hop export around identity operations, backend-version negotiation, FortMcp/McpProfile initialization, and reflected MCP service names. The goal is to make the auth/profile bootstrap sequence reviewable without exporting or modifying the full client program.

This record documents the completed export run only. It does **not** claim that the exported decompilations have been semantically reviewed.

## Export scope

### Function targets

| Address | Investigation purpose |
|---|---|
| `0x0084e810` | MCP operation receiver/object lookup helper called by `FUN_00864400` |
| `0x0084e300` | Companion MCP operation data lookup |
| `0x00562d60` | MCP request/callback object factory |
| `0x007a0db0` | FortMcp/profile bootstrap candidate |
| `0x007a3900` | FortMcp/profile bootstrap candidate |
| `0x00da4200` | Global UObject/context accessor |
| `0x01e1df90` | Identity request-payload helper referenced by VerifyAuth |
| `0x01e2bdb0` | BaseServiceMcp QueryBackendVersion request path |
| `0x020397d0` | QueryBackendVersion completion callback |
| `0x021bc870` | QueryGameBackendVersion path |
| `0x006fba90` | McpProfileSys class/module reference path |
| `0x01edaf20` | McpProfileSys profile-initialization candidate |
| `0x01ed8970` | McpProfileSys profile-initialization candidate |
| `0x0070e290` | FortMcp profile-initialization candidate |
| `0x007a69a0` | UMyTownManager profile-availability check |

### Reflected/string reference targets

| Address | Target |
|---|---|
| `0x027204e0` | `McpClientCommandUrl` |
| `0x02668be0` | `McpDedicatedServerCommandUrl` |
| `0x0318a424`, `0x0318a428` | Reflected MCP name components |
| `0x02e7718c` | `OnlineIdentity.CreateAccount` |
| `0x02e99d3c` | `OnlineIdentity.Login` |
| `0x02e7a768` | `OnlineIdentity.RefreshAuth` |
| `0x02ea6af0` | `OnlineIdentity.VerifyAuth` |
| `0x02e84938` | `OnlineIdentity.QueryLoggedInUserInfo` |
| `0x02e893dc` | `OnlineIdentity.QueryLoggedInUserMetaData` |
| `0x02e91e70` | `OnlineIdentity.QuerySSODomains` |
| `0x02e95734` | `OnlineIdentity.QueryExternalAuths` |
| `0x02ea23bc` | `OnlineIdentity.GenerateExchangeCode` |
| `0x02e84af0` | `BaseServiceMcp.QueryBackendVersion` |
| `0x02fcd55c` | `QueryGameBackendVersion` |
| `0x02e80ab4` | `OnlineCatalogService.QueryCategories` |
| `0x02e99e14` | `OnlineCatalogService.QueryOffers` |
| `0x02e8ee04` | `OnlineCatalogService.QueryCurrencies` |
| `0x02e9fffc` | `OnlineCatalogService.QueryItems` |

## Run result

The Ghidra console reported:

- 15 function targets requested.
- 15/15 decompilation successes.
- 0 decompilation failures.
- 0 targets without a defined function.
- 19 reference targets requested.
- 19/19 reference targets had cross-references.
- 42 reference-context rows exported.
- No program modifications were made.

The output directory reported by Ghidra was the folder label above. The console result establishes export completion and target/reference coverage; it does not, by itself, establish what each function does.

## Evidence custody and upload status

The raw export is stored in the private repository [Fortnite-OT65-Ghidra-Analysis](https://github.com/Dea4KM/Fortnite-OT65-Ghidra-Analysis), under `phase1-deepdive-20270101-223348/`.

**Upload verified on 2027-01-02:**
- Private `main` commit: [`753f9e83717a0fe8f21eb5d6f444824a607255ab`](https://github.com/Dea4KM/Fortnite-OT65-Ghidra-Analysis/commit/753f9e83717a0fe8f21eb5d6f444824a607255ab).
- The owner's local push output showed the local `HEAD` and remote `refs/heads/main` resolving to the same full commit SHA, and a clean `main...origin/main` working tree.
- The GitHub commit was independently fetched and its changed-file list contained exactly 60 files: 15 function decompilations, 42 reference-context files, two CSV indexes, and `SUMMARY.txt`.
- The commit reports 7,473 insertions and no deletions.
- The export summary, both indexes, and selected function/reference-context contents were fetched from the private repository for review.
- No proprietary executable, PAK, DLL, Ghidra project/database, save, credential, token, or personal absolute path was added to this public repository. Raw function exports remain private.

**Historical status snapshot — 2027-01-01:** When this dossier was first created, the private repository was still at `a88afd85a37add2bfebb5803754d6faa0b3aa04f`, and the deep-dive folder was absent. The upload-pending statement and upload instructions below were accurate at that earlier checkpoint; they were superseded by the verified 2027-01-02 push above. This history is retained rather than erased.

## Selected semantic review — 2027-01-02

The following findings come from the uploaded decompilations and disassembly reference contexts. They are static observations; they do not establish that every branch executes during startup or that a corresponding server is still available.

### Identity grant payload construction

`FUN_01e1df90` assembles form-encoded identity grant bodies. Its observed branches include:
- Epic password grant: `grant_type=password` with username and password fields.
- Internal external-auth grant: `grant_type=external_auth`, `external_auth_type=internal`, and an external-auth token.
- Authorization-code grant: `grant_type=authorization_code` with a code.
- Exchange-code grant: `grant_type=exchange_code` with an exchange code.
- Refresh-token grant: `grant_type=refresh_token` with a refresh token.
- A further external-auth branch accepts an external-auth type and token.

The function appends `&includePerms=true` to the constructed body. This establishes the helper's supported payload shapes, not which branch is used in a fresh launch, nor the order of CreateAccount, Login, RefreshAuth, and VerifyAuth.

The selected reference contexts also confirm code references to the reflected names `OnlineIdentity.CreateAccount`, `OnlineIdentity.Login`, `OnlineIdentity.RefreshAuth`, and `OnlineIdentity.VerifyAuth`. Those xrefs identify call-site references; they do not establish a complete identity state machine or startup sequence.

### Backend-version negotiation paths

`FUN_01e2bdb0` is the `BaseServiceMcp.QueryBackendVersion` request path. It checks a readiness predicate, prepares a callback, builds an `application/json` request with a `Content-Type` header, and logs that it started the request "as application client."

`FUN_020397d0` is the selected completion handler. Its diagnostic reports the MCP game backend branch, build number, and changelist consumed by the callback.

`FUN_021bc870` is a separate `QueryGameBackendVersion` reflected-operation path. It lazily creates/caches a reflected function object and invokes a virtual method at slot `+0xF0`. The two operation names and paths should not be conflated. These observations do not reveal the active backend hostname or prove the exact HTTP transport edge.

### Full and incremental profile processing

`FUN_01ed8970` handles a full profile update. The decompilation reads profile JSON fields including `version`, `wipeNumber`, `stats`, `attributes`, and `items`; it traverses and resolves item data, updates profile-side structures, and logs completion/timing information. The code is consistent with rebuilding or replacing in-memory profile state from a full update.

`FUN_01edaf20` handles incremental profile changes. Observed change types include:
- `itemAdded` and `itemRemoved`;
- `itemAttrChanged`;
- `statModified`;
- `itemQuantityChanged`.

The handlers read fields such as `itemId`, `attributeName`, `attributeValue`, `name`, `value`, and `quantity`, update item/stat structures, and invoke profile or notification callbacks. This is evidence of client-side application of profile deltas. Neither function proves disk persistence or the design of a local save system.

### McpProfile availability and object lookup

`FUN_007a69a0` is identified by its embedded `UMyTownManager::InitializeManagerForProfile` diagnostic. It checks for the relevant game/profile objects, clears and registers delegate/callback handles when the profile is not yet available, and otherwise can log that it is "still no McpProfile." This demonstrates a profile-availability dependency in MyTownManager initialization; it does not identify which network request obtains the profile.

`FUN_006fba90` is a constructor-like routine associated with `/Script/McpProfileSys` and creates several subobjects. `FUN_0070e290` references the same script module. This supports the presence of a dedicated profile-system module and constructor path, but not its full startup order.

A prior exporter label described `FUN_00da4200` as a global UObject/context accessor. Inspection refines that: it validates a weak UObject reference's index/serial and object flags against the global object array, then returns the object or null. It is a weak-reference resolver, not itself proof of a global game-context accessor. `FUN_007a0db0` separately obtains an object through a caller object's virtual slot `+0x80` and verifies that the resolved object belongs to `/Script/FortniteGame`.

### Profile-side MCP URL selection and reflected dispatch

The reference context for `FUN_01ed6770` shows a conditional choice between `McpDedicatedServerCommandUrl` and `McpClientCommandUrl`. The branch tests a byte at offset `+0x3C` in the object referenced by `[this+0xA4]`. the two branches pass different flag values to `FUN_00565c00` and then call `FUN_01ed6530`. The meaning of the flag and the runtime routing conditions remain unresolved.

The reference context for `FUN_01edf970` shows the client URL key being prepared, a reflected function being resolved through `FUN_00da3580`, and a call through the receiver's virtual slot `+0xD0`. This is a second profile-side reflected-dispatch example. It does not identify the concrete receiver class or prove that this dispatch reaches the HTTP request/transport layer.

The previously reviewed `FUN_0091f790` path likewise invokes virtual slot `+0xD0` after reflected-function lookup on a nested object. The receiver's concrete type and the MCP-operation-to-HTTP edge remain open.

## Updated open questions

1. What is the actual order and triggering condition for CreateAccount, Login, RefreshAuth, VerifyAuth, backend-version queries, and profile retrieval on a clean client start?
2. Which request is the first unauthenticated bootstrap request, and what minimum response fields are required for each startup stage?
3. What object/class receives the reflected calls at vtable slot `+0xD0`, and which concrete implementation does that slot resolve to?
4. How do the reflected MCP dispatchers connect to HTTP request construction and the WinINet transport?
5. What supplies the runtime values for the client and dedicated-server MCP base URLs?
6. Which profile-update results are persisted, where, and by what client-side save mechanism? The inspected handlers alone show in-memory processing, not durable storage.
7. Can a redirect be verified on the exact CL2870186 client using a disposable copy and a local-only HTTP logger?

## What the export and selected review establish

**Established by the Ghidra run and repository verification:** all 15 selected function targets were successfully decompiled; all 19 selected string/reference targets had cross-references; 42 reference-context rows were emitted; Ghidra reported no program modifications; and the 60-file raw export was pushed and verified at the private commit recorded above.

**Established by the selected static review:** the examined code contains several identity grant-body formats, a BaseServiceMcp backend-version request/completion path, separate full and incremental profile update handlers, a MyTownManager dependency on McpProfile availability, and profile-side conditional selection between client and dedicated-server MCP URL keys. A profile-side reflected dispatcher also invokes a receiver's virtual slot +0xD0. The earlier object-flow analysis still shows the corresponding FUN_0091f790 receiver is a nested pointer, not proven to be the outer FortCheatManager handler object.

**Not established:** the order or startup triggers of CreateAccount/Login/RefreshAuth/VerifyAuth; the first unauthenticated bootstrap request; the minimum profile/catalog/backend-version/session response set; the complete FortMcp/McpProfile initialization sequence; the runtime source/value of the MCP base URLs; the concrete receiver class and implementation at virtual slot +0xD0; a complete MCP-operation-to-HTTP/WinINet send edge; durable local profile persistence; or runtime behavior on the local client.

The xref presence of a reflected operation name is not proof of when that operation is called. The profile update handlers demonstrate client-side state processing, not by themselves a persistent save format. No game execution, live network request, redirect test, or external-service test was performed during this export/review.

## Next steps

1. Trace the concrete `+0xD0` receiver class/implementation and connect the reflected dispatcher to the HTTP request and WinINet send path.
2. Establish the clean-start identity and profile request order, including the first unauthenticated bootstrap call and required response fields.
3. Find the runtime source of the MCP client and dedicated-server base URL values.
4. Determine whether and how the profile data handled by the full/delta update routines reaches durable local storage.
5. Keep the exact-build CL2870186 redirect test isolated to a disposable client copy and a local HTTP logger. No retired production endpoint should be contacted.

## Related records

- [FCB-013 — MCP Client Service Contract](MCP-Client-Service-Contract-FCB-013.md)
- [FCB-015 — Ghidra MCP Call-Path Analysis](Ghidra-MCP-Call-Path-Analysis-FCB-015.md)
- [FCB-016 — External OT6.5 Research and Local MCP Redirect](External-OT65-Research-FCB-016.md)
- [Scan and Build Log](Scan-and-Build-Log.md)
