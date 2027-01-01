# FCB-015 — Targeted Ghidra MCP Call-Path and HTTP Transport Triage

- **Date:** 2026-12-29 (exact session time was not captured)
- **Status:** Partial static-analysis result; targeted Fortnite MCP-related paths and the generic WinINet HTTP implementation were inspected. The MCP base hostname remains unresolved.
- **Target:** Main-root Fortnite OT6.5 client only — UE 4.12.0 / CL 2870186 / `++Fortnite+Release-Live`.
- **Executable identity:** `FortniteClient-Win64-Shipping.exe`, PE x86, 50,140,608 bytes, SHA-256 `FF41A6CFEB4FD6E72959D9FDF3BA9E031259832432713E12B21CF3F2E4C528A6`.
- **Analysis tool:** Ghidra 12.2; Amazon Corretto OpenJDK 25.0.5.1.2 (64-bit).
- **Evidence source:** Owner-operated Ghidra import metadata, Symbol Tree import list, references, Listing excerpts, and Decompiler output transcribed in the project conversation. The Ghidra project database and proprietary executable are not included in this repository.
- **Safety:** Static/offline inspection only. No Fortnite executable was launched, no production service was contacted, and no game binary, PAK, DLL, cooked asset, save, credential, or Ghidra project database was uploaded.

## 1. Executive result

This pass advances FCB-013 from printable-string review into targeted reverse engineering.

**Established:**
1. The inspected executable is the pinned 32-bit x86 UE 4.12.0 / CL 2870186 client.
2. The string `McpClientCommandUrl` is used by a Fortnite-specific reflected operation identified as `AssignWorkerToBuilding`.
3. The string `McpDedicatedServerCommandUrl` is used by a Fortnite-specific reflected operation identified as `ConsumeItems`.
4. `ConsumeItems` is used both by a cheat-labelled operation (`Cheat Consume Items`) and by the ability account-cost task `UFortAbilityTask_CommitAccountCosts` (`Commit Ability ...`).
5. The ability-cost callback contains an explicit MCP synchronization failure diagnostic and a conditional `ClientForceProfileQuery` dispatch after a successful response.
6. The executable imports WinINet HTTP APIs. A decompiled engine function with embedded source path `Engine/Source/Runtime/Online/HTTP/Private/Windows/HttpWinInet.cpp` calls `InternetConnectW`, `HttpOpenRequestW`, and `HttpSendRequestW`.
7. The generic HTTP implementation parses a URL with `InternetCrackUrlW`, extracts a hostname string, and supplies that string to `InternetConnectW`.

**Not established:**
- The actual MCP REST hostname/base URL.
- The runtime value of either MCP URL property.
- A direct call/reference edge connecting the inspected Fortnite MCP dispatchers to this particular `FHttpRequestWinInet` path.
- Whether all HTTP requests use WinINet or whether another transport/backend is selected in some contexts.
- A complete login/SSO/bootstrap sequence or the minimum services required for offline startup.

The correct present conclusion is therefore: **Fortnite-specific MCP request paths and Unreal's WinINet HTTP transport have both been identified, but their exact URL-population and call-chain linkage is still being traced.**

## 2. Ghidra environment and import

The owner reported:
- JDK installation discovered at the standard Amazon Corretto 25 directory; `java -version` reported OpenJDK `25.0.5.1` / Corretto `25.0.5.1.2`.
- Ghidra 12.2 launched successfully from an extracted user Tools folder.
- The main client executable imported as `Portable Executable (PE)`, language `x86:LE:32:default`, compiler `windows`, processor `x86`, little-endian, 32-bit addresses.
- Ghidra import metadata reported the exact expected executable SHA-256 and product version `4.12.0-2870186+++Fortnite+Release-Live`.
- The first Auto Analysis attempt failed with Java heap exhaustion in Ghidra's `AddressTableAnalyzer` / `AddressSet` handling. The owner relaunched with a 15 GB GUI heap on a system reporting 31.8 GB RAM.
- A later Auto Analysis summary showed a PDB lookup warning: `FortniteClient-Win32-Shipping.pdb` could not be found. The embedded PDB GUID was `b8fa728c-65aa-4cf3-a059-6a88111bbf4a`, age 1. The warning means matching debug symbols were unavailable; it does not invalidate the PE import.
- No final analysis statistics or PDB file were supplied. This report does not claim that every possible analysis pass completed without any other warning.

The 15 GB heap assignment was made through the launching PowerShell process and is temporary. A Windows restart/new PowerShell session requires setting it again if needed.

## 3. Fortnite-specific MCP-labelled paths

### 3.1 Client configuration path — `McpClientCommandUrl`

- String address shown in Ghidra: `0x027204e0`.
- The owner supplied a references list containing approximately 60 PUSH references; one inspected site is `0x00864547`.
- The inspected caller is `FUN_00864400`.
- That function validates a hero and a building type, creates a callback-bearing object through `FUN_00562d60`, associates `McpClientCommandUrl` through `FUN_00565c00`, then dispatches through `FUN_0091f790`.
- The reflected function-name globals passed by `FUN_0091f790` are `DAT_0318a424` and `DAT_0318a428`.
- A separate registration wrapper at `0x00479c60` calls the Unreal name-registration helper with the literal `AssignWorkerToBuilding`; the same registration code references `DAT_0318a424`.
- The inspected operation is therefore associated with the reflected function name **`AssignWorkerToBuilding`**.

The helper `FUN_00565c00` copies/initializes a UTF-16 string in an object. Its decompiled body does not itself resolve a hostname or perform HTTP.

The callback supplied to the object is `FUN_008636c0`. Its failure branch contains the literal `MCP request failed VERSION=%s`. Its success branch proceeds into additional Fortnite-specific handling, including `FUN_00866020`; the full semantics of that response branch were not established in this pass.

### 3.2 Dedicated-server configuration path — `McpDedicatedServerCommandUrl`

- String address shown in Ghidra: `0x02668be0`.
- The owner supplied 15 references.
- `FUN_00917f50` initializes a structure and associates the literal `McpDedicatedServerCommandUrl`.
- `FUN_00924710` is a parallel reflected dispatch helper. It looks up function-name globals `DAT_0318a6f4` and `DAT_0318a6f8`, then invokes the reflected function through an indirect object call at offset `+0xD0`.
- A registration wrapper at `0x0047a7a0` calls the Unreal name-registration helper with `ConsumeItems`; its code references `DAT_0318a6f4`.
- The dedicated-server dispatcher is therefore associated with reflected function name **`ConsumeItems`**.

Two callers were identified:

**A. Cheat-labelled caller — `FUN_00865d10`**
- Creates a callback-bearing object with callback `FUN_008636c0`.
- Associates `McpDedicatedServerCommandUrl`.
- Prepares one or four entries depending on an input parameter.
- Builds the operation label `Cheat Consume Items`.
- Calls `FUN_00924710` to dispatch `ConsumeItems`.

This is explicitly labelled as a cheat operation and must not be used as ordinary progression or inventory-grant logic.

**B. Ability account-cost caller — `FUN_0056aed0`**
- The decompiler output contains the source-path marker `FortniteGame/Source/FortniteGame/Private/Abilities/Tasks/FortAbilityTask_CommitAccountCosts.cpp`.
- It gathers account-cost-related data from the active ability/effect context.
- When there are costs to commit, it creates a callback-bearing object with callback `FUN_005830b0), associates `McpDedicatedServerCommandUrl`, constructs a label beginning `Commit Ability `, and dispatches through `FUN_00924710`.
- This ties `ConsumeItems` to the ability account-cost flow, not only to cheat/developer code.

### 3.3 Ability-cost response and profile synchronization

The callback `FUN_005830b0` has two broad response paths:

- On failure (`*param_2 == 0`), it can log: `UFortAbilityTask_CommitAccountCosts failed for ability %s on player %s with error %s, MCP is out of sync!` and calls `FUN_00572580`.
- On success, after object-validity checks, it conditionally calls `FUN_00920c90`, then calls `FUN_00572640).

The reflected function identified behind `FUN_00920c90` is **`ClientForceProfileQuery`**, registered through a wrapper at `0x0047a2c0). The observed dispatch is conditional on the callback's owner/object checks. The name strongly indicates a profile refresh/query notification, but this pass did not follow that operation all the way to an HTTP endpoint.

The completion handler `FUN_00572640` logs a warning if items were consumed but the ability has disappeared: `... consumed items for ability %s and player %s but ability is gone! Player has lost resources.` The failure-side handler `FUN_00572580` has a corresponding failure diagnostic. No refund implementation was identified in these two handlers; absence here does not prove a refund cannot occur elsewhere.

## 4. Generic Unreal WinINet HTTP implementation

### 4.1 Imported APIs

The owner inspected Ghidra's Import Symbol Tree and reported these relevant imports.

**WININET.DLL**
- `InternetOpenW`
- `InternetConnectW`
- `InternetCrackUrlW`
- `HttpOpenRequestW`
- `HttpSendRequestW`
- `HttpQueryInfoW`
- `InternetReadFile`
- `InternetCloseHandle`
- `InternetQueryOptionW`
- `InternetSetOptionW`
- `InternetGetLastResponseInfoW`
- `InternetSetStatusCallbackW`
- Other supporting connection functions.

**WS2_32.DLL**
- Socket lifecycle and I/O functions including `socket`, `connect`, `bind`, `listen`, `send`, `recv`, `getaddrinfo`, `select`, and WSA event functions.

The presence of Winsock imports does not establish that the MCP REST path uses raw sockets. WinINet calls are independently demonstrated below.

### 4.2 `FHttpRequestWinInet` transport

- The actual `InternetConnectW` call site shown by Ghidra is `0x0120df64), inside `FUN_0120dc60`.
- The decompiled function contains the embedded engine source path `Engine/Source/Runtime/Online/HTTP/Private/Windows/HttpWinInet.cpp` and diagnostics referring to starting an HTTP request, headers, `InternetConnect failed`, `HttpOpenRequest failed`, and `HttpSendRequest failed`.
- `FUN_0120dc60` obtains a wide-character host string through `FUN_01206ef0`, then passes that string to `InternetConnectW`. The same function creates a request using `HttpOpenRequestW) and sends it using `HttpSendRequestW).
- `FUN_01203480` invokes `InternetCrackUrlW` on the request URL and parses extra information beginning with `?`, splitting query text using `&` and `=`.
- `FUN_01206ef0` copies a wide-character string from fields at offsets `+0x20` and `+0x24` of the URL-related structure passed to it. In the inspected transport caller, the returned string becomes the hostname argument supplied to `InternetConnectW).
- The request-processing routine at `0x0120a5a0` has diagnostics such as `Http disabled. Skipping request`, `No URL was specified`, and `URL ... is not a valid HTTP request`; it parses the URL and then calls `FUN_0120dc60`.
- The request-object virtual table begins at `0x02b02228). Its entry at `0x02b02260) points to `LAB_0120a5a0` (offset `+0x38) from the table base. The owner supplied the table contents and constructor/destructor decompilation:
  - `FUN_012023c0` assigns `PTR_FUN_02b02228` to the object.
  - `FUN_01202d30` contains the diagnostic `Destroying FHttpRequestWinInet` and closes WinINet handles.
- This is strong evidence for an Unreal `FHttpRequestWinInet)-style transport.

### 4.3 What is still missing

The generic WinINet transport is established, but the currently inspected evidence does **not** show the exact caller/factory chain that takes the Fortnite `McpClientCommandUrl` or `McpDedicatedServerCommandUrl` property, forms a complete URL, creates this WinINet request object, and sends it.

Consequently:
- Do not claim that the specific `InternetConnectW` call at `0x0120df64) is proven to carry the `ConsumeItems` or `AssignWorkerToBuilding` request.
- Do not treat a hostname found in unrelated XMPP, SSO, analytics, purchase-flow, certificate, or generic HTTP code as the MCP host.
- The actual MCP hostname/base URL remains unresolved.

## 5. Generic helpers we can stop following

The following functions were examined mainly to understand the earlier call chain. They are not themselves the MCP hostname resolver:

- `FUN_00565c00`: UTF-16 configuration-key/object string initialization/copy helper.
- `FUN_00da3580` and `FUN_00d4cd90`: Unreal reflected function lookup path; the former reports `Failed to find function %s in %s`.
- `FUN_00d0ac30` and `FUN_00d09c40`: Unreal name construction/registration path consistent with FName-style lookup.
- `FUN_00da02d0`: UObject array serial-number allocation/lookup logic.
- `FUN_0064f6d0`, `FUN_00568bd0`, and `FUN_01202d30`: cleanup/destruction routines.
- `FUN_00562d60`: creates an object and stores a supplied callback; this is useful for understanding request-object setup but is not a hostname resolver.
- `FUN_012074f0` and `FUN_01206c70`: both copy strings from indexed 0x20-byte records into outputs. Their exact public method semantics were not proven. The earlier suggestion that `FUN_01206c70) is definitively an HTTP-header accessor should be treated as unverified.

## 6. Current evidence map

| Layer | Established evidence | Remaining gap |
|---|---|---|
| Packaged config | MCP route templates are relative paths; `DefaultPlatformService=MCP` (FCB-010) | Base host/config source |
| Fortnite MCP-labelled caller | `AssignWorkerToBuilding` with `McpClientCommandUrl`; `ConsumeItems` with `McpDedicatedServerCommandUrl` | Complete URL population and transport call edge |
| Gameplay/service semantics | Ability cost calls `ConsumeItems`; callback logs MCP out-of-sync and may dispatch `ClientForceProfileQuery` | Full request/response payload schema and endpoint |
| Generic HTTP transport | WinINet imports, URL parsing, hostname extraction, connect/open/send functions | Tie the specific MCP call into this transport |
| Runtime | Not tested | No runtime traces, no live or local request capture |
| Local backend | Not started | Implement only after service contracts are better understood |

## 7. Recommended next actions

Avoid continuing through arbitrary Unreal helper functions. Use the following short, evidence-driven sequence:

1. **Inspect `FUN_01205c00`**, the next unclassified method in the `FHttpRequestWinInet` virtual table. Determine whether it sets the full URL or handles a different request property. Do not assume its role from table order alone.
2. If it is not the URL setter, inspect the adjacent methods `FUN_01206850` and `FUN_01206710` only as needed; annotate writes to the request object's URL pointer/length fields.
3. Find cross-references/callers to the HTTP request constructor/factory, especially the allocation path leading to `FUN_012023c0`. Trace the caller that receives an `IHttpRequest`/request object from the engine HTTP module.
4. In parallel, return to `McpClientCommandUrl` and `McpDedicatedServerCommandUrl` consumers and inspect the property/config lookup path (including `FortMcpConfig` and the relevant OnlineSubsystemMcp source markers). The goal is to establish where the base address is supplied or composed.
5. Join the MCP-specific URL producer to the generic HTTP request factory/setter and then verify the host and route composition. Keep MCP REST, SSO/auth, XMPP, analytics, and purchase-flow hosts separate.

Do not contact retired production endpoints. Do not upload the Ghidra database or proprietary game files. Do not implement QA cheat/grant operations as normal progression.

## 8. Related records

- FCB-010 configuration and module triage: `docs/Configuration-and-Module-Triage-FCB-010.md`.
- FCB-012 complete main-root PE inventory: `docs/Complete-MainRoot-Binary-Inventory-FCB-012.md`.
- FCB-013 MCP string/service-contract investigation: `docs/MCP-Client-Service-Contract-FCB-013.md`.
- FCB-014 static-analysis tool inventory and installation guidance: `docs/Static-Analysis-Tool-Inventory-FCB-014.md`.
- Chronological record: `docs/Scan-and-Build-Log.md`.

---

**Decision:** Research phase remains in progress (late Phase 1 of 5). The investigation has materially narrowed the relevant call paths, but the MCP base hostname and direct MCP-to-WinINet call linkage are still unresolved. Local API backend and gameplay server work have not started.


## Follow-up — 2026-12-29: URL getter confirmed

A continued Ghidra session examined additional entries in the `FHttpRequestWinInet` virtual-function table. The key result is a direct confirmation of the raw URL field layout:

- `FUN_025b06c0`, the first vtable entry at `0x02b02228`, reads the string length from object offset `+0x10` and the UTF-16 string pointer from `+0x0C`. It allocates a copy, copies the string, and returns the copied string together with the length. This is the URL getter.
- `FUN_012033b0` is the cancellation path. Its diagnostic calls the object's first virtual method and logs the returned value using `Canceling Http request. %p url=%s`. This independently supports the getter's URL interpretation.
- The `ProcessRequest` implementation at `LAB_0120a5a0` also reads the same pointer/length pair. Therefore offsets `+0x0C` and `+0x10` are now confirmed as the raw request URL pointer and length, not merely a working hypothesis.

Other inspected methods were classified conservatively:

- `FUN_01205c00` iterates the collection at `+0xA0` and formats entries as `name: value` strings for a downstream helper; this is header enumeration/formatting, not URL assignment.
- `FUN_01207760` copies a UTF-16 member at `+0x94` with length at `+0x98`. In the transport path this member corresponds to the HTTP method passed to `HttpOpenRequestW`; this is separate from the URL field.
- `FUN_01206710` reads the 4-byte value at `+0xE0`; property semantics remain unknown.
- `FUN_01206510` returns the address `this + 0xDC`; property semantics remain unknown.
- `FUN_0120a2c0` returns the address `this + 0xF0`; property semantics remain unknown.
- `FUN_01206850` constructs the string `Content-Type` and passes it to a virtual call. Its complete semantic role remains unverified.
- `FUN_01203250` is a scalar deleting destructor that calls `FUN_01202d30` and conditionally frees the allocation.

**Still unresolved:** no setter/writer for offsets `+0x0C` and `+0x10` has been identified. No MCP base hostname or direct MCP-dispatcher-to-this-WinINet-instance link has been established. The next investigation should target remaining request-interface methods and locate stores to both URL fields, then trace the request factory/caller that supplies the value. Do not infer the host from unrelated URL, XMPP, SSO, or certificate strings.


## Follow-up — 2026-12-29: HTTP verb setter identified

The next inspected virtual method, `FUN_0120cc90` (vtable entry at offset `+0x24`), is a setter for the request's HTTP verb string. It accepts a string-like structure through `param_2` and copies its UTF-16 contents into the request object:

- destination pointer/member: `this + 0x94`;
- input string pointer: `param_2[0]`;
- input string length: `param_2[1]`;
- destination length: `this + 0x98`;
- destination capacity: `this + 0x9C`.

When the incoming length differs from the stored capacity, and storage is required, the method resizes the destination buffer before copying. It then writes the new length to `+0x98` and capacity to `+0x9C`. This pairs with `FUN_01207760`, which reads the string at `+0x94` / length at `+0x98`; the transport path passes that member as the HTTP method to `HttpOpenRequestW`. The identification as the HTTP verb setter is therefore supported by both the setter's field writes and the transport consumer.

This method does **not** write the confirmed raw URL fields at `+0x0C` / `+0x10`. The next vtable entry, `LAB_0120cb20` at offset `+0x28`, is the next candidate to inspect for URL assignment. Its role remains a hypothesis until its body or cross-references establish it.

The MCP base hostname and direct link from a Fortnite MCP dispatcher to this particular WinINet request remain unresolved.


## Follow-up — 2026-12-29: vtable entry at +0x28 remains unresolved

The function at vtable entry `LAB_0120cb20` (object vtable offset `+0x28`) was inspected. Its visible body:

- calls `FUN_012028e0(param_1)` and passes the returned value to `FUN_01203140`;
- performs cleanup/free operations on several stack-local values;
- calls `FUN_006ebab0(0)` and `FUN_025f3ac8()`;
- contains no visible direct store to request-object offsets `+0x0C` or `+0x10`.

This is **not identified as the URL setter**. The purpose of this method remains unresolved because the semantics of `FUN_012028e0` and `FUN_01203140` have not yet been established, and the decompiler output includes stack locals whose initialization/ownership is not clear from this function alone.

**Next targeted inspection:** examine `FUN_012028e0` first, because it receives `param_1` from this vtable method. Determine whether it reads the request URL, constructs a temporary URL-related object, or performs another operation. Do not infer the meaning from the vtable slot alone. The raw URL writer at `+0x0C` / `+0x10` remains unidentified; MCP base hostname and direct MCP-to-WinINet linkage remain unresolved.


## Follow-up — 2026-12-29: temporary string-backed structure initializer

The helper `FUN_012028e0`, called by the vtable method `LAB_0120cb20`, was inspected. Its decompiler signature is `undefined4 *__thiscall FUN_012028e0(undefined4 *param_1, undefined4 *param_2)`. The visible body:

- allocates/copies a UTF-16 string from the source structure (`param_2[0]` pointer, `param_2[1]` length) into the destination structure;
- stores the string pointer, length, and capacity in destination members `param_1[0..2]`;
- clears `param_1[3]` and zeroes a following 0x3c-byte region beginning at `param_1 + 4`;
- initializes additional state fields, including `param_1[0x1d] = 0xffffffff`.

This is consistent with initialization of a temporary string-backed parsing/state structure. It is not evidence that the HTTP request object's raw URL fields at `+0x0C` / `+0x10` are written: the function's destination is a separate structure, and the calling method's stack temporaries/thiscall argument mapping should be resolved before assigning a stronger semantic label. No claim is made that the copied input string is the final MCP URL.

**Next targeted inspection:** examine `FUN_01203140`, the immediate consumer in `LAB_0120cb20`. Determine whether it parses or transforms this temporary string-backed structure, and whether it returns/produces any request URL data. The actual writer of request-object offsets `+0x0C` / `+0x10` remains unidentified. MCP base hostname and direct MCP-to-WinINet linkage also remain unresolved.


## Follow-up — 2026-12-29: temporary structure copy/reset helper

The immediate consumer `FUN_01203140` from the `LAB_0120cb20` branch was inspected. It copies a string-backed structure from `param_2` to `param_1`: it resizes the destination buffer when needed, copies the UTF-16 data, updates destination length/capacity (`param_1[1]` and `param_1[2]`), clears `param_1[3]`, calls `FUN_00d060d0()`, and zeroes a following 0x3c-byte region beginning at `param_1 + 4`.

Together with `FUN_012028e0`, this indicates that the inspected `LAB_0120cb20` branch is manipulating/initializing a temporary string-backed structure. Neither inspected body demonstrates a write to the HTTP request object's confirmed raw URL members at `+0x0C` / `+0x10`. The branch is therefore not presently useful for locating the request URL setter and should not be pursued further without a new cross-reference.

**Next direction:** stop expanding this temporary-structure branch. Continue with the remaining HTTP request vtable methods, beginning with `FUN_0120c730` (vtable offset `+0x2C`), and classify its actual field reads/writes. The goal remains to identify a method that writes both the URL pointer and length on the request object. The MCP base hostname and direct MCP-dispatcher-to-WinINet linkage remain unresolved.


## Follow-up — 2026-12-29: HTTP request content buffer and string-to-map methods

### Content buffer

`FUN_0120c730` (vtable entry `+0x2C`) copies a supplied variable-length buffer into the request object's storage tuple:
- `this+0xDC`: destination buffer pointer;
- `this+0xE0`: current size;
- `this+0xE4`: allocated capacity.

This pairs with `LAB_01206510` (returns the address `this+0xDC`) and `FUN_01206710` (reads `this+0xE0`). The field's exact semantic role is not independently proven by the setter alone.

`LAB_0120c8a0` (vtable entry `+0x30`) accepts a UTF-16 string-like input, passes it through `FUN_00ca16a0`, then copies a converted temporary buffer into the same `this+0xDC` storage using `this+0xE0` as the copy size. Together, the two methods are strongly consistent with the HTTP request content methods `SetContent` and `SetContentAsString`, respectively. Exact conversion behavior, output encoding, and full API naming are not proven by these bodies alone. Neither method writes the raw URL fields `+0x0C` / `+0x10`.

### String-to-string map operation

`FUN_0120ca70` (vtable entry `+0x34`) is a thin wrapper that delegates to `FUN_006d6320` with its arguments packaged in local storage. The helper clones two string-like values, hashes the first string with `FUN_00555cc0`, searches for an existing key, replaces an existing pair when found, or inserts a new entry into a hash bucket. Existing key/value allocations are freed before replacement. This is consistent with a generic string-to-string map add/update operation.

Because the containing object is `FHttpRequestWinInet` and the class has a separately observed header collection at `+0xA0` that is enumerated by `FUN_01205c00`, the wrapper is a strong candidate for the HTTP header setter (`SetHeader`). This remains a structural interpretation rather than a proven recovered symbol: the exact relationship between the wrapper's arguments and the `+0xA0` collection should be confirmed by cross-references/callers.

### Current boundary and next phase

These findings extend the request object's interface map but do not identify a URL setter. Confirmed raw URL storage remains pointer `this+0x0C` and UTF-16 length `this+0x10`, read by `FUN_025b06c0` and consumed by `ProcessRequest`. No inspected method in this continuation writes those fields.

The immediate research priority is no longer to enumerate generic interface methods indiscriminately. Search the complete program for writes/references to the specific offsets `+0x0C` and `+0x10` relative to the request object, inspect any candidate writer, then trace its callers back to the MCP URL producer. The MCP base hostname and direct MCP-dispatcher-to-WinINet linkage remain unresolved.


## Follow-up — 2026-12-29: public interface cross-check for SetURL

FCB-016 compared the target vtable against a public SDK declaration of FHttpRequestWinInet in UE.h. That declaration lists SetVerb, SetURL, SetContent, SetContentAsString, SetHeader, and ProcessRequest consecutively (source lines 1751–1759). In the target vtable, the corresponding consecutive entries are FUN_0120cc90 at slot offset +0x24, LAB_0120cb20 at +0x28, FUN_0120c730 at +0x2C, LAB_0120c8a0 at +0x30, FUN_0120ca70 at +0x34, and LAB_0120a5a0 at +0x38. The already examined function bodies agree with SetVerb, SetContent, SetContentAsString, SetHeader, and ProcessRequest. Therefore LAB_0120cb20 is now a **high-confidence SetURL candidate** by interface slot and surrounding method agreement.

This is cross-build third-party SDK corroboration, not an Epic source drop for the exact CL2870186 executable. The LAB_0120cb20 decompiler body and inferred prototype have not yet been resolved enough to claim direct observation of writes to this+0x0C / this+0x10. Next, correct its prototype to the equivalent of SetURL(FString*) or inspect call sites/assembly to verify its parameter and field effects. Do not continue arbitrary vtable enumeration.

FCB-016 also identifies a documented OT6.5 configuration redirect: a public restoration project's patch-Pak tool adds [OnlineSubsystemMcp.BaseServiceMcp] Protocol="http" Domain="<host:port>", routing all MCP service URL templates to a chosen local endpoint. The original CL2870186 DefaultEngine.ini report does not list this section, but the client includes BaseServiceMcp.QueryBackendVersion and uses relative MCP route templates; support for an appended section is plausible and testable. This means Epic's retired production hostname is not a necessary prerequisite if the local redirect works. The published redirect procedure is from a related but different OT6.5 build, so test it on a disposable CL2870186 copy and do not transfer the external project's addresses or binaries.


## 9. Follow-up — 2026-12-29: SetURL and HTTP subsystem initialization

### SetURL direct dataflow

The owner supplied the Listing excerpt for LAB_0120cb20. The key instructions are:

~~~asm
0120cb34  MOV EAX,dword ptr [ESP + 0x90]
0120cb3c  MOV ESI,ECX
0120cb3e  LEA ECX,[ESP + 0x4]
0120cb42  PUSH EAX
0120cb43  CALL FUN_012028e0
0120cb48  PUSH EAX
0120cb49  LEA ECX,[ESI + 0x0C]
0120cb4c  CALL FUN_01203140
~~~

ECX is preserved as the request object's this pointer. The explicit string argument is read from the stack and copied to a temporary structure by FUN_012028e0. The returned structure is then copied into the member at this+0x0C by FUN_01203140. That helper updates the string pointer, length, and capacity.

This confirms LAB_0120cb20 as SetURL. The URL member is an FString-style triplet at this+0x0C (pointer), this+0x10 (length), and this+0x14 (capacity). This supplements the already confirmed URL getter and ProcessRequest consumer.

### HTTP subsystem initializer

FUN_0120e600 initializes the HTTP subsystem object. The owner-provided decompilation shows it:
- stores the object pointer in DAT_03238e14;
- writes 0x40000 at object offset +0x24 (semantics unresolved);
- calls FUN_012079f0 (semantics unresolved);
- attempts an alternate allocation/initialization via FUN_01201ff0 when DAT_03166d7c is nonzero;
- otherwise, or if the factory field at +0x08 remains null, allocates 0x2C bytes and constructs the request factory with FUN_01202360;
- reads HTTP configuration values from the HTTP section.

Observed config defaults passed into the readers: HttpTimeout=300.0, HttpConnectionTimeout=-1.0, HttpReceiveTimeout=-1.0, HttpSendTimeout=-1.0, HttpMaxConnectionsPerServer=16, bEnableHttp=true, bUseNullHttp=false, and HttpDelayTime=0. These values can be overridden by configuration; effective runtime values have not been measured.

FUN_01202360 installs factory vtable 0x02b020dc. Its virtual factory method at 0x02b02118 (FUN_01203830) selects a request implementation using bUseNullHttp (param_1+0x29) and DAT_03166d7c: Null/alternate branches call FUN_01202760 or FUN_012020a0; the branch where bUseNullHttp is false and DAT_03166d7c is false constructs the WinINet implementation using FUN_012023c0. The meaning of DAT_03166d7c and the alternate implementations remains unresolved, so the active runtime implementation must not be assumed.

### Next inspection

Inspect References To FUN_0120e600 to identify the module owner/initializer. Then trace the Fortnite MCP/BaseServiceMcp path into this request factory. The MCP base hostname and direct MCP-to-HTTP-factory call edge remain unresolved.

No local client launch, PAK/config modification, network traffic, or proprietary-file upload occurred during this step.


## 10. Follow-up — 2026-12-29: HTTP subsystem global accessor

The owner-provided decompilation of FUN_01205580 returns DAT_03238e14. When it is null, the function calls FUN_00d0ab40 with DAT_02af81a8 and then calls FUN_01482670 before returning the global pointer. This is consistent with a lazy subsystem accessor/initializer sequence. The exact meanings of FUN_00d0ab40 and FUN_01482670, and the identity of DAT_02af81a8, remain unresolved.

This remains an engine-level HTTP subsystem access point. It does not by itself establish an MCP request caller. Next inspect FUN_01482670 and classify the registration/module-loading path. No local client, config, PAK, or network activity was performed.


## 11. Follow-up — 2026-12-29: HTTP subsystem accessor's registry lookup

The owner-provided decompilation of FUN_01482670 shows a generic keyed lookup pattern: call FUN_00d02550, test for an existing entry with FUN_00d03e30, conditionally obtain a managed/reference-counted object through FUN_00d040a0, then obtain a pointer with FUN_00d03110 and release the temporary reference. The function returns the pointer produced by FUN_00d03110.

This is consistent with a synchronized registry or module-interface lookup, but the helper functions have not been independently identified. Do not call it definitively an Unreal module-manager operation yet.

FUN_01205580 calls FUN_00d0ab40(&DAT_02af81a8,1,1) before FUN_01482670 when the HTTP subsystem global is null, then returns DAT_03238e14. This suggests a registration/lookup sequence for the HTTP subsystem accessor. The identity of DAT_02af81a8 and the registry key/arguments remain unresolved.

Next inspect FUN_00d03110, the helper producing the returned pointer. No local launch, config/PAK changes, or network activity occurred.


## 12. Follow-up — 2026-12-29: registry entry lookup helper

The owner-provided decompilation of FUN_00d03110 shows a synchronized keyed lookup. It calls FUN_00ca2ec0, uses FUN_0137a4e0 to resolve an index from the supplied key, accesses a registry table at object offset +0x0C with 0x18-byte entries, and calls FUN_00cac450 before returning. On a miss it zeros the output pair. On a hit it copies two fields from the stored object and increments the reference count associated with the second field.

This strongly supports a registry lookup returning a managed/reference-counted object pair. The exact key type, registry semantics, and lock helper identities remain unverified. The Ghidra prototype/call argument rendering should be treated cautiously until the key arguments are checked.

Next inspect FUN_0137a4e0, which resolves the supplied key to a table index. This remains generic HTTP subsystem access/registration; it does not yet establish a Fortnite MCP request edge. No client launch, config or PAK change, or network activity occurred.


## 13. Follow-up — 2026-12-29: two-part registry hash lookup

The owner-provided decompilation of FUN_0137a4e0 shows a hash-table lookup over a pair of 32-bit key components. It hashes the sum of the two values, masks by bucket-count-minus-one, follows a linked chain of 0x18-byte entries, compares both key fields, and returns the matching entry index or -1. The bucket array is selected from inline storage at param_1+0x0C or an external pointer at param_1[0x0D]. The next-chain index is at entry offset +0x10.

The key layout is compatible with an Unreal FName-like comparison-index/number pair, but its actual type is unconfirmed. The guard comparing param_1[1] and param_1[0x0B] also remains unexplained. This function establishes the registry's lookup mechanism, not the identity of the registered module.

Next inspect the Listing data and references for DAT_02af81a8, passed by FUN_01205580 to FUN_00d0ab40 before FUN_01482670. That may reveal the HTTP subsystem's registration descriptor or key. If it is not self-describing, inspect FUN_00d0ab40. Do not label the pair as FName without confirming its construction/type.


## 14. Follow-up — 2026-12-29: references to DAT_02af81a8

The owner-provided References To list for DAT_02af81a8 contains 21 references, concentrated in the 0x0120xxxx HTTP implementation. References include the lazy accessor FUN_01205580, neighboring subsystem functions, request creation and WinINet transport functions such as FUN_0120dc60. The Listing currently shows only the first byte, 0x48 ('H'), as undefined data.

This is consistent with a shared HTTP-related constant or descriptor, and it could be the start of a string such as "HTTP", but a single byte is not enough to identify its contents, encoding, terminator, or type. It is not yet confirmed as the module name or MCP service identifier.

Next inspect 16–32 consecutive bytes at 0x02af81a8 in the Bytes window and determine whether they form a defined ASCII/UTF-16 string or another data structure. Do not assign a string type based on the first byte alone. No local execution, config/PAK changes, or network activity occurred.


## 15. Follow-up — 2026-12-29: HTTP subsystem name literal identified

The owner-provided bytes at DAT_02af81a8 begin 48 54 54 50 00, confirming the ASCII string "HTTP" followed by a null terminator. The subsequent bytes begin a UTF-16-like sequence of spaces and "%s", followed at offset +0x18 by an ASCII path-like byte sequence "D:\\Bui...". The latter bytes appear to be neighboring data, but exact data-item boundaries have not been established; do not combine them into one string or structure based on this excerpt.

FUN_01205580 passes DAT_02af81a8 to FUN_00d0ab40 with arguments 1,1 before calling FUN_01482670 when the HTTP subsystem pointer is null. Combined with the 21 references concentrated in the HTTP implementation, this strongly supports the literal "HTTP" as the subsystem/module identifier used by this accessor path. The semantics of FUN_00d0ab40 and the exact registry key type remain unresolved.

Next inspect FUN_00d0ab40 to establish what it does with the "HTTP" identifier and two arguments. No local execution, config/PAK change, or network activity occurred.

## 16. Follow-up — 2026-12-29: HTTP name construction call-site ABI

The owner-provided Listing around FUN_01205580 shows an 8-byte stack local reserved with SUB ESP,0x8, then ECX set to ESP. The caller pushes two integer 1 values and the pointer to DAT_02af81a8 (whose bytes confirm the string "HTTP"), then calls FUN_00d0ab40. That helper's output parameter writes two 32-bit fields, with the string parsed/resolved through the global name table. The output pair is strongly consistent with an Unreal FName (name index plus number/suffix), and the caller explicitly constructs this pair from "HTTP".

FUN_01482670 is called immediately afterward while the 8-byte local remains allocated. No further explicit stack arguments are pushed at this second call, so its ABI mapping remains unresolved. Its decompilation consumes two key values in registry operations, consistent with the just-created pair, but the actual register/stack mapping must be proven from its entry instructions. One pushed 1 may be an extra/unused parameter in the current FUN_00d0ab40 prototype; verify stack offsets rather than assuming.

Next inspect the entry Listing for FUN_01482670 and the instructions following the FUN_00d0ab40 call, preserving register and stack context. Do not edit function prototypes until the ABI is clear. No client launch, config/PAK changes, or network activity occurred.


## 17. Follow-up — 2026-12-29: HTTP subsystem registry-key ABI confirmed

The owner-provided entry Listing for FUN_01482670 shows that it reads two incoming stack arguments and forwards them to FUN_00d03e30, with the registry object in ECX. The current Ghidra prototype for FUN_01482670 displays no parameters, but the assembly disproves that prototype.

The caller FUN_01205580 reserves an 8-byte local, passes its address in ECX to FUN_00d0ab40, and supplies the "HTTP" string plus two integer 1 arguments. FUN_00d0ab40 writes two 32-bit name fields to that local. The caller then invokes FUN_01482670 with no intervening stack adjustment, leaving that two-word local in the callee's two argument positions; after return it clears the local with ADD ESP,8. This establishes that FUN_01482670 consumes the two-word name key constructed from "HTTP".

The chain is now: construct "HTTP" name pair -> pass pair to FUN_01482670 -> forward both words to FUN_00d03e30 for registry lookup/check. The key is strongly identified as an Unreal FName-style pair and the registry use is supported by direct caller/callee Listing dataflow. Exact source-level symbol/class names remain unknown. The additional pushed 1 and complete FUN_00d0ab40 ABI are not yet fully reconciled.

Next inspect FUN_00d03e30, which receives the registry object in ECX and the two name-key words on the stack. No local execution, config/PAK modification, or network activity occurred.


## 18. Follow-up — 2026-12-29: HTTP registry entry state check

The owner-provided decompilation of FUN_00d03e30 shows a keyed registry test. It receives the registry object plus the two 32-bit key components, searches under a lock via FUN_0137a4e0, obtains the wrapper/object pointer from entry offset +0x08, and tests the stored object's field at +0x1C. Its return value preserves the other upper bits but normalizes the low byte to 0 when no entry exists or the field is zero, and to 1 when the entry exists and the field is nonzero. FUN_01482670 consumes the result as a char and branches on zero/nonzero.

This is consistent with a registry presence/readiness predicate for the "HTTP" name key. The field at object +0x1C is not semantically identified; do not call it a loaded/initialized flag as a confirmed fact.

When the check is false, FUN_01482670 calls FUN_00d040a0, then later calls FUN_00d03110 to retrieve a managed/reference-counted object pair. This resembles a module/subsystem resolution path, but the exact class and source-level symbols remain unknown.

Next inspect FUN_00d040a0, the conditional helper called when the HTTP entry check returns false. Preserve the relevant Listing/caller context due to the incomplete current prototype for FUN_01482670. No client launch, config/PAK change, or network activity occurred.


## 19. Follow-up — 2026-12-29: conditional registry-resolution wrapper

The owner-provided decompilation of FUN_00d040a0 shows a thin wrapper: call FUN_00ca23e0, forward the first three arguments plus both the address and value of a local fourth argument to FUN_00d040d0, then return param_1. The meanings of FUN_00ca23e0 and the argument roles remain unresolved. The current Ghidra prototype/call mapping should be checked against Listing before assigning source-level semantics.

The substantive work is in FUN_00d040d0. Next decompile that helper and inspect its entry Listing if necessary. No local execution, config/PAK modification, or network activity occurred.


## 20. Follow-up — 2026-12-29: ModuleManager static module-loading path identified

The owner-provided decompilation of FUN_00d040d0 contains embedded source and diagnostics identifying it as Unreal Core ModuleManager code. The source path embedded in the binary is Engine/Source/Runtime/Core/Private/Modules/ModuleManager.cpp. Its diagnostic strings mention the absence of a module's StaticallyLinkedModuleInitializers function and failure of InitializeModule when it returns a null pointer.

The function searches the module registry, reuses an existing initialized module when available, otherwise looks up the static initializer, invokes it to obtain a module interface, stores that interface in a reference-counted wrapper, invokes a virtual method at offset +0x04 consistent with the startup callback, notifies FUN_01e6f740, and returns the interface. Missing static initializer and null InitializeModule result set distinct failure codes (1 and 4 in this build's observed flow).

This strongly matches Unreal FModuleManager's static module-loading / load-with-failure-reason path. The exact original symbol name is not recovered.

The "HTTP" name key previously constructed in FUN_01205580 is therefore being used to retrieve/load the statically linked HTTP module. The HTTP module initializer previously inspected at FUN_0120e600 installs the HTTP subsystem pointer, constructs its request factory and reads [HTTP] settings.

Next pivot away from generic ModuleManager helpers: inspect FUN_01480040, which calls the HTTP module accessor FUN_01205580 at 0x01480622 and 0x01480C3C. Determine whether this caller belongs to Fortnite's service/MCP path and whether it connects route construction to request creation. Its role is not assumed until decompiled. No local execution, config/PAK change, or network activity occurred.


## 21. Follow-up — 2026-12-29: FUN_01480040 is AnalyticsET, not MCP

The owner-provided decompilation of FUN_01480040 contains source paths in Engine/Source/Runtime/Analytics/AnalyticsET/Private/AnalyticsET.cpp and diagnostic messages labelling its request URLs as AnalyticsET CollectData and SendEvent. It constructs CollectData.1 and SendEvent.1 requests with session/application/version/user identifiers and event attributes, sets Content-Type to application/json; charset=utf-8 or text/plain, and uses POST. It obtains the HTTP module through FUN_01205580 before performing virtual HTTP-interface calls.

This confirms FUN_01480040 as an AnalyticsET consumer of the generic HTTP subsystem. It is not the Fortnite MCP/profile service client, and its route fragments must not be conflated with MCP route templates.

Next inspect another direct caller of FUN_01205580 outside this AnalyticsET function, beginning with FUN_0070dbd0 at call site 0x0070dc6b. Look for MCP-specific strings, profile operations, route construction, HTTP verbs and headers. If it is unrelated, classify it and proceed to another caller. No local execution, config/PAK modifications or network activity occurred.


## 22. Follow-up — 2026-12-29: FUN_0070dbd0 is Fortnite health-ping HTTP consumer

The owner-provided decompilation of FUN_0070dbd0 contains the source path FortniteGame/Source/FortniteGame/Private/FortGlobals.cpp and diagnostic "Starting health ping for %s. URL: %s". The function obtains the HTTP subsystem via FUN_01205580 and calls the subsystem vtable at +0x20 for an object/reference-counted pair consistent with an HTTP request. It prepares callback-related data using FUN_006fb8a0 and FUN_006d4be0, copies the supplied URL into a temporary buffer, then invokes request virtual methods at +0x3C, +0x28, +0x24 and +0x38. The +0x24 method receives a four-character UTF-16 buffer from DAT_026efbfc, consistent with a verb setter; +0x38 aligns with the previously identified ProcessRequest slot.

This is a FortniteGame HTTP consumer, but the function identifies itself as a health ping and accepts the URL from its caller. It is not yet proven to be an MCP/profile service operation. The indirect call at +0x3C receives several callback/buffer/timing arguments, and the +0x28 call is rendered without explicit arguments despite the known SetURL slot. The decompiler call signatures are therefore insufficient to prove that the provided URL reaches SetURL.

Next select the indirect calls at request-object offsets +0x3C, +0x28, +0x24 and +0x38 in the Decompiler and copy their Listing assembly with argument setup. Also inspect DAT_026efbfc to identify the verb string. No local execution, config/PAK modification, or network activity occurred.


## 23. Follow-up — 2026-12-29: health-ping SetURL call confirmed in Listing

The owner-provided Listing at 0x0070dd13–0x0070dd1B shows MOV EAX,[EBX], MOV ECX,EBX, PUSH [ESP+0x2C], then CALL [EAX+0x28]. This confirms that the request-vtable +0x28 call has an explicit stack argument even though the decompiler rendered it with no arguments. EBX is the request-object receiver in this block (corresponding to request pointer piVar2), and ECX is set to that object as this. The +0x28 slot was previously identified as SetURL.

The initial diagnostic labels param_2 as the URL and param_3 as the health-ping identifier. The function later copies param_3 to a temporary buffer before callback setup, then calls SetURL with the stack value at ESP+0x2C. This is consistent with param_2 being passed to SetURL, but the precise stack-slot-to-parameter mapping needs confirmation from the slot's initialization or a corrected signature.

The later calls at +0x24 and +0x38 are consistent with SetVerb and ProcessRequest; DAT_026efbfc supplies the four-character UTF-16 verb value, whose bytes are still unknown. This is a FortniteGame health-ping HTTP request, not yet an identified MCP route.

Next inspect direct callers of FUN_0070dbd0 to trace the URL argument, and inspect DAT_026efbfc bytes to decode the verb. Do not label the health-ping route as MCP without evidence.


## Follow-up — 2026-12-29: Fortnite health-check caller analysis

The owner supplied the full decompiler output for `FUN_006fafd0`, the enclosing routine containing the three call sites into `FUN_0070dbd0`.

### Confirmed by the caller

- The routine is in `FortniteGame/Private/FortGlobals.cpp` and its log strings describe network-lag detection/cessation and enabling/disabling diagnostics.
- In the detected branch, it builds the UTF-16 identifier `Internet` and the URL `http://www.unrealengine.com`, then calls `FUN_0070dbd0`.
- If `param_1 != 0), it retrieves a service-related object from offset `+0x15C), constructs the identifier `FortniteService`, invokes an indirect provider method through a vtable-derived slot at `+0x1C), and passes the returned value to `FUN_0070dbd0`.
- It retrieves a second service-related object from offset `+0x94`, constructs `IdentityService`, invokes a second indirect provider method through a vtable-derived slot at `+0x1C), and passes that returned value to `FUN_0070dbd0`.
- The two service endpoint values are therefore dynamically supplied by service objects. The actual implementations and URL contents remain unknown.

### Conclusion

The three callers are health-check requests for Internet connectivity, FortniteService, and IdentityService. Only the Internet URL is directly visible as a literal. The FortniteService and IdentityService URLs are retrieved through virtual methods.

This does not establish that either dynamic URL is an MCP host or MCP profile route. No MCP route/config lookup or direct MCP dispatcher edge appears in this caller. The MCP-to-HTTP transport connection remains unresolved.

### Next action

Resolve the two service-provider virtual methods and their returned strings, then decode `DAT_026efbfc` to identify the health-ping HTTP verb. Continue a separate search for Fortnite MCP route/config consumers.


## Follow-up — 2026-12-29: health-check HTTP verb confirmed as GET

The owner inspected the bytes at `DAT_026efbfc`, the 8-byte value passed by `FUN_0070dbd0` to the request's SetVerb slot. The observed bytes at successive UTF-16 code-unit positions are `47` (`G`), `45` (`E`), `54` (`T`), and `00` (null terminator). The complete UTF-16LE string is therefore `GET\0`.

This confirms that `FUN_0070dbd0` submits HTTP GET health checks. In `FUN_006fafd0`, the three health-check identifiers are `Internet`, `FortniteService`, and `IdentityService`. The Internet check uses the literal URL `http://www.unrealengine.com`; the other two URLs are returned dynamically by service-object virtual methods at vtable offset `+0x1C`.

The health-check verb and the Internet endpoint are confirmed. The dynamic FortniteService and IdentityService endpoint values remain unknown. No evidence yet identifies either endpoint as an MCP host or MCP route; the direct MCP-to-HTTP request edge remains unresolved.

The health-check verb subtask is complete. Continue tracing MCP-specific route/config consumers separately.


## Follow-up — 2026-12-30: MCP callback wrapper and weak object reference

The owner supplied `FUN_00562d60`, called by the Fortnite MCP operation path `FUN_00864400`. The helper allocates a 0x20-byte object, stores the supplied callback pointer (`param_3)) in an object field at slot `+0x0C), initializes another member through `FUN_00d9f4c0(param_2)`, obtains an additional 8-byte value from `FUN_00c71df0`, and installs its final vtable pointer.

The owner also supplied `FUN_00d9f4c0`: it reads a pointer from `param_2 + 8`, stores that pointer, calls `FUN_00da02d0) with it, and stores the returned serial/identity value beside it. A null input is represented by `0xFFFFFFFF` plus zero. In combination with the previously identified UObject serial-number helper, the pointer-plus-serial pair is strongly consistent with an Unreal weak UObject reference; the exact type name is not recovered.

This establishes callback-object bookkeeping: the wrapper remembers a weak reference to the associated Unreal object and holds the supplied callback. It does not construct an HTTP URL or establish the MCP-to-HTTP edge.

Next inspect `FUN_0091f790`, the reflected-operation dispatch path used by `FUN_00864400`, and determine how the `McpClientCommandUrl` key, operation data, and callback wrapper are passed through it.


## Follow-up — 2026-12-30: reflected MCP operation dispatch wrapper

The owner supplied decompiler output for `FUN_0091f790`, called from the Fortnite MCP operation path `FUN_00864400`.

The function initializes local string-like structures and supplies the literal `McpClientCommandUrl` to `FUN_00565c00`. It copies two supplied string-like inputs (`param_2` and `param_3`) into local temporary storage and assigns `param_4` to a local field. It calls `FUN_0091b370(param_5)`, then resolves a reflected function identifier through `FUN_00da3580(DAT_0318a424, DAT_0318a428)`; those globals were previously associated with the reflected operation `AssignWorkerToBuilding`.

The function then calls the virtual method at byte offset `+0xD0) on the object referenced by `*param_1`, passing the resolved reflected identifier and a pointer to the prepared local data structure beginning at `local_34`. It later calls `FUN_0091b370(&local_20)` and `FUN_00919650()`. The semantics of `FUN_0091b370`, the exact role of `param_5`, and the target virtual implementation are not yet resolved.

This is a Fortnite-side reflected-operation dispatch stage associated with `McpClientCommandUrl` and `AssignWorkerToBuilding`. It is not yet proof that the `+0xD0) call is HTTP transport: the function contains no direct WinINet call and does not reveal the final request URL. The direct MCP-to-HTTP edge remains unresolved.

Next inspect `FUN_0091b370` and then trace the object's virtual method at `+0xD0) toward the MCP request implementation.


## Follow-up — 2026-12-30: object/string assignment helper

The owner supplied `FUN_0091b370`, called twice by `FUN_0091f790`. The function compares a destination and source structure. If the source contains an object-like reference, it invokes that object's virtual method at byte offset `+0x28), passing the destination address. If the source is empty, it releases any existing destination object using virtual method offset `+0x24) with a zero argument, then clears the destination pointer/state. It also copies a UTF-16 string-like member, updates its length/capacity, and copies an additional 32-bit field.

This is consistent with an object/string structure assignment helper. The exact interface/type and the semantics of the two virtual methods are not recovered. The helper is not itself URL construction or HTTP transport.

Next, identify the concrete target of the `+0xD0) virtual call in `FUN_0091f790`, which receives the reflected operation identifier and prepared local data. Trace the object at `*param_1` back through `FUN_00864400) to its initialization/vtable and resolve that entry.


## Follow-up — 2026-12-30: local profile checks gate AssignWorkerToBuilding

The owner supplied the caller `FUN_00864400`. Before creating the MCP callback wrapper or dispatching, it calls `FUN_0084e810(&local_24, iVar1, param_2)` and checks `local_20 < 2`; failure displays `Unable to find a hero by that name.` If that check passes, it calls `FUN_0084e300(&local_30, iVar1, param_3)` and checks `local_2c < 2`; failure displays `No building of that type found in the profile`.

Only after both checks pass does it create a callback wrapper with `FUN_00562d60`, initialize `McpClientCommandUrl`, and call `FUN_0091f790(&local_24, &local_30, param_4, local_18)`. Thus the reflected `AssignWorkerToBuilding` MCP path is gated by local hero and building lookup results, rather than being a generic connectivity check.

The first dispatcher argument `&local_24` is populated by `FUN_0084e810`, then dereferenced by `FUN_0091f790` before its virtual call at `+0xD0`. The output structure's type and the concrete vtable target remain unresolved. Next inspect `FUN_0084e810` to determine what it writes to `local_24`; do not infer that the `+0xD0` target is HTTP transport without resolving the object.


## Follow-up — 2026-12-30: hero lookup output and dispatcher argument discrepancy

The owner supplied `FUN_0084e810`, the profile hero lookup called by `FUN_00864400`. It iterates records, retrieves each candidate's `hero_name` field, and compares that UTF-16 value with the requested name supplied in `param_3`. On a match, it copies the associated UTF-16 string at the matched record's `+0x14) field (length at `+0x18)) into a three-word output structure (pointer, length, capacity). If no match is found, it returns an empty structure. This is a profile lookup that resolves the hero name to an associated profile string; the exact meaning of that string remains unknown.

A type/ABI discrepancy must be resolved before tracing the dispatch target: `FUN_0084e810` writes a string-like output structure, while `FUN_0091f790` treats its first parameter as an object pointer, dereferences its first word, and calls a virtual method at `+0xD0). The caller `FUN_00864400` passes `&local_24`, which is also the hero lookup output location. This could reflect an incorrect or incomplete decompiler prototype/calling-convention inference or argument mapping. Do not assume the `+0xD0) target is HTTP transport.

Next, in the Decompiler for `FUN_00864400`, click the call line for `FUN_0091f790` so the Listing jumps to the actual call instruction. Capture approximately 8–12 instructions before and 3–5 after it to verify ECX and stack arguments.


## Follow-up — 2026-12-30: hidden this argument at the MCP dispatch call site

The owner supplied Listing instructions around `FUN_00864400:0x00864570`. Immediately before the call, the caller executes `MOV ECX,ESI`, then pushes four explicit stack arguments before calling `FUN_0091f790). This verifies the hidden `__thiscall` argument is the object pointer in ECX/ESI.

The actual argument mapping is:
- `param_1) / this = ESI, the object used by `FUN_00864400`;
- `param_2) = `&local_24), the hero lookup's string-like output;
- `param_3) = `&local_30), the building lookup's string-like output;
- `param_4) = the forwarded original caller argument;
- `param_5) = `&local_18), the callback-related structure.

This resolves the apparent ABI/type mismatch. `FUN_0084e810)'s output is indeed a string-like structure and is passed as `param_2), not as the vtable-bearing object. The virtual call at offset `+0xD0) in `FUN_0091f790) dispatches on ESI/the calling object. Its concrete target and class are still unknown; no HTTP semantics are assigned to it.

Next find callers/references to `FUN_00864400) and inspect how its ECX/this object is supplied, to identify the object class and its `+0xD0) vtable implementation.


## Follow-up — 2026-12-30: caller object traced to EDI

The owner supplied Listing around the only identified call to `FUN_00864400`, at `0x00A44219`. The caller executes `MOV ECX,EDI` immediately before the call, confirming EDI is the hidden `__thiscall` object argument to `FUN_00864400).

Inside `FUN_00864400`, the same object parameter is passed onward in ECX (the `MOV ECX,ESI` at `0x0086455F)) to `FUN_0091f790). Therefore the vtable call at `+0xD0) in `FUN_0091f790) dispatches on the object originally held in EDI at the outer call site. The concrete class and `+0xD0) implementation are still unresolved.

Next inspect the Decompiler output for the enclosing function containing `0x00A44219) to trace how EDI is obtained and identify the owning object/class.


## Follow-up — 2026-12-31: outer wrapper prepares the AssignWorkerToBuilding inputs

The owner supplied `FUN_00a44130`, the enclosing function for the observed call site into `FUN_00864400`. It reads fields at offsets `+0x0C), `+0x10), and `+0x54) from its `param_1) value. Depending on the state at `+0x10), it populates temporary string-like structures using either `FUN_00db0950` with a value selected through `+0x54) or `FUN_00db0930` with the pointer at `+0x0C). It prepares two local string-like structures and another temporary value, increments/updates the state field at `+0x10), then invokes `FUN_00864400`. Listing confirms ECX/EDI supplies the hidden this pointer to that call.

This is an outer value-preparation wrapper for the hero/building action. The semantics of the fields and helper-produced values are not yet established; they should not be labelled as URLs or service names without evidence.

Next find callers/references to `FUN_00a44130` and inspect what they pass as `param_1), to trace the source object and its initialization.


## Follow-up — 2026-12-31: named MCP gameplay handler registration

The owner supplied Listing around `0x00963800). The sequence pushes the handler pointer `FUN_00a44130`, the action name `McpHeroAssignToBuilding`, and the module name `/Script/FortniteGame`, then calls `FUN_0093a270). The result in EAX is subsequently passed to `FUN_00d59420).

This directly associates `FUN_00a44130` with the named FortniteGame action `McpHeroAssignToBuilding`. The exact roles of `FUN_0093a270` and `FUN_00d59420` remain unverified; the evidence is a handler/module/action registration sequence, not a fully recovered registration API contract.

Adjacent entries register other named handlers:
- `McpGrantSchematicXP` → `LAB_00a44d60`
- `McpHeroCreate` → `FUN_00a44250`
- `McpHeroDelete` → `LAB_00a44330`
- `McpHeroRename` → `FUN_00a443c0`

The MCP hero assignment path is now tied to a concrete named gameplay handler and its prior local hero/building lookups and reflected operation dispatch. The HTTP transport edge and base URL resolution are still open.

Next inspect `FUN_00d59420` to see how the value produced by `FUN_0093a270` is consumed/stored.


## Follow-up — 2026-12-31: forwarding wrapper in the handler registration path

The owner supplied `FUN_00d59420`. Its body ignores `param_1` and forwards `param_2` and `param_3` to `FUN_00d47270`, then returns. This wrapper contains no further visible registration logic. The next substantive helper in the sequence is `FUN_00d47270`.

Next inspect `FUN_00d47270` and establish how it consumes or stores the handler registration value and related metadata. Parameter roles should remain provisional until the call-site ABI is reconciled.


## Follow-up — 2026-12-31: gameplay MCP handler registry structure

The owner supplied `FUN_00d47270`, called by the `FUN_00d59420` forwarding wrapper. The function maintains a dynamic array on its `this` object with:
- data pointer at `+0x178);
- entry count at `+0x17C);
- capacity at `+0x180);
- 12-byte entries.

For each registration it increments the count, grows the allocation if required, and writes three 32-bit words into the new entry: `local_8`, `local_4`, and `param_3`. Before appending, it calls `FUN_00d0ab40(param_2, 1, 1)`. That helper was previously identified as a two-word FName-like constructor. The unassigned `local_8`/`local_4` values are consistent with being the constructor's output key; confirm this using Listing before treating the mapping as definitive.

Combined with the registration sequence that supplies `McpHeroAssignToBuilding` and handler `FUN_00a44130`, this strongly indicates an object-owned registry of FName-like action-name keys paired with handler pointers. The adjacent registrations for `McpGrantSchematicXP`, `McpHeroCreate`, `McpHeroDelete`, and `McpHeroRename` support that interpretation.

This identifies the registration storage structure, but not the complete runtime lookup/dispatch path or the HTTP/base-URL path for MCP requests.

Next click `FUN_00d0ab40(param_2, 1, 1)` in the Decompiler for `FUN_00d47270` and provide approximately 6–10 Listing instructions before and 3–5 after the call to confirm the output pointer and argument mapping.


### Listing confirmation of the registration key

The owner supplied the first instructions of `FUN_00d47270`. The function pushes two `1` options and the action-name argument, preserves the registry object in ESI, sets ECX to the address of `local_8`, and calls `FUN_00d0ab40`. The constructor's two-word output is subsequently copied into the first two words of each 12-byte registry entry, with the supplied handler pointer in the third word. This confirms the registry key is constructed from the action name before being stored with the handler.

Next inspect `FUN_0093a270`, called by the registration sequence with the handler pointer, action name, and `/Script/FortniteGame` module string. Determine what it resolves/returns before that value reaches the registry append wrapper.


## Follow-up — 2026-12-31: FortCheatManager owns the gameplay MCP handler registry

The owner supplied `FUN_0093a270`. It lazily invokes `FUN_00d507b0` to initialize `DAT_0318c108`, passing the package path supplied by its caller, class name `FortCheatManager`, a static storage address, registration function pointer, class size/flags, config name `Game`, and additional class metadata/constructor callbacks. In the observed registration sequence, the package path is `/Script/FortniteGame`. This is consistent with generated Unreal static-class initialization; `DAT_0318c108` is the resulting class object pointer/UClass-style metadata.

The call-site stack arrangement leaves the action name and handler pointer for `FUN_00d59420), while the return value from `FUN_0093a270` is supplied as the first argument/hidden this value used by `FUN_00d47270). That function appends the two-word action-name key and handler pointer to the class-owned array. This identifies the owner of the registered `McpHeroAssignToBuilding` and adjacent gameplay MCP handler records as `FortCheatManager` in `/Script/FortniteGame`.

The class registry's runtime read/lookup side remains unresolved, as does the upstream MCP HTTP request/base-URL path. Next search references to `DAT_0318c108` and inspect readers of the array fields at `+0x178), `+0x17C), and `+0x180` to find the name lookup and handler invocation path.

## FCB-015 continuation — 2026-12-31: registry native-function binding reader

The owner supplied `FUN_00d47c50`, whose embedded source path and diagnostic identify it as part of Unreal CoreUObject's `Class.cpp` native-function binding. It obtains a candidate registry-bearing object from `FUN_00d4fd50`, reads the array at `+0x178) and count at `+0x17C), then scans 12-byte records. Each record contains a two-word name key and a handler pointer. The routine compares the first two words with the function object's name pair at `+0x10)/`+0x14); on a match it stores the third word at function-object offset `+0x74). On a miss it may log `Failed to bind native function %s.%s`.

This matches the record format written by `FUN_00d47270` and is a concrete read/bind counterpart to the earlier registration finding. It is best classified as **native UFunction binding**, not yet as an incoming MCP request dispatcher.

The supplied `FUN_00d4fd50` walks a chain through object offset `+0x18) and checks metadata associated with `/Script/CoreUObject`. Its returned EAX value is consumed as the registry-bearing object by the caller, although Ghidra currently labels the function `void`; its prototype is therefore unresolved. The traversal is consistent with an Unreal outer/containment walk, but the exact test and returned object type have not been established.

Next: inspect `FUN_00d4fe50`, the helper used for the `/Script/CoreUObject` lookup. The direct incoming MCP request-to-handler invocation path is still unproven.

## FCB-015 continuation — 2026-12-31: CoreUObject Class metadata initializer

The owner supplied `FUN_00d4fe50`, which returns an `int *` and lazily initializes/caches `DAT_031c22d8`. Its first-run path constructs name metadata from the literal `Class`, resolves package-related objects using `/Script/CoreUObject`, initializes the metadata object through virtual calls, and writes an additional value at object offset `+0x7C`. This is consistent with the static class metadata accessor for Unreal's CoreUObject `Class` type (the metadata object describing UClass itself); exact virtual method names and field `+0x7C` semantics are not recovered.

This supports the role of `FUN_00d4fe50` in the class/outer-chain test used by `FUN_00d4fd50` before the native-function registry scan. However, Ghidra's current prototype for `FUN_00d4fd50` is inconsistent with its caller: the callee is displayed as returning `void`, but `FUN_00d47c50` uses EAX as a pointer. The displayed argument mapping also requires confirmation in Listing. Next inspect a short Listing window around the call from `FUN_00d47c50` to `FUN_00d4fd50`. The incoming MCP request-to-handler invocation path remains unproven.

## FCB-015 continuation — 2026-12-31: Listing resolves FUN_00d4fd50 return ABI

The owner supplied the Listing at the call site in `FUN_00d47c50`. Instructions show `MOV ESI,ECX`, followed by `CALL FUN_00d4fd50`, then `MOV EBP,EAX`. The caller immediately reads the registry array and count from EBP offsets `+0x178` and `+0x17C`. This directly proves that `FUN_00d4fd50` returns the pointer consumed as the registry-bearing object. Ghidra's displayed `void` return type is incorrect/incomplete. The input object is passed in ECX; there is no explicit stack argument at the call site. The exact C++ semantic type of the returned pointer remains provisional.

The registry reader `FUN_00d47c50` is therefore a native-function binding routine: it finds the appropriate registry-bearing object through the object's outer/containment chain, matches the reflected function's two-word name, and installs the stored native handler at function-object offset `+0x74`. This is not yet the inbound MCP request dispatcher or proof of the invocation path.

Next: trace where the native function pointer at `+0x74` is invoked, or locate the Fortnite-side code that resolves/invokes the named `FortCheatManager` functions. Do not continue expanding the `FUN_00d4fe50` metadata initializer branch.

## FCB-015 continuation — 2026-12-31: Listing resolves FUN_00d4fd50 return ABI

The owner supplied the Listing at the call site in `FUN_00d47c50`. Instructions show `MOV ESI,ECX`, followed by `CALL FUN_00d4fd50`, then `MOV EBP,EAX`. The caller immediately reads the registry array and count from EBP offsets `+0x178` and `+0x17C`. This directly proves that `FUN_00d4fd50` returns the pointer consumed as the registry-bearing object. Ghidra's displayed `void` return type is incorrect/incomplete. The input object is passed in ECX; there is no explicit stack argument at the call site. The exact C++ semantic type of the returned pointer remains provisional.

The registry reader `FUN_00d47c50` is therefore a native-function binding routine: it finds the appropriate registry-bearing object through the object's outer/containment chain, matches the reflected function's two-word name, and installs the stored native handler at function-object offset `+0x74`. This is not yet the inbound MCP request dispatcher or proof of the invocation path.

Next: trace where the native function pointer at `+0x74` is invoked, or locate the Fortnite-side code that resolves/invokes the named `FortCheatManager` functions. Do not continue expanding the `FUN_00d4fe50` metadata initializer branch.

## Interpretation refinement — 2026-12-31: FortCheatManager table classification

The table written by `FUN_00d47270` and read by `FUN_00d47c50` should be described as a class-owned native-function lookup/binding table, not an inbound MCP request registry. The `CoreUObject/Private/UObject/Class.cpp` source diagnostic, the name-to-native-pointer records, and the write of the matched pointer into the reflected function object at `+0x74` identify the Unreal native-function binding role.

The Fortnite registration entry `McpHeroAssignToBuilding` maps to native implementation `FUN_00a44130`. That implementation leads into `FUN_00864400`, which prepares a client MCP operation using `McpClientCommandUrl` and operation name `AssignWorkerToBuilding`. Thus this is part of the outbound client-to-MCP gameplay path; the native-function table itself is not proof of an inbound network dispatcher.

Next research target: inspect Listing around the indirect vtable call at offset `+0xD0` in `FUN_0091f790`, with its preceding register setup and argument pushes, to identify the concrete outbound MCP dispatch method. Do not continue treating `FUN_00d47c50` as an inbound request path.

## FCB-015 continuation — 2026-12-31: reflected MCP operation invoked through ProcessEvent

The owner supplied Listing around the indirect call in `FUN_0091f790`. The code pushes a pointer to prepared parameter data (`local_34`), calls `FUN_00da3580` with the two reflected-name words `DAT_0318a424`/`DAT_0318a428`, pushes the returned EAX pointer, sets ECX to object `EBX), and calls the virtual slot at `[ESI+0xD0]` where `ESI=[EBX]` is the object's vtable.

This strongly matches Unreal's `UObject::ProcessEvent(UFunction*, void*)` calling pattern: find a reflected function by name, then invoke it on the object with a parameter block. The parameter order is consistent with UFunction pointer first and parameter data second. The exact symbol behind virtual slot `+0xD0` is not recovered from this binary, so retain this as a high-confidence structural identification, not a directly named symbol.

This establishes the local reflected-function invocation stage in the observed Fortnite MCP client operation path. It does not yet demonstrate how the invoked implementation constructs/sends the HTTP request or resolves the MCP base hostname. Next follow the concrete reflected function identified by the two name globals and trace its implementation toward the HTTP request builder/transport.

## FCB-015 continuation — 2026-12-31: AssignWorkerToBuilding name initializer

The owner supplied the body at `0x00479c60`: it calls only `FUN_00d0ac30(L"AssignWorkerToBuilding", 1, 1)` and returns. This is a generated reflected-name/FName initialization wrapper, not the gameplay implementation or an HTTP dispatcher. Earlier references to this address as a registration wrapper should be narrowed to name metadata construction.

The observed outbound sequence in `FUN_0091f790` resolves a reflected function using `DAT_0318a424`/`DAT_0318a428`, then calls the returned function on `EBX` through vtable slot `+0xD0`, strongly matching `UObject::ProcessEvent`. The concrete UFunction object, owning class, and native implementation remain unidentified.

Next inspect Listing around the call in `0x00479c60` to determine the ECX destination passed to `FUN_00d0ac30`, then trace references to the two name globals. Do not treat the initializer as the operation body.

## FCB-015 continuation — 2026-12-31: reflected name storage connected to lookup

The owner supplied Listing for `0x00479c60`. It pushes the literal `AssignWorkerToBuilding`, two `1` options, loads `DAT_0318a424` into ECX, and calls `FUN_00d0ac30`. The neighbouring generated initializer at `0x00479c40` performs the same pattern for `ApplyAlteration` into the separate global `DAT_0318a41c`. This confirms that `DAT_0318a424` is the destination used to initialize the reflected name, with the adjacent word `DAT_0318a428` subsequently used as part of the same two-word key.

In `FUN_0091f790), the same two words (`DAT_0318a424` and `DAT_0318a428`) are passed to `FUN_00da3580`; its return value is then passed to the object's virtual slot `+0xD0`, strongly matching `UObject::ProcessEvent(UFunction*, void*)`. This directly connects the generated `AssignWorkerToBuilding` name initializer to the reflected-function lookup and invocation sequence. The initializer is not itself the implementation.

Next inspect `FUN_00da3580` to determine the exact lookup target and returned pointer type. The implementation-to-HTTP edge and MCP hostname remain unresolved.

## FCB-015 continuation — 2026-12-31: reflected function lookup wrapper

The owner supplied `FUN_00da3580`. It delegates to `FUN_00d4cd90(param_1, param_2, 1)` and returns the result. If no function is found and a diagnostic guard is enabled, it logs `Failed to find function %s in %s`; the embedded source path is Unreal `CoreUObject/Private/UObject/ScriptCore.cpp`, line 0x3ce.

The call site in `FUN_0091f790` sets ECX to target object `EBX` and pushes the two-word reflected name `DAT_0318a424)/`DAT_0318a428). The returned EAX pointer is then passed to the target object's virtual slot `+0xD0`, alongside the prepared parameter block. This strongly supports a UObject-level reflected-function lookup returning a UFunction-like pointer, followed by a ProcessEvent-style invocation. The exact public API/symbol and lookup algorithm are not yet proven.

Next inspect `FUN_00d4cd90`, which performs the underlying lookup. Establish what object/class hierarchy it searches before assigning an exact API name. The implementation-to-HTTP edge and MCP host remain unresolved.

## FCB-015 continuation — 2026-12-31: underlying reflected function search

The owner supplied `FUN_00d4cd90`, called by `FUN_00da3580`. It first uses `FUN_017a3080` to search the current object/class's function-related table rooted at `+0xAC), using 0x14-byte records; on a hit it returns the pointer stored at record offset `+0x08`. If no function is found and the final flag is `1`, it performs further lookups using structures at `+0x124), `+0x160)/`+0x164), and `+0xE8), including recursive lookup calls. These fallbacks are structurally consistent with interface and/or inherited-class function lookup, but the exact semantic roles and order of those fields are not yet proven from the decompiler output; do not label them as specific UClass fields without further Listing evidence.

The `ScriptCore.cpp` diagnostic in `FUN_00da3580` (`Failed to find function %s in %s`) and this map lookup strongly match Unreal `UClass::FindFunctionByName`, returning a UFunction-like pointer or null. The caller `FUN_0091f790` supplies the initialized `AssignWorkerToBuilding` name pair and target object, then passes the returned pointer plus prepared parameters to virtual slot `+0xD0), strongly matching ProcessEvent.

The reflected lookup/invocation stage is now identified. The concrete object's class and the implementation's subsequent MCP request construction/HTTP send remain unresolved. Next inspect the Listing around `FUN_00864400` inside caller `FUN_00a44130`, focusing on ECX setup and stack arguments, to identify the target object passed through to `FUN_0091f790`. Avoid more broad offset searches.

## FCB-015 continuation — 2026-12-31: Listing resolves FUN_00d4fd50 ABI

The owner supplied the Listing for `FUN_00d4fd50`. Instructions show that it receives the starting object in ECX, saves it in ESI, traverses the outer/containment pointer at offset `+0x18), and returns the first candidate that passes a class-metadata comparison in EAX (or null). For each candidate, it calls `FUN_00d4fe50` with `/Script/CoreUObject` pushed as a stack argument, reads the candidate's class pointer at `+0x0C), and compares class metadata fields at offsets `+0x58) and `+0x5C). The field semantics are not independently recovered, so the comparison is recorded structurally rather than assigned a guessed flag name.

This resolves Ghidra's misleading prototypes: `FUN_00d4fd50` is not void; it returns its selected object pointer in EAX, and `FUN_00d4fe50` receives an explicit stack argument despite Ghidra's parameterless signature. `FUN_00d4fd50` is a general outer-chain/class test with multiple callers, not itself the MCP dispatcher. Next inspect Listing around the call at `FUN_00d47c50:0x00d47c57` to identify which object is passed in ECX by the native-function binder. Incoming MCP request-to-handler execution remains unproven.

## FCB-015 continuation — 2026-12-31: native-function binder caller and registry source confirmed in Listing

The owner supplied Listing instructions around `FUN_00d47c50:0x00d47c57`. The binder saves the incoming ECX object as ESI and calls `FUN_00d4fd50` with that same object. It saves the returned owner pointer in EBP. It then tests bit `0x400` at function-object offset `+0x58): when clear it writes `FUN_00daa110` to the function object's `+0x74) slot and returns; when set it reads the registry count at owner `+0x17C) and pointer at owner `+0x178). It reads the function name pair at object offsets `+0x10)/`+0x14), computes the end of the 12-byte-entry array, and compares each entry's first two dwords to that name pair.

This Listing directly proves the data flow from the function object, through its containing/owner object, to the native-handler array. Earlier decompiler output shows that a match installs the third dword (handler pointer) into function-object offset `+0x74) and a miss may log `Failed to bind native function`; the Listing excerpt supplied so far stops before those final branches, so request the tail around `0x00d47ca5–0x00d47d80` to verify them in Listing as well.

Combined with the earlier registration sequence, this ties the binder to the `FortCheatManager` class-owned registry. It proves native-function binding, **not** the incoming MCP request parser or the final invocation path. The exact symbolic identity of flag `0x400` remains unknown.

## FCB-015 continuation — 2026-12-31: binding success and failure branches verified

The owner supplied Listing through `0x00d47d77`, confirming both final outcomes of `FUN_00d47c50`:

- On a name-key match, control reaches `0x00d47d6b`, reads the third dword of the matched 12-byte entry at `[EAX+0x08]`, and writes it to the function object's `[ESI+0x74]). This is the registered native handler pointer.
- On a miss, the function may log `Failed to bind native function %s.%s`. Logging occurs only when flag bit `0x100` at object `+0x58) is clear and `DAT_031c1a90` is at least 3. It frees temporary name strings and returns without a matched handler pointer.
- The earlier Listing established that if flag bit `0x400` at object `+0x58) is clear, the binder installs fallback `FUN_00daa110` at `+0x74` and returns; if set, it searches the registry.

Thus the static registration/binding routine is now fully examined at the Listing level: fallback, successful handler installation, and optional miss diagnostic are all observed. The exact symbolic meanings of flag bits `0x400` and `0x100` remain unknown. This does not prove that incoming MCP requests directly invoke the bound native handlers. Next return to Fortnite-specific MCP request dispatch and identify the consumer of the reflected `McpClientCommandUrl` operation. Phase 1 remains open pending this and the separate redirect/auth/profile research.

## FCB-015 continuation — 2027-01-01: reflected lookup result passed to Fortnite operation vtable slot +0xD0

The owner supplied Listing from `FUN_0091f790`. It shows the object vtable loaded from `[EBX]`, then `FUN_00da3580` called with EBX as ECX, the two reflected-name globals `DAT_0318a424)/`DAT_0318a428`, and `&local_34`. The function's EAX result is then pushed as the only explicit argument, EBX is restored to ECX, and the code calls the virtual method at vtable offset `+0xD0`.

This directly establishes a Fortnite-side reflected-lookup-then-virtual-dispatch stage: the +0xD0 method is called on the operation object and receives the lookup result. The surrounding code temporarily copies a caller-supplied state/string-like structure before the call and copies it back afterward, but its precise semantics remain unknown.

The call is indirect through the operation object's vtable; it is not a direct call to the returned EAX pointer. The concrete +0xD0 implementation, object class, the full semantics/output of `FUN_00da3580`, and whether the method reaches the registered native handler are not yet established. Next inspect `FUN_00da3580`'s decompiler output and then identify the concrete vtable implementation. The incoming MCP request parser/network linkage remains unresolved.

## FCB-015 continuation — 2027-01-01: reflected lookup and ProcessEvent-compatible invocation

The owner supplied `FUN_00da3580`. It calls `FUN_00d4cd90(param_1, param_2, 1)` and returns the result. If the result is null and diagnostic flag `DAT_031c3b98` is enabled, it emits the CoreUObject `ScriptCore.cpp` message `Failed to find function %s in %s` (source path `Engine/Source/Runtime/CoreUObject/Private/UObject/ScriptCore.cpp`, line `0x3CE`). This strongly matches Unreal's checked reflected-function lookup (likely `FindFunctionChecked`); the exact symbol name remains inferred from the diagnostic and behavior.

Call-site stack layout provides a further result. At `FUN_0091f88c–0x0091f8a3`, the caller first pushes `&local_34`, then passes the two name words from `DAT_0318a428)/`DAT_0318a424` to the lookup helper with the target object in ECX. After lookup, it pushes the returned EAX pointer and calls that same object's virtual slot `+0xD0`. The `&local_34` pointer remains on the stack for the virtual call, so the resulting call has the expected argument layout of `ProcessEvent(UFunction*, void* Parameters)`: target object in ECX, returned reflected function pointer, then parameter-frame pointer. This is a high-confidence ProcessEvent-compatible identification, but the concrete implementation at vtable slot `+0xD0` has not yet been independently resolved.

This confirms the operation path performs reflected lookup and event-style invocation on the target object. It does not yet prove that this target object is `FortCheatManager`, or that the looked-up `AssignWorkerToBuilding` function is the same registry entry as the distinct `McpHeroAssignToBuilding` action. The incoming network request parser remains untraced. Next inspect `FUN_00d4cd90` and identify the concrete vtable at `+0xD0`.

## FCB-015 continuation — 2027-01-01: underlying reflected function lookup

The owner supplied `FUN_00d4cd90`, called by `FUN_00da3580`. It performs a name-based lookup using `FUN_017a3080), then checks a primary `0x14)-byte-entry map rooted at object offset `+0xAC); the function pointer is read from entry offset `+0x08). If the direct lookup misses and `param_4 == 1), it checks additional maps at `+0x124) and `+0xE8), a `0x0C)-byte-entry array at `+0x160) with count at `+0x164), and recursively attempts further lookups. Results are cached using `FUN_016650d0). A separate lookup branch is gated by object offset `+0x20).

This is consistent with a class-level reflected function-map lookup, with extended hierarchy/interface-like resolution and caching. Exact semantic names for the secondary maps, the array, and the gate remain unverified. It returns a function pointer or null. In combination with the `ScriptCore.cpp` missing-function diagnostic from `FUN_00da3580` and the call-site stack layout in `FUN_0091f790`, this supports the ProcessEvent-compatible interpretation for the subsequent virtual call at `+0xD0). The target object's actual class and concrete virtual method implementation are not yet established.

Next inspect the Listing inside `FUN_00da3580` around its call to `FUN_00d4cd90` to reconcile the helper's register/stack arguments with the target object set in ECX by the original caller.


## FCB-015 continuation — 2027-01-01: class-based reflected lookup confirmed

The owner supplied Listing at FUN_00da3585–0x00da359d. The helper saves its incoming ECX object pointer in EBX, pushes the two stack-supplied name words and lookup flag 1, then replaces ECX with [EBX+0x0C] immediately before calling FUN_00d4cd90. The target object's +0x0C member is its class pointer in the UE4 UObject layout. Thus the underlying name lookup is performed against the target object's class metadata, not against the instance itself. The helper stores the returned pointer from EAX in ESI and tests it for null before continuing to its diagnostic path.

Together with the caller Listing at FUN_0091f790, this resolves the prior ambiguity: the operation object is used as the target instance, its class pointer is used for reflected function lookup, and the returned reflected function pointer is then passed to that same instance's virtual method at vtable byte offset +0xD0. The first caller-pushed &local_34 remains on the stack for the virtual call as its parameter-frame argument. This is strongly consistent with UClass::FindFunctionByName followed by a ProcessEvent(UFunction*, Parameters)-compatible invocation. The exact recovered engine symbols are still inferred from the class layout, source diagnostic, and ABI pattern rather than present as recovered symbols in this binary.

**Resolved:** the lookup target is the operation instance's class pointer ([EBX+0x0C]), not the instance pointer itself.

**Still open:** the operation instance's concrete class, the concrete implementation at vtable slot +0xD0, any link to the separately analyzed FortCheatManager native-handler registry, the inbound MCP request parser, and the operation-to-WinINet request edge. This does not yet prove an HTTP send.

**Next:** identify the operation instance/class at FUN_0091f790 and map its +0xD0 vtable implementation. Do not repeat the completed Listing inspection of FUN_00da3580.


## FCB-015 continuation — 2027-01-01: FUN_0091f790 entry preserves target instance

The owner supplied Listing from the function entry through 0x0091f81F. The prologue saves the incoming ECX pointer into EBX at 0x0091f7A9. The function then initializes local storage using the `McpClientCommandUrl` literal and copies a caller-supplied string-like structure into local_34, including a possible allocation through FUN_00ca6c50 followed by memcpy. The exact semantic role of FUN_00565c00 and the local URL/config data is not inferred from this partial block.

This completes the target-object preservation check when combined with the earlier supplied Listing at 0x0091f886–0x0091f8A3: the same EBX value is used as the target instance for the reflected lookup helper and then for its vtable +0xD0 call. The entry Listing therefore confirms that the object used later in the function is the incoming ECX instance, not a local replacement.

**Resolved:** incoming object pointer preservation at FUN_0091f790 entry.

**Unresolved:** concrete runtime class and its +0xD0 implementation; relationship to FortCheatManager registration; outbound operation-to-WinINet send edge; inbound MCP request parser.

Next trace the incoming object through FUN_00864400's callers to establish its concrete class, then identify the +0xD0 implementation. Do not repeat the completed FUN_00da3580 lookup-context check.

## FCB-015 continuation — 2027-01-01: EDI is the immediate target at FUN_00864400 call site

The owner supplied Listing covering `0x00A441AF–0x00A4423F`, including call site `0x00A44219`. At `0x00A44217`, `MOV ECX,EDI` is followed by `CALL FUN_00864400`; therefore EDI is the incoming object/this pointer for that call. The other nearby calls to FUN_00DB0950 and FUN_00DB0930 load ECX from ESI, distinguishing the ESI-based wrapper state/context from the EDI target passed to FUN_00864400.

The block accesses ESI fields at `+0x0C`, `+0x10`, and `+0x54`, but their precise meanings are not established. As the supplied range starts after the function entry, it does not show where EDI is initially assigned. No concrete target class can yet be assigned from this evidence.

**Resolved:** the object passed into FUN_00864400 at 0x00A44219 is the current EDI value.

**Unresolved:** EDI's definition/source; concrete runtime class; implementation behind the target's vtable `+0xD0` slot; relationship to FortCheatManager native registration; and the operation-to-WinINet request edge. The inbound MCP request parser remains untraced.

Next inspect the Listing from the enclosing FUN_00A44130 entry through 0x00A441AF, especially the prologue and EDI assignments, to determine where the target pointer comes from.

## FCB-015 continuation — 2027-01-01: handler receiver traced to FortCheatManager registration

The owner supplied the Listing from the entry of `FUN_00A44130` through `0x00A441AF`. The prologue/entry instructions show:

```asm
00a44130  SUB ESP,0x18
00a44133  PUSH ESI
00a44134  MOV ESI,dword ptr [ESP + Stack[0x4]]
00a44138  PUSH EDI
00a44139  MOV EDI,ECX
```

This establishes that `FUN_00A44130` saves its incoming `ECX` receiver in `EDI`. `ESI` is loaded from the first stack argument and then used as a separate parameter/state structure; its exact type and semantic field names remain unverified.

The previously documented registration chain associates `FUN_00A44130` with the native action name `McpHeroAssignToBuilding` in `/Script/FortniteGame`. `FUN_0093A270` resolves the `FortCheatManager` class metadata; the registration wrapper appends the two-word action key and handler pointer to the class-owned registry; and `FUN_00D47C50` reads that registry and writes the matching handler pointer into the reflected function object's native-handler slot (`+0x74`). Thus `FUN_00A44130` is the registered native implementation for `McpHeroAssignToBuilding` on the `FortCheatManager` class.

The previously supplied call-site Listing at `0x00A44217–0x00A44219` shows `MOV ECX,EDI` immediately before `CALL FUN_00864400`. Since `EDI` is the unchanged incoming `ECX` receiver saved at `0x00A44139`, the same native-handler receiver is passed into `FUN_00864400`. `FUN_0091F790` in turn preserves its incoming receiver and performs the class-based lookup of the distinct reflected name `AssignWorkerToBuilding`, then invokes the returned function on that same receiver through virtual slot `+0xD0` with the prepared parameter frame.

This is a strong link between the `McpHeroAssignToBuilding` native-handler registration and the `AssignWorkerToBuilding` reflected invocation. Under the normal UE native-function receiver convention, the target is an instance compatible with `FortCheatManager` (potentially a derived runtime class). The concrete dynamic class is not yet proven from a runtime object or vtable dump, so do not claim the exact class identity beyond the class-registration relationship.

**Resolved:** `FUN_00A44130` receives the native-handler receiver in `ECX`, saves it in `EDI`, and passes that same pointer as the target object to `FUN_00864400`. The receiver is tied to the `FortCheatManager` native-function registry. The previous checkpoint stating that EDI's origin and the target's class were wholly unknown is superseded by this Listing plus the already documented registration/binder evidence; the older note is retained as historical chronology.

**Still open:** exact dynamic runtime class; concrete implementation behind vtable slot `+0xD0`; direct mapping from that slot to a recovered `ProcessEvent` symbol; the path from the reflected invocation to HTTP request construction/send; and the incoming MCP request parser. `McpHeroAssignToBuilding` and `AssignWorkerToBuilding` remain distinct names with different roles in the observed path.

**Next targeted inspection:** identify the target object's `+0xD0` slot implementation through the `FortCheatManager` class/vtable or inspect the call target at runtime/static vtable initialization. Then continue tracing from the reflected call toward the HTTP request object and WinINet transport.

## FCB-015 continuation — 2027-01-01: bulk FortCheatManager native-handler registration callback

The owner supplied the complete decompiler output for `LAB_00962820` (600 displayed lines), the callback passed into the `FortCheatManager` class-registration helper. The output contains 291 `FUN_0093A270` registration expressions with distinct action names: 32 names prefixed `Mcp`, 12 prefixed `MyFort`, and 247 other cheat/debug/gameplay utility names. The text contains 256 distinct handler-symbol labels, showing that some action names share handler targets. These are counts from the supplied decompiler listing; they are not an independent runtime count.

The callback repeatedly presents `FUN_0093A270(L"/Script/FortniteGame", actionName, handler)` followed by `FUN_00D59420(uVar1)`. Reconcile this decompiler presentation with the previously inspected body of `FUN_0093A270`, which lazily resolves the `FortCheatManager` class metadata from the package argument and returns `DAT_0318C108`, and the earlier raw Listing at `0x00963800`, where the package string is consumed by that accessor while the action name and handler pointer remain on the stack for the following `FUN_00D59420` registration wrapper. The registration append helper `FUN_00D47270` stores the name key and handler pointer in the class-owned registry.

The full list explicitly includes `McpHeroAssignToBuilding` → `FUN_00A44130`, confirming the targeted registration already documented. It also shows multiple other MCP and MyFort commands, plus a much larger set of unrelated cheat/debug and utility handlers.

**Clarification/correction:** `LAB_00962820` is a bulk native-handler registration callback, not an inheritance or vtable-setup routine. It does not reveal the parent class or concrete virtual implementation. Its evidence establishes the broad handler registration set and confirms the action-to-handler mapping.

**Resolved:** 291 named registration expressions in the supplied decompiler listing (32 `Mcp*`, 12 `MyFort*`, 247 other); `McpHeroAssignToBuilding` maps to `FUN_00A44130`.

**Unresolved:** FortCheatManager parent class and exact dynamic receiver class; implementation behind slot `+0xD0`; reflected operation to HTTP send edge; inbound MCP request parser.

Next inspect the FortCheatManager class metadata/vtable setup or identify the implementation installed at vtable `+0xD0`. Do not continue treating `LAB_00962820` as a likely inheritance-discovery function.
## FCB-015 continuation — 2027-01-01: FUN_00D507B0 class metadata construction

The owner supplied the decompiler output for `FUN_00D507B0`, called by `FUN_0093A270` while lazily registering/accessing `FortCheatManager`. The body allocates one of two object sizes (`0x184` or `0x1D0`) according to a stack-resident flag, initializes a name-like value with `FUN_00D0AC30`, and obtains a class-like object through either `FUN_00D432B0(0)` or `FUN_00D436F0(0)`. Subsequent code treats the returned pointer as a class metadata object.

The function invokes a callback from stack location `in_stack_00000034`; its result is treated as a class-like pointer. It compares that pointer to the newly obtained class object and calls the new class object's vtable slot at byte offset `+0x114`, passing null when they are equal or the callback result otherwise. This is structurally consistent with superclass/UStruct relationship initialization, but the exact virtual method name and exact callback argument mapping are not proven by this decompiler output alone. The class-like object also receives a value at word offset `0x1F` (byte offset `+0x7C`), then a virtual method at vtable byte offset `+0x04` is called. Later code branches on bit `0x04000000` in the second 32-bit word of the class-like object and may make a further virtual call at offset `+0x08`.

The inferred prototype is demonstrably unreliable: `param_3` is typed as `code *`, is used as output storage for a class pointer, and is subsequently invoked as a function pointer. Other apparent function-pointer stack parameters are also rendered as `char`/undefined locals. Therefore argument names/types in the decompilation must not be used as authoritative ABI information.

`FUN_0093A270`'s previously supplied FortCheatManager registration call includes `LAB_00962820` (already confirmed as the bulk native-handler registration callback), `LAB_00913540`, and several other callbacks. The result of the callback at `in_stack_00000034` is what is passed to the newly created class object's `+0x114` virtual method, making it a likely superclass accessor. However, the available output does not yet prove that this stack callback is `LAB_00913540`; the actual call-site argument layout is required.

**Resolved:** the class metadata construction helper contains a class-like callback result followed by a virtual call at new-class vtable offset `+0x114`, consistent with superclass relationship setup.

**Unresolved:** exact callback argument mapping and parent class; precise virtual method at `+0x114`; concrete class of the runtime receiver; target receiver's `+0xD0` implementation; HTTP request/send edge; inbound MCP request parser.

Next inspect `LAB_00913540` in the decompiler as the likely class/superclass accessor. If needed, use Listing around the `FUN_00D507B0` call in `FUN_0093A270` to map the stack callback arguments. Do not assign the parent class from the current `FUN_00D507B0` prototype.
## FCB-015 correction — 2027-01-01: LAB_00913540 callback role remains unclassified

The owner supplied the decompiler output for `LAB_00913540`. It has a void return type, accepts an `int *`, tests the first 32-bit value, and conditionally calls `FUN_0083FF50` with the same pointer. It does not return a class pointer. The prior suggestion that `LAB_00913540` was likely the superclass accessor is withdrawn; the available output does not support that interpretation.

The separate `FUN_00D507B0` observation remains: one callback found on the stack is invoked and its returned class-like pointer is passed to a virtual method at offset `+0x114` on the new class object. A superclass-relationship interpretation remains plausible for that unknown callback result, but the callback cannot be identified as `LAB_00913540` from this evidence. The decompiler prototype and callback stack mapping need verification in Listing.

**Resolved:** `LAB_00913540` is a conditional pointer-based delegate to `FUN_0083FF50`; no superclass return is visible.

**Unresolved:** exact callback purpose and stack mapping; FortCheatManager parent class; target vtable `+0xD0` implementation; MCP operation-to-HTTP edge; incoming MCP request parser.

Next inspect `FUN_0083FF50`, then map the `FUN_00D507B0` callback arguments in Listing. This corrects the previous next-step assumption without deleting the historical note.
## FCB-015 continuation — 2027-01-01: constructor thunk and likely base constructor

The owner supplied the decompiler output for `LAB_00913540`. It checks the first word of its pointer argument and, when nonzero, calls `FUN_0083FF50` with that pointer. It has a void return and does not provide superclass metadata, withdrawing the earlier superclass-accessor hypothesis.

The owner then supplied `FUN_0083FF50`. It is declared by Ghidra as `__thiscall`, receives an object pointer plus a second argument, calls `FUN_015AA7E0(param_2)` first, then writes `PTR_FUN_027B8FAC` into the object's first word (vtable pointer), initializes numerous member fields, performs one-time asset-like initialization, and returns the object pointer. The sequence of calling `FUN_015AA7E0` before assigning the current vtable is a strong structural match for a derived constructor invoking a base constructor before installing its own vtable.

Because `LAB_00913540` delegates to this routine, it is likely a guarded constructor callback/thunk for the class being initialized by `FUN_0093A270` / `FUN_00D507B0`. The exact callback-slot mapping in `FUN_00D507B0` has not yet been confirmed, and therefore the association with FortCheatManager's class constructor remains a strong hypothesis pending caller Listing verification.

`FUN_0083FF50` also contains a one-time initialization block guarded by `DAT_031889FC` that builds the path-like string `/Game/Building/TextureData/WallOuter/Diffuses/AIDebugTrans`, calls `FUN_008B4650`, and invokes `FUN_025F3A9B(&LAB_02616140)`. It initializes fields including `param_1[0x29] = 0xBF800000`, updates flags at `param_1[0x1C]`, writes values from globals `DAT_031889E4` through `DAT_031889EC`, and invokes `FUN_00D44B80(&DAT_031889F0)`. These are recorded as observed constructor actions only; their exact field meanings are not assigned.

**Resolved:** `LAB_00913540` conditionally delegates to constructor-like `FUN_0083FF50`; that routine calls `FUN_015AA7E0` before writing its own vtable and initializing fields. `FUN_015AA7E0` is the strongest current candidate for the base-class constructor.

**Unresolved:** verify `LAB_00913540`'s exact constructor callback slot; identify the class/base represented by `FUN_015AA7E0`; identify the separate superclass accessor; map the receiver's runtime class and virtual slot `+0xD0`; trace the MCP operation to HTTP send; locate the incoming request parser.

Next inspect `FUN_015AA7E0` decompiler output. If its body does not reveal the parent class, inspect its vtable/global references and confirm the callback slot from the `FUN_00D507B0` caller Listing.
## FCB-015 continuation — 2027-01-01: FUN_015AA7E0 constructor layer

The owner supplied `FUN_015AA7E0` decompiler output. This function calls `FUN_00D9EC20(param_2)` first, writes `PTR_FUN_02C1A34C` into the instance's first word (vtable pointer), then zeroes/sets member fields. It calls `FUN_019F3750(L"/Script/Engine")` and stores the returned value at `param_1[8]`, byte offset `+0x20`.

The constructor chain is now: `LAB_00913540` (guarded thunk) → `FUN_0083FF50` → `FUN_015AA7E0` → `FUN_00D9EC20`. Both known constructor-like helpers call the next function before installing their own vtable pointer. This is consistent with a series of base-to-derived constructor stages. The exact class names and formal inheritance edges remain unproven.

The `/Script/Engine` string is passed to `FUN_019F3750`, but the return value is not yet identified; its storage at `+0x20` is not sufficient to call it a superclass pointer. The function also updates bits in `param_1[9]`, zeroes indices `0x0F`–`0x14`, writes constants `0x41B80000`, `0x41A80000`, `0x461C4000`, and `0x41F00000` to indices `0x0B`, `0x0C`, `0x0A`, and `0x0D`, and writes byte `2` at index `0x0E`. These values are recorded without guessing property semantics.

**Resolved:** one more constructor-like layer identified, with `FUN_00D9EC20` now the next parent-constructor candidate; `/Script/Engine` lookup observed at field offset `+0x20`, semantic role unknown.

**Unresolved:** identify `FUN_00D9EC20`/its vtable; exact class inheritance and callback slot mapping; FortCheatManager superclass; receiver vtable `+0xD0`; HTTP send edge; inbound MCP request parser.

Next inspect `FUN_00D9EC20` decompiler output.
## FCB-015 continuation — 2027-01-01: UObject base-constructor layer identified

The owner supplied the decompiler output for `FUN_00D9EC20`. The routine installs `PTR_FUN_027411C0` as the instance vtable, calls `FUN_00D704D0`, validates the active object-construction initializer, writes the current object pointer into the initializer, clears a byte at initializer offset `+0x0A`, and returns the instance pointer.

Its embedded CoreUObject diagnostic identifies source file `Engine/Source/Runtime/CoreUObject/Private/UObject/UObjectGlobals.cpp`, line `0x8BD`, and message `UObject(const FObjectInitializer&) constructor called but it's not the object that's currently being constructed with NewObject...`. The code conditionally emits this diagnostic when the construction-state global is set and the initializer's existing object pointer is non-null and differs from the object currently entering the constructor.

This is strong evidence that `FUN_00D9EC20` is the UObject FObjectInitializer constructor path. The observed constructor call chain is now `LAB_00913540` → `FUN_0083FF50` → `FUN_015AA7E0` → `FUN_00D9EC20`. The calls occur before each outer helper installs its own vtable pointer, consistent with layered constructor execution. Exact class names and formal inheritance edges for the intermediate routines remain unresolved.

The earlier `/Script/Engine` lookup performed by `FUN_015AA7E0` and stored at object offset `+0x20` does not, by itself, identify a superclass pointer. The current finding establishes the UObject base layer only; it does not name the intermediate class or FortCheatManager's parent class.

**Resolved:** `FUN_00D9EC20` is strongly identified as the UObject FObjectInitializer constructor path through its source diagnostic and initializer handling.

**Unresolved:** intermediate class names and FortCheatManager parent; callback argument mapping in `FUN_00D507B0`; runtime target class and virtual slot `+0xD0`; HTTP request/send edge; incoming MCP request parser.

Next verify class-construction callback argument roles and superclass metadata in Listing at the `FUN_0093A270` / `FUN_00D507B0` call site. The UObject base layer is reached; further constructor descent is not the priority.
## FCB-015 correction/resolution — 2027-01-01: superclass callback is FUN_009548A0

The owner supplied Listing for the `FUN_0093A270` FortCheatManager setup call to `FUN_00D507B0` at `0x0093A270–0x0093A2B7`. The 15 stack arguments are pushed in reverse order. Mapping from the call-entry stack offsets identifies `FUN_009548A0` at entry `ESP+0x34` (13th argument) and `LAB_00913540` at entry `ESP+0x28` (10th argument). In `FUN_00D507B0`, the callback at `in_stack_00000034` is invoked and its returned pointer is passed to the newly created class object's virtual slot `+0x114`. That callback therefore supplies the superclass/class-parent pointer. **The correct FortCheatManager superclass accessor is `FUN_009548A0`.**

`LAB_00913540` is a different callback at `+0x28`. Its previously supplied body conditionally delegates to constructor-like `FUN_0083FF50`; that routine calls `FUN_015AA7E0`, which calls the UObject FObjectInitializer constructor path `FUN_00D9EC20`. This is consistent with the class-constructor callback role, not the superclass callback.

This supersedes the earlier hypothesis that `LAB_00913540` might be the superclass accessor. The actual class-parent name is not yet known until `FUN_009548A0` is inspected.

**Resolved:** argument mapping establishes `FUN_009548A0` as the parent-class accessor (stack offset `+0x34`) and `LAB_00913540` as a separate guarded constructor callback (`+0x28`).

Next inspect `FUN_009548A0` decompiler output to identify the parent class metadata returned for FortCheatManager.
## FCB-015 continuation — 2027-01-01: superclass callback package lookup

The owner supplied the decompiler output for `FUN_009548A0`, established by the `FUN_00D507B0` stack mapping as the `FortCheatManager` superclass callback. It consists of a call to `FUN_019F6CB0(L"/Script/Engine")` followed by return. Ghidra currently declares it `void` and does not display an explicit return value.

`FUN_00D507B0` invokes the callback and treats the callback's result as a class-like pointer passed to the new class object's vtable offset `+0x114`. Therefore the decompiler's void prototype may be incomplete or incorrect; the machine Listing must establish whether the helper's `EAX` result is preserved through the callback's return. The `/Script/Engine` string is the helper's package argument, not proof that the parent class is literally named Engine.

**Resolved:** `FUN_009548A0` delegates to `FUN_019F6CB0` with `/Script/Engine`; its role as the callback at stack `+0x34` is already established.

**Unresolved:** actual return value/ABI and exact parent class; receiver vtable `+0xD0` target; reflected operation-to-HTTP send edge; inbound MCP request parser.

Next inspect `FUN_019F6CB0` decompiler output and, if needed, Listing for the wrapper's return path.
## FCB-015 continuation — 2027-01-01: FortCheatManager parent class resolved

The owner supplied `FUN_019F6CB0` decompiler output. It lazily invokes `FUN_00D507B0` with class name `CheatManager`, storage `DAT_0326A49C`, package/config metadata for `Engine`, and class callbacks, then returns `DAT_0326A49C`.

The previously verified `FortCheatManager` setup call maps `FUN_009548A0` to callee-entry stack offset `+0x34`. `FUN_00D507B0` invokes that callback and passes its return value to the new class object's virtual method at `+0x114`, the class-parent assignment path. `FUN_009548A0` calls `FUN_019F6CB0(L"/Script/Engine")`. Therefore the parent-class accessor resolves `/Script/Engine.CheatManager`, and **`FortCheatManager` (`/Script/FortniteGame`) derives from `CheatManager` (`/Script/Engine`)**.

The intermediate constructor-like routines `FUN_0083FF50` and `FUN_015AA7E0` are still not assigned exact class names. Their chain down to `FUN_00D9EC20` confirms the UObject FObjectInitializer constructor path but does not independently name those intermediate types.

**Resolved:** direct superclass relationship: `FortCheatManager` → `CheatManager` (Engine package).

**Unresolved:** exact intermediate constructor class names; dynamic runtime receiver class beyond FortCheatManager compatibility; concrete virtual slot `+0xD0` implementation; operation-to-HTTP send edge; incoming MCP request parser.

Next return to the operational path: map the `+0xD0` vtable target and trace the reflected operation to HTTP request creation/send.
## FCB-015 continuation — 2027-01-01: FortCheatManager direct parent resolved

The owner supplied the decompiler output for `FUN_019F6CB0`. It lazily calls `FUN_00D507B0` to register/obtain a class named `CheatManager` in package/config `Engine`, stores the UClass-like pointer in `DAT_0326A49C`, and returns it.

The FortCheatManager setup Listing maps `FUN_009548A0` to callee-entry stack slot `+0x34`. `FUN_00D507B0` invokes that callback and passes its returned class-like pointer to the newly created class object's virtual slot `+0x114`. `FUN_009548A0` calls `FUN_019F6CB0(L"/Script/Engine")`, which resolves and returns Engine's `CheatManager` class pointer. This resolves the direct superclass relationship as `/Script/FortniteGame.FortCheatManager` → `/Script/Engine.CheatManager`.

The earlier constructor-like sequence through `FUN_0083FF50`, `FUN_015AA7E0`, and `FUN_00D9EC20` is consistent with object construction through the UObject FObjectInitializer path, but the exact class names for the intermediate constructor layers remain unknown.

**Resolved:** FortCheatManager's direct parent is Engine.CheatManager.

**Unresolved:** exact intermediate constructor class names; exact dynamic runtime receiver type; concrete implementation behind receiver vtable `+0xD0`; HTTP request creation/send edge; incoming MCP request parser.

Next return to the reflected operation's `+0xD0` target and connect it toward the HTTP request object and WinINet transport.