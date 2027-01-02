# FCB-018 — Profile Query Triggers and HTTP Consumer Call-Graph Triage

**Date:** 2027-01-02  
**Workstream:** Phase 1 — Profile bootstrap, MCP dispatch, and transport  
**Status:** Read-only review completed; Phase 1 remains active  
**Target:** Main-root UE 4.12.0 / CL 2870186 / x86 client

## Goal

Use the existing private Ghidra bulk export to identify concrete triggers for the profile-query helper, classify the surrounding profile lifecycle, and test whether the profile path has a direct static-call edge to the generic HTTP subsystem.

## Evidence and procedure

Source material is the private repository [Fortnite-OT65-Ghidra-Analysis](https://github.com/Dea4KM/Fortnite-OT65-Ghidra-Analysis), using the bulk-export dataset introduced at commit [0cfda289f1da757bb121629be679e61402119df4](https://github.com/Dea4KM/Fortnite-OT65-Ghidra-Analysis/commit/0cfda289f1da757bb121629be679e61402119df4) and the currently verified deep-dive repository state at commit [753f9e83717a0fe8f21eb5d6f444824a607255ab](https://github.com/Dea4KM/Fortnite-OT65-Ghidra-Analysis/commit/753f9e83717a0fe8f21eb5d6f444824a607255ab).

The review fetched and filtered all 17 direct-call-edge CSV parts (743,767 rows), checked the three function-index parts, and inspected the existing decompilations for FUN_007c20b0, FUN_007c2600, FUN_01ed6770, FUN_01ed6530, FUN_01edcc70, FUN_01edf970, FUN_01ed5f70 call-edge records, and related profile functions. This is analysis of already-exported material, not a new Ghidra export or a new runtime test.

No game process was launched. No PAK, INI, executable, or client file was modified. No production service was contacted.

## Verified observations

### 1. Profile-world binding invokes the profile-query helper

FUN_007c2600 contains the diagnostic identifying its path as ProfileWorld::BindToPlayerController. It handles an existing inventory/reinitialization condition, updates the profile-world state, and directly calls FUN_01ed6770 at call site 0x007c26a1.

This establishes that binding the profile world to a player controller is one concrete trigger for the profile-query helper. It does not establish that this is the first request on a clean boot.

### 2. Inventory revision recovery can also invoke the profile-query helper

FUN_007c20b0 contains the source diagnostic UFortMcpProfileWorld::BatchUpdateInventory_Completed and checks for the string revision_outdated. In the branch that handles the matching condition, it performs local inventory/profile-world work and calls FUN_01ed6770 at 0x007c2358.

This establishes a second, recovery-oriented trigger associated with an outdated inventory revision. It is not evidence of the initial startup sequence.

### 3. FUN_01ed6770 selects a URL key, then delegates to FUN_01ed6530

The decompilation shows a branch on a byte read from the object reached through this+0xA4, at offset +0x3C:

- One branch prepares McpClientCommandUrl with the selector argument 0, then calls FUN_01ed6530.
- The other prepares McpDedicatedServerCommandUrl with selector argument 1, then calls FUN_01ed6530.

The meaning of the byte and the runtime circumstances selecting either route remain unknown. The function prepares/selects the URL-key path; it does not itself show the final hostname, request object, or WinINet send.

### 4. FUN_01ed6530 gates profile-query activity

The decompilation exposes two relevant guards:

- It tracks in-flight profile activity at object offset +0xBC and has a path for overlapping attempts, with a diagnostic that the later request will be handled when the previous call completes.
- It checks an MCP-related pointer at object offset +0xA0. When that field is null, it logs “Unable to query profile due to no Mcp”, updates request state, and routes through completion/callback handling rather than demonstrating a successful request.

When the MCP pointer is present, the function creates/captures callback-related state through FUN_01f2be40 and continues into additional helper/delegate paths. The actual request operation is not resolved in the exported decompilation.

### 5. Completion handling is separate from request construction

FUN_01edcc70 contains OnQueryProfileComplete diagnostics for both success and failure, including HTTP status and an error-code string. It decrements the in-flight profile-query counter and notifies registered callbacks/delegates.

This is evidence for a profile-query completion path. It does not identify which concrete HTTP request object or transport delivered the result.

### 6. A second profile-side reflected dispatch remains unresolved

The bulk call-edge index records FUN_01ed5f70 calling FUN_01edf970 at 0x01ed5f83 and FUN_01ed6770 at two later call sites (0x01ed5fb8 and 0x01ed5fed). FUN_01edf970 prepares McpClientCommandUrl, resolves a reflected function using the name pair at DAT_0327794c / DAT_03277950, and invokes a receiver's virtual slot +0xD0 with a parameter structure.

The identity of that reflected function name and the concrete receiver class/vtable remain unresolved. The direct-call graph alone cannot identify the target behind the virtual call.

### 7. Profile-response parsing is not the same as profile fetching

FUN_01eda0d0 reads profileRevision, profileChangesBaseRevision, and profileChanges, and branches on fullProfileUpdate versus incremental change processing. Its direct-call record includes a call to FUN_01ed6770 at 0x01eda998.

This places a profile-query helper call in a profile-revision/change-processing function. It is a response/revision-handling clue, not proof of initial bootstrap order.

### 8. Static call edges do not yet bridge profile queries to WinINet

Across the full 743,767-row direct-call index, the examined profile helpers FUN_01ed6770, FUN_01ed6530, and FUN_01edf970 do not have a direct call edge to FUN_01205580, the generic HTTP subsystem accessor. This is a bounded static-call finding only: virtual calls, function pointers, delegate/task execution, and reflection are outside the coverage of direct-call edges.

The same index shows a direct HTTP-subsystem consumer cluster in OnlineIdentityMcp code, including already-reviewed identity/auth builders. This supports keeping identity transport and profile transport as separate traced paths until the missing edge is demonstrated. Sharing the engine HTTP subsystem does not prove that the profile request uses the same direct call sequence.

## Interpretation

The review identifies two concrete profile-query triggers: player-controller/profile-world binding and an inventory revision recovery path. It also narrows the profile-query lifecycle: client-versus-dedicated URL-key selection, in-flight request gating, an MCP-object availability check, and completion callbacks.

It does **not** establish the clean-start request order, the first unauthenticated request, the actual URL host/value, a concrete MCP-profile-to-HTTP request edge, or durable local persistence. The profile query must not yet be treated as a fully specified Phase 2 API contract.

## Remaining work and next targeted export

The next Ghidra export should be limited to the unresolved junctions rather than another broad scan:

1. Export the complete decompilation and Listing for FUN_01ed5f70 and FUN_008651c0; include the call-site/register context that supplies the object used by FUN_01edf970.
2. Export FUN_01f2be40 and FUN_01f2c450 with entry Listing and callers. FUN_01ed6530 calls FUN_01f2be40 at 0x01ed65de; the current export does not include those function bodies.
3. Export FUN_00565c00 and the relevant call-site Listing in FUN_01ed6770 to determine how the McpClientCommandUrl / McpDedicatedServerCommandUrl keys are resolved.
4. Resolve the name initializer/references for DAT_0327794c and DAT_03277950, then identify the concrete receiver class and the implementation behind its vtable slot +0xD0.
5. Separately identify the exact CL2870186 configuration/default source and effective value for the selected MCP base URL before attempting a disposable-copy redirect test.

Phase 1 remains active. Phase 2 Local Backend has not started; no backend routes or response contract have been invented from these unresolved paths.

## Related records

- [FCB-015 — Ghidra MCP call-path analysis](Ghidra-MCP-Call-Path-Analysis-FCB-015.md)
- [FCB-017 — Identity/profile bootstrap deep-dive](Phase1-Identity-Profile-Deep-Dive-FCB-017.md)
- [FCB-016 — External OT6.5 research and local MCP redirect](External-OT65-Research-FCB-016.md)
- [Scan and Build Log](Scan-and-Build-Log.md)
