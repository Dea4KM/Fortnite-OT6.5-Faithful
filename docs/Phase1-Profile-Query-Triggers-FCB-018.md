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


## Follow-up — 2027-01-02: Existing-export call-edge refinement and focused xref export

This continuation uses only the already committed private Ghidra exports. No new Ghidra session, game process, or runtime request was executed.

### Confirmed wrapper paths

- `FUN_008651E0` checks the nested pointer at `[this+0x18]+0xb6c`, creates the existing callback wrapper through `FUN_00562D60(..., FUN_008636C0)`, prepares `McpClientCommandUrl`, and calls `FUN_009702C0`.
- `FUN_009702C0` independently prepares `McpClientCommandUrl`, copies supplied string-like operation data, resolves a reflected function through `DAT_0318B30C` / `DAT_0318B310`, and calls the receiver's virtual slot `+0xD0`. The shape is consistent with the previously documented ProcessEvent-style dispatch; receiver class and exact reflected name remain unresolved.
- `FUN_00A44720` calls `FUN_00865140` at `0x00A44734); `FUN_00865140` calls `FUN_01ED6770`, the known profile URL-key selector.
- `FUN_00A44740` calls `FUN_008651C0` at `0x00A44754); `FUN_008651C0` is a 21-byte function-index entry that calls `FUN_01ED5F70`. Its complete body/listing is absent from the current detailed export.
- `FUN_00A44760` calls `FUN_00DB0930` at `0x00A44793), `FUN_00DB0950` at `0x00A447AB`, `FUN_008651E0` at `0x00A447C6`, and `FUN_00C9CAD0` at `0x00A447D6`. The two string-like value helpers also appear in the previously reviewed `FUN_00A44130` wrapper. This establishes helper reuse, not the semantic meaning of the prepared values.

### Registration-name recovery

FCB-015 already records the full `LAB_00962820` FortCheatManager registration callback (291 named registrations) and identifies `FUN_0093A270` as the `/Script/FortniteGame.FortCheatManager` class accessor. The current private raw-export repository, however, retains only a 120-instruction context fragment for that label. The three candidate handler addresses `FUN_00A44720`, `FUN_00A44740`, and `FUN_00A44760` still lack a saved direct registration-name mapping.

A new read-only Ghidra script was added to the private analysis repository:

- [`OT65_FCB018_DispatchResolve.java`](https://github.com/Dea4KM/Fortnite-OT65-Ghidra-Analysis/blob/main/ghidra_scripts/OT65_FCB018_DispatchResolve.java)
- Private repository commit: `71f4811c56ad443b3f211a52cc0078741d803317`
- Script blob SHA: `08e24b72354890b079b54fe6e4959bbc3830e725`

The script is scoped to the missing dispatch functions (`FUN_01ED5F70`, `FUN_008651C0`, `FUN_01F2BE40`, `FUN_01F2C450`, `FUN_01F2C330`, `FUN_00565C00`, and their relevant wrappers/callers), references to the three candidate handler addresses, and xrefs for the reflected-name storage globals used by `FUN_009702C0`, `FUN_01EDF970`, and `FUN_00924710`. It also exports nearby instructions and source functions for each xref, which should expose registration name/handler pairs without re-exporting the complete 291-entry callback.

The script has been committed and fetched back for repository verification, but it has **not** been executed inside Ghidra. Its generated output and runtime compatibility therefore remain unverified.

### Interpretation boundary and status

The current evidence confirms more Fortnite-side MCP URL-key preparation and reflected dispatch structure. It does not show a direct call from these wrappers to `FUN_01205580`, the HTTP subsystem accessor, or to the WinINet transport. It also does not yet identify the three registered action names, the exact reflected name behind `DAT_0318B30C` / `DAT_0318B310), the profile request's concrete HTTP edge, or the effective MCP base URL.

Phase 1 remains active. Phase 2 Local Backend has not started; no backend routes or response contract have been invented.
