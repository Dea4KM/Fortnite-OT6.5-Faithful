# Ghidra MCP Call-Path Analysis — FCB-015

**Record ID:** FCB-015  
**Operation:** Owner-operated, offline Ghidra analysis of MCP configuration references, Fortnite reflected operations, and the generic Unreal WinINet HTTP implementation.  
**Status:** Partial; targeted call-path findings recorded. The MCP host and the exact MCP-to-WinINet call edge remain unresolved.  
**Target:** Main-root UE 4.12.0 / CL 2870186 x86 client only.  
**Evidence:** Ghidra 12.2 import metadata, Symbol Tree imports, references, Listing, and decompiler output supplied by the owner during the analysis session.  
**Boundary:** No game binary, PAK, DLL, cooked asset, Ghidra database, or save data is committed. Only sanitized findings and addresses are recorded.

## 1. Purpose

FCB-015 continues FCB-013's unresolved question: how are `McpClientCommandUrl` and `McpDedicatedServerCommandUrl` resolved to a base URL and passed into the HTTP implementation?

The pass has two strands:
1. Trace Fortnite-specific code that associates MCP URL configuration keys with reflected service operations.
2. Identify the engine HTTP transport and the URL parsing/hostname extraction points.

## 2. Verified analysis environment

The owner installed Amazon Corretto OpenJDK 25.0.5.1.2 (64-bit) and extracted/launched Ghidra 12.2. The owner confirmed:
- `java -version` reports OpenJDK 25.0.5.1 / Corretto 25.0.5.1.2.
- The executable imports as a 32-bit x86 little-endian PE.
- Ghidra metadata's client SHA-256 matches the FCB-013 pinned identity.
- A first analysis attempt ran out of Java heap. A subsequent launch used `GHIDRA_GUI_MAXMEM=15G`; the later analysis reached a PDB warning rather than repeating the reported heap exception.
- The matching PDB was not found. The embedded identifier is GUID `b8fa728c-65aa-4cf3-a059-6a88111bbf4a`, age 1.

The exact final analysis statistics were not captured. The presence of decompiler output for the target functions proves those selected functions could be examined, but this record does not claim a complete or error-free program analysis.

## 3. Main findings

### Client-side operation
- `McpClientCommandUrl` is at Ghidra address `0x027204e0); the owner supplied a long references list (approximately 60 PUSH references).
- The inspected caller `FUN_00864400) prepares hero/building data, creates a callback-bearing object using `FUN_00562d60), associates the key through `FUN_00565c00), then dispatches through `FUN_0091f790).
- The reflected operation name is `AssignWorkerToBuilding`, supported by the registration wrapper around `0x00479c60) and the related global references `DAT_0318a424)/`DAT_0318a428).
- The callback `FUN_008636c0) includes the failure diagnostic `MCP request failed VERSION=%s`.

### Dedicated-server operation
- `McpDedicatedServerCommandUrl` is at `0x02668be0); 15 references were supplied.
- `FUN_00917f50) initializes an object associated with the key. `FUN_00924710) dispatches reflected operation `ConsumeItems`, supported by the registration wrapper around `0x0047a7a0) and globals `DAT_0318a6f4)/`DAT_0318a6f8).
- `FUN_00865d10) is an explicitly labelled `Cheat Consume Items` path.
- `FUN_0056aed0) contains the `FortAbilityTask_CommitAccountCosts.cpp` source marker and dispatches `ConsumeItems` using a label beginning `Commit Ability `. This is evidence of an ability account-cost gameplay path, not merely a cheat path.

### Ability-cost callback
- `FUN_005830b0) logs an MCP out-of-sync diagnostic on the failure branch.
- The success branch conditionally dispatches `ClientForceProfileQuery` through `FUN_00920c90); the reflected name is supported by a registration wrapper around `0x0047a2c0).
- `FUN_00572640) and `FUN_00572580) are the corresponding completion/failure handlers. A log message warns that resources were consumed if the ability disappears after successful consumption.

### Generic HTTP transport
- WinINet imports include `InternetConnectW`, `InternetCrackUrlW`, `HttpOpenRequestW`, and `HttpSendRequestW), among other functions.
- The call at `0x0120df64) invokes `InternetConnectW) inside `FUN_0120dc60). The decompiled function contains source markers from Unreal's `HttpWinInet.cpp`.
- `FUN_0120dc60) obtains a wide string through `FUN_01206ef0), passes it as the hostname argument to `InternetConnectW), then calls `HttpOpenRequestW) and `HttpSendRequestW).
- `FUN_01203480) parses the URL with `InternetCrackUrlW) and splits query text.
- The HTTP request vtable is located at `0x02b02228); the entry at `0x02b02260) points to `LAB_0120a5a0), whose function body contains `ProcessRequest` diagnostics and calls `FUN_0120dc60`.
- `FUN_012023c0) initializes an object with this vtable; `FUN_01202d30) contains the `Destroying FHttpRequestWinInet` diagnostic and closes WinINet handles.

## 4. Critical limitations

The generic Unreal WinINet implementation has been located, but the inspected evidence has **not yet connected a specific Fortnite MCP operation to the particular `FHttpRequestWinInet` instance/call at `0x0120df64)**. That link must be established through the request factory/setter/caller path.

No MCP base hostname has been found. The host may be composed, read from configuration, or supplied dynamically; no value is to be guessed.

Earlier interpretations of helper functions have been narrowed:
- `FUN_00565c00) copies/initializes a UTF-16 key string, not a URL host resolver.
- `FUN_00da3580) is in the Unreal reflected-function lookup path, not HTTP transport.
- `FUN_00d0ac30)/`FUN_00d09c40) are name construction/registration helpers.
- `FUN_00da02d0) is UObject serial-number bookkeeping.
- `FUN_0064f6d0), `FUN_00568bd0), and `FUN_01202d30) are cleanup/destruction paths.
- The exact semantics of `FUN_012074f0) and `FUN_01206c70) remain unverified; they copy indexed strings from 0x20-byte records.
- `ClientForceProfileQuery` is an observed reflected function name and conditional dispatch. Its downstream HTTP effects have not been traced.

## 5. Immediate next action

Inspect `FUN_01205c00), the next unclassified entry in the `FHttpRequestWinInet` virtual table. Determine whether it sets the complete URL or another request property. Then locate the HTTP request factory/constructor callers and trace the caller that supplies the URL. In parallel, trace the value source for the two MCP URL properties through the Fortnite MCP configuration path.

Do not investigate more generic Unreal helpers unless a specific cross-reference requires it. Do not contact retired production endpoints. Keep any local backend implementation separate from authoritative gameplay simulation and preserve normal profile/ability-cost validation.

## 6. Related records

- [FCB-013 MCP client service-contract investigation](MCP-Client-Service-Contract-FCB-013.md)
- [FCB-014 static-analysis tool inventory](Static-Analysis-Tool-Inventory-FCB-014.md)
- [Complete main-root binary inventory](Complete-MainRoot-Binary-Inventory-FCB-012.md)
- [Chronological scan/build log](Scan-and-Build-Log.md)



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


## Follow-up — 2026-12-29: SetURL body and HTTP module initialization

### LAB_0120cb20 confirmed as SetURL

The owner supplied the Listing instructions for the vtable method at address 0x0120cb20:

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

The function preserves the incoming object pointer from ECX in ESI, reads the explicit stack argument, builds a temporary string-backed structure using FUN_012028e0, then passes that result to FUN_01203140 with destination this+0x0C.

The previously inspected FUN_01203140 copies the string-backed structure into its destination and updates its pointer, length, and capacity. This establishes that LAB_0120cb20 assigns the request URL member at this+0x0C; its FString storage tuple is:
- this+0x0C: data pointer;
- this+0x10: current character count;
- this+0x14: allocated capacity.

Combined with the URL getter FUN_025b06c0, ProcessRequest's consumption of this member, the vtable slot order, and the SetURL-like dataflow, LAB_0120cb20 is now **confirmed as the SetURL method** for the inspected request class. This closes the earlier uncertainty about the function's role. The exact source parameter is passed as a string-backed structure pointer; no Epic symbol/PDB name was recovered.

### HTTP module initialization: FUN_0120e600

The function initializes an HTTP subsystem object and its request-factory field:

- Stores param_1 in global DAT_03238e14.
- Writes 0x40000 to param_1+0x24; the meaning of this field/flag remains unresolved.
- Calls FUN_012079f0; its role was not established.
- If DAT_03166d7c is nonzero, it attempts to allocate 0x70 bytes and initialize an alternate object with FUN_01201ff0.
- If the request-factory field at param_1+0x08 is still null, it attempts to allocate 0x2C bytes and initializes the factory with FUN_01202360.
- Loads HTTP settings through the configuration helpers for section HTTP.

The observed default values passed to the config readers are:

| Setting | Default before config override |
|---|---:|
| HttpTimeout | 300.0 seconds |
| HttpConnectionTimeout | -1.0 |
| HttpReceiveTimeout | -1.0 |
| HttpSendTimeout | -1.0 |
| HttpMaxConnectionsPerServer | 16 |
| bEnableHttp | true |
| bUseNullHttp | false |
| HttpDelayTime | 0 |

These are constructor defaults supplied to the config-reading calls, not proof that no INI or runtime override is applied. The actual effective values on startup remain unverified.

### Factory-to-request implementation selection

FUN_01202360 installs vtable PTR_FUN_02b020dc on the factory object. That table contains LAB_01203830 at address 0x02b02118 (offset +0x3C from the table base). The owner-provided decompiler output for FUN_01203830 shows that this virtual method creates a reference-counted request object and selects an implementation using the bUseNullHttp member at param_1+0x29 and global DAT_03166d7c:

- When bUseNullHttp is true, it allocates 0x84 bytes and calls FUN_01202760.
- Otherwise, when DAT_03166d7c is false, it allocates 0x124 bytes and calls FUN_012023c0, the previously identified WinINet request constructor.
- Otherwise, it allocates 0xAC bytes and calls FUN_012020a0.

The meaning of DAT_03166d7c and the identity/semantics of the FUN_012020a0 and FUN_01202760 implementations have not yet been established. Therefore the code proves that WinINet is one selectable implementation, but does not by itself prove which branch the live process selects.

### Interpretation and next target

The generic Unreal HTTP subsystem now has a traced initialization path into its virtual request factory, and the request class's SetURL member assignment is directly established. The Fortnite MCP base-host resolver and the direct MCP-to-HTTP-factory call edge are still unresolved.

**Next targeted inspection:** obtain the References To list for FUN_0120e600 to identify the code/module that initializes this HTTP subsystem. Then pivot back to the Fortnite MCP/BaseServiceMcp call path and locate where its service URL is passed to the request factory. Do not spend more time on unrelated HTTP helper methods.

No local client was launched, no config or PAK was modified, no network request was made, and no new binary or proprietary asset was uploaded during this analysis step.


## Follow-up — 2026-12-29: HTTP subsystem global accessor

The owner supplied the decompilation of FUN_01205580:

~~~cpp
int FUN_01205580(void)
{
  if (DAT_03238e14 == 0) {
    FUN_00d0ab40(&DAT_02af81a8,1,1);
    FUN_01482670();
  }
  return DAT_03238e14;
}
~~~

This function reads and returns the global HTTP subsystem pointer DAT_03238e14. If the pointer is null, it invokes a registration/setup helper with DAT_02af81a8, then calls FUN_01482670() before returning the global. The control flow is consistent with a lazy accessor that ensures the subsystem is registered/initialized before returning it; the exact semantics of both helpers and the object represented by DAT_02af81a8 remain unverified.

This is an engine-level subsystem access point, not yet a Fortnite MCP request caller. The next targeted function is FUN_01482670, to determine whether it registers/loads the HTTP module or follows another initialization path. Keep the distinction between subsystem initialization and an actual MCP request call edge.

No local client was launched and no config, PAK, or network activity occurred during this inspection.


## Follow-up — 2026-12-29: HTTP subsystem accessor's registry lookup

The owner supplied the decompilation of FUN_01482670, called by FUN_01205580 when DAT_03238e14 is null. The function calls FUN_00d02550, checks an entry with FUN_00d03e30, conditionally obtains a managed/reference-counted object through FUN_00d040a0, then calls FUN_00d03110 to obtain and return a pointer. It releases the temporary reference-counted object before returning.

The control flow is consistent with a synchronized keyed registry or module-interface lookup. The exact meanings of FUN_00d02550, FUN_00d03e30, FUN_00d040a0, and FUN_00d03110 have not yet been verified, so it is not yet safe to label this definitively as Unreal's module manager or a specific module-load routine.

The relationship to HTTP remains indirect: FUN_01205580 invokes FUN_00d0ab40(&DAT_02af81a8,1,1), then FUN_01482670, then returns DAT_03238e14. This suggests a registration/lookup sequence associated with the HTTP subsystem accessor, but the identity of DAT_02af81a8 and the registry key/arguments still need confirmation.

**Next targeted inspection:** decompile FUN_00d03110, which produces the pointer returned by FUN_01482670. After that, inspect FUN_00d040a0 if needed to understand how the managed reference is obtained. Also inspect the data/type at DAT_02af81a8 if the registry key remains unclear. Do not equate this generic registry mechanism with the Fortnite MCP request path until a concrete caller/consumer establishes that link.

No client launch, config or PAK modification, network request, or proprietary-file upload occurred during this inspection.


## Follow-up — 2026-12-29: registry entry lookup helper

The owner supplied the decompilation of FUN_00d03110. Its visible behavior is:

- calls FUN_00ca2ec0 before examining the registry structure;
- calls FUN_0137a4e0 with the supplied key components to obtain a slot/index;
- addresses an entry using a base pointer at this+0x0C and a 0x18-byte entry stride;
- obtains a stored object/reference from the entry;
- calls FUN_00cac450 before returning;
- on a miss, writes two null values to the output pair;
- on a hit, copies two fields from the stored object into the output pair and increments a reference count associated with the second field.

This is strong evidence for a synchronized keyed-registry lookup that returns a managed/reference-counted object pair. The exact data types, key semantics, and meanings of the lock helpers have not been independently recovered. The function's current Ghidra prototype/call mapping should also be treated cautiously because FUN_01482670's decompiler call rendering does not expose all apparent parameters cleanly.

The HTTP accessor chain is now:
- FUN_01205580 checks global DAT_03238e14 and calls FUN_00d0ab40(&DAT_02af81a8,1,1) followed by FUN_01482670 if null;
- FUN_01482670 checks/obtains a registry entry using FUN_00d03e30 and FUN_00d040a0, then calls FUN_00d03110 and releases a temporary reference;
- FUN_00d03110 performs the synchronized indexed lookup and returns a reference-counted object pair.

**Next targeted inspection:** examine FUN_0137a4e0, which resolves the supplied key to a registry slot/index. This may reveal whether the key is a name, type identifier, or another registration key. Keep the module-manager interpretation provisional until the key type and caller context are established. This is still generic subsystem registration/access, not a Fortnite MCP request call edge.

No local client launch, config/PAK modification, network request, or proprietary-file upload occurred during this inspection.


## Follow-up — 2026-12-29: two-part registry hash lookup

The owner supplied the decompilation of FUN_0137a4e0. It performs a hash-table lookup using a two-component key:

- Reads the two 32-bit key values from param_3[0] and param_3[1].
- Computes the bucket hash from their sum.
- Selects a bucket using a bitmask derived from the bucket count minus one.
- Selects either an inline bucket array at param_1+0x0C or an external bucket-array pointer at param_1[0x0D].
- Traverses a linked bucket chain. Each registry entry has a 0x18-byte stride; the first two 32-bit fields are compared against the two key components, and the next-chain index is read from entry offset +0x10.
- Writes the matching entry index to param_2, or -1 on a miss.

This establishes that the registry's direct lookup key is a pair of 32-bit values rather than a plain string. Its shape is compatible with an Unreal FName-like pair (comparison index and number), but the actual key type has **not** been proven. The function also checks param_1[1] against param_1[0x0B] before performing the lookup; the meaning of that guard remains unresolved.

The registry access chain is now better characterized structurally: FUN_00d03110 calls FUN_0137a4e0 to resolve the two-part key to an entry index, then retrieves and reference-counts the stored object pair. This still does not identify the registered subsystem by name.

**Next targeted inspection:** inspect the data at DAT_02af81a8, which FUN_01205580 passes to FUN_00d0ab40 immediately before calling FUN_01482670. Capture the Listing representation (bytes/defined type/string if any) and references to this address. This may identify the registration descriptor or module key associated with the HTTP subsystem. If the data is not self-describing, inspect FUN_00d0ab40 next. Do not label the two-part key as FName without confirming its construction or type.


## Follow-up — 2026-12-29: references to DAT_02af81a8

The owner supplied the References To list for DAT_02af81a8. Ghidra reports 21 references, including uses from FUN_01205580 (the lazy HTTP subsystem accessor), FUN_012055b0, the request factory and multiple HTTP request/transport functions including FUN_0120dc60. The references are concentrated in the 0x0120xxxx HTTP implementation region.

The Listing currently shows only the first byte at this address as undefined data: 0x48 ('H'). This is insufficient to identify the complete object or string. It may be the beginning of a textual identifier such as "HTTP", but that remains an unverified hypothesis until the subsequent bytes, encoding, terminator, and data references are examined.

The presence of many references across the HTTP subsystem supports treating DAT_02af81a8 as a shared HTTP-related constant/descriptor candidate. It does not yet prove its exact type or that it is the MCP BaseServiceMcp name.

**Next targeted inspection:** view at least 16–32 consecutive bytes beginning at 0x02af81a8 (preferably using the Bytes window), and check whether Ghidra recognizes a null-terminated ASCII or UTF-16 string or a structured data item. Do not define it as a string unless the bytes support that type. If it is not self-describing, inspect the decompilation and assembly around FUN_01205580's call to FUN_00d0ab40 and examine another representative reference such as FUN_012055b0.

No local client launch, config/PAK modification, network request, or proprietary-file upload occurred during this inspection.


## Follow-up — 2026-12-29: HTTP subsystem name literal identified

The owner supplied the bytes beginning at DAT_02af81a8:

~~~text
48 54 54 50 00 00 00 00 20 00 20 00 20 00 20 00
20 00 25 00 73 00 00 00 44 3A 5C 42 75 69 ...
~~~

The first five bytes are ASCII "HTTP" followed by a null terminator. This confirms that DAT_02af81a8 begins with the literal string "HTTP". The following bytes at offsets +0x08 onward resemble a separate UTF-16 sequence (five spaces followed by "%s" and a terminator); at +0x18 the bytes begin an ASCII path-like sequence "D:\\Bui...". The complete layout and boundaries of these neighboring data items have not been established, so they should not be treated as one combined string or structure without further inspection.

FUN_01205580 passes the address of this "HTTP" literal to FUN_00d0ab40 with arguments 1,1 before invoking FUN_01482670 when the HTTP subsystem global is null. The 21 xrefs are concentrated in the HTTP implementation. This strongly supports "HTTP" as the subsystem/module identifier used by this accessor/registration path. However, the exact semantics of FUN_00d0ab40, the registry key representation, and whether the two-part registry key in FUN_0137a4e0 corresponds directly to this literal remain unresolved.

**Next targeted inspection:** decompile FUN_00d0ab40, the helper receiving ("HTTP",1,1) from FUN_01205580. Determine whether it constructs/resolves an FName-like identifier, registers a subsystem, or performs another operation. Keep the two-part key type unconfirmed until that function or its callers establish it.

No local client launch, config/PAK modification, network request, or proprietary-file upload occurred during this inspection.

## Follow-up — 2026-12-29: HTTP name construction call-site ABI

The owner supplied the Listing around FUN_01205580's call to FUN_00d0ab40:

~~~asm
01205589  SUB ESP,0x8
0120558C  MOV ECX,ESP
0120558E  PUSH 0x1
01205590  PUSH 0x1
01205592  PUSH BYTE_02af81a8 ; string begins "HTTP"
01205597  CALL FUN_00d0ab40
0120559C  CALL FUN_01482670
012055A1  MOV EAX,[DAT_03238e14]
012055A6  ADD ESP,0x8
~~~

This resolves the key pointer setup at the caller: an 8-byte local is reserved, ECX is set to the address of that local, and the string pointer for "HTTP" is passed on the stack, along with two integer 1 arguments. FUN_00d0ab40's decompilation treats its first parameter as the output structure pointer and writes two 32-bit fields (param_1[0], param_1[1]). Its string processing and name-table lookup helper FUN_00d09d80 produce a name index plus numeric suffix/instance value. The output structure is therefore strongly consistent with an Unreal FName representation; the call-site construction of "HTTP" into an 8-byte pair makes the FName interpretation substantially stronger than the hash-table shape alone.

The call to FUN_01482670 follows immediately, while the 8-byte local remains allocated. The caller does not show additional explicit pushes for this second call; the exact ABI/prototype by which FUN_01482670 receives the just-constructed pair is still unresolved. The decompiler output of FUN_01482670 uses two key values in registry lookup operations, which is consistent with the FName pair, but direct register/stack mapping must still be verified from its entry instructions and this call site. One of the pushed 1 values may be an additional/unused parameter under the currently recovered FUN_00d0ab40 prototype; do not silently discard the extra stack argument until the callee's stack offsets are checked.

**Next targeted inspection:** inspect the first 20–30 Listing instructions at FUN_01482670 and the first instructions after the CALL FUN_00d0ab40 at 0x01205597, preserving register and stack context. Determine how the two FName fields in the local 8-byte object are passed into FUN_01482670. Then inspect additional direct callers of FUN_01482670, if any. Do not edit prototypes until the call ABI is understood.

No local game launch, config/PAK modification, network request, or proprietary-file upload occurred during this inspection.


## Follow-up — 2026-12-29: HTTP subsystem registry-key ABI confirmed

The owner supplied the entry Listing for FUN_01482670. Its first instructions include:

~~~asm
01482670  SUB ESP,0x8
01482673  PUSH ESI
01482674  PUSH EDI
01482675  CALL FUN_00d02550
0148267A  PUSH dword ptr [ESP + 0x18]
0148267E  MOV ESI,EAX
01482680  PUSH dword ptr [ESP + 0x18]
01482684  MOV ECX,ESI
01482686  CALL FUN_00d03e30
~~~

Accounting for the stack adjustments, the two pushes at 0x0148267A and 0x01482680 read the two 32-bit stack arguments supplied to FUN_01482670, in reverse order, and forward them to FUN_00d03e30 with the registry object in ECX. FUN_01482670's prior decompiler prototype showed no arguments, but this Listing proves that it consumes two stack arguments. Its current Ghidra signature is incomplete/incorrect for this call pattern.

The caller FUN_01205580 reserves an 8-byte local, sets ECX to that local, pushes two 1 values and the pointer to the literal "HTTP", then calls FUN_00d0ab40. The helper writes two 32-bit output fields after resolving the text through the global name table. The caller immediately invokes FUN_01482670 without intervening stack adjustment, then adds 8 to ESP after the call. This places the two fields of the local name pair in the argument positions consumed by FUN_01482670.

Together, the caller and callee Listing establish the dataflow:
1. Construct the two-word name key for "HTTP" into an 8-byte local.
2. Pass the two words as stack arguments to FUN_01482670.
3. FUN_01482670 forwards the pair to FUN_00d03e30 for a registry lookup/check.

The key is therefore strongly identified as an Unreal FName-style pair, and its use as the key for retrieving the HTTP subsystem registry entry is now directly supported by the call-site and callee dataflow. The exact recovered engine symbol/class name for FUN_01482670 and FUN_00d03e30 is still unknown. One extra pushed 1 in the FUN_00d0ab40 caller and the constructor helper's full parameter semantics should be resolved from its complete prototype/epilogue rather than inferred solely from the current decompiler signature.

**Next targeted inspection:** decompile FUN_00d03e30, which receives the registry object in ECX and the two name-key words on the stack. Determine whether it tests for an existing registered subsystem, returns a status, or performs another registry operation. Then inspect the remaining body of FUN_01482670 only if needed to identify the subsequent load/create path. Do not spend further time on the already established key construction.

No local client launch, config/PAK modification, network request, or proprietary-file upload occurred during this inspection.


## Follow-up — 2026-12-29: HTTP registry entry state check

The owner supplied the decompilation of FUN_00d03e30. The function receives a registry object as this and two 32-bit key components as explicit arguments. It:

- copies the key pair to a local 8-byte structure;
- acquires the registry lock using FUN_00ca2ec0;
- calls FUN_0137a4e0 to locate the matching 0x18-byte registry entry;
- obtains the stored wrapper/object pointer from entry offset +0x08 when found;
- calls FUN_00cac450 to release/finish the guarded lookup;
- checks an integer field at offset +0x1C in the stored object when an entry exists.

The return expression normalizes the low byte to a boolean-like state: if there is no entry, or the object field at +0x1C is zero, the low byte is cleared; if the entry exists and that field is nonzero, the low byte is set to 1. The caller FUN_01482670 stores the return in a char and branches on zero/nonzero. This is consistent with a registry presence/readiness predicate for the named subsystem. The semantic meaning of the object field +0x1C is not yet proven, so it should be described only as a nonzero state field, not definitively as "loaded" or "initialized".

The call chain from FUN_01205580 is now:
1. Build the two-word name key from the literal "HTTP".
2. Pass the key to FUN_01482670.
3. FUN_01482670 uses FUN_00d03e30 to test whether a matching registry entry has a nonzero state field at object +0x1C.
4. When the test is false, FUN_01482670 calls FUN_00d040a0 to obtain/create a managed reference or resolve the entry.
5. It then uses FUN_00d03110 to retrieve the object/interface pair and increments the relevant reference count.

This strongly resembles a module/subsystem manager lookup with a conditional resolution/load path, but the exact class and source-level function names have not been recovered.

**Next targeted inspection:** inspect FUN_00d040a0, the helper called by FUN_01482670 when the "HTTP" registry check returns false. Determine whether it loads, creates, registers, or retrieves the named subsystem. Preserve its caller/callee Listing context because the Ghidra prototype for FUN_01482670 is incomplete and its stack arguments were recovered from assembly.

No local client launch, config/PAK modification, network request, or proprietary-file upload occurred during this inspection.


## Follow-up — 2026-12-29: conditional registry-resolution wrapper

The owner supplied the decompilation of FUN_00d040a0:

~~~cpp
undefined4 FUN_00d040a0(undefined4 param_1,undefined4 param_2,undefined4 param_3,undefined4 param_4)
{
  FUN_00ca23e0();
  FUN_00d040d0(param_1,param_2,param_3,&param_4,param_4);
  return param_1;
}
~~~

This is a thin wrapper. It calls FUN_00ca23e0, delegates the substantive operation to FUN_00d040d0, and returns param_1. The inner helper receives the first three arguments, the address of the fourth local argument, and the fourth argument value. The exact meanings of FUN_00ca23e0 and the argument roles are not yet established; the current Ghidra prototype/call mapping should be checked against Listing before assigning source-level semantics.

This wrapper does not itself show whether the operation loads, creates, registers, or retrieves the HTTP subsystem. The decisive work is in FUN_00d040d0.

**Next targeted inspection:** decompile FUN_00d040d0 and, if its prototype obscures the arguments, inspect its entry Listing alongside the call from FUN_00d040a0. Do not infer the role of FUN_00ca23e0 from this wrapper alone.

No local client launch, config/PAK modification, network request, or proprietary-file upload occurred during this inspection.


## Follow-up — 2026-12-29: ModuleManager static module-loading path identified

The owner supplied the complete decompilation of FUN_00d040d0, which is called through the conditional wrapper FUN_00d040a0 from FUN_01482670. This function contains embedded source-path and diagnostic strings identifying its implementation as Unreal Engine Core's module manager code:

- Source path: Engine/Source/Runtime/Core/Private/Modules/ModuleManager.cpp
- Diagnostic: "Module '%s' not found - its StaticallyLinkedModuleInitializers function is null."
- Diagnostic: "ModuleManager: Unable to load module '%s' because InitializeModule function failed (returned NULL pointer.)"

Its observed behavior is the module-resolution/loading sequence:
1. Search the module registry for the requested name and inspect the existing entry.
2. If the module is already initialized, obtain its current module-interface pointer and return/update the reference-counted output.
3. Otherwise search the statically linked module-initializer table.
4. If no initializer exists, log the missing statically linked initializer and write failure reason 1.
5. If found, invoke the initializer object through its vtable at offset +0x30 to obtain the module interface.
6. Wrap/store the returned module interface in a reference-counted object. If initialization returns null, log the InitializeModule failure and write failure reason 4.
7. If initialization succeeds, invoke the module interface's virtual method at offset +0x04 (consistent with the module startup callback), notify the module-loaded path via FUN_01e6f740, and return the module interface through the reference-counted output.

The exact original symbol name for FUN_00d040d0 is not recovered, but this strongly matches the FModuleManager load-module-with-failure-reason path. Do not assign the exact C++ function name as proven without an exact matching source/symbol map.

### Consequence for the HTTP accessor

The previously traced caller constructs the two-word name key from the literal "HTTP", then calls FUN_01482670. Its conditional path reaches FUN_00d040a0 and FUN_00d040d0. This establishes that the accessor is using Unreal's module manager to retrieve/load the statically linked module registered under "HTTP". The HTTP module's initialization function is the previously inspected FUN_0120e600, which sets the global DAT_03238e14, constructs the request factory and reads HTTP configuration values.

The generic module-manager branch has now answered its main question and should not be expanded further without a new contradiction. The remaining project-relevant objective is the direct connection from Fortnite's MCP/service client code into the HTTP module/request factory.

**Next targeted inspection:** return to the direct references to FUN_01205580 (the HTTP module accessor). Inspect the caller FUN_01480040, which calls the accessor at 0x01480622 and 0x01480C3C. Decompile the complete function and check for MCP/service route construction, request creation, SetURL, headers, verb and ProcessRequest calls. Treat it as a candidate caller only; its Fortnite MCP role is not established yet. If it is unrelated, choose another caller outside the 0x0120xxxx HTTP implementation and classify it from its own strings and dataflow.

No client launch, config/PAK modification, network request, or proprietary-file upload occurred during this inspection.


## Follow-up — 2026-12-29: classify FUN_01480040 as AnalyticsET, not MCP

The owner supplied the full decompilation of FUN_01480040. Its embedded source paths identify it as Unreal Engine's AnalyticsET implementation:

- Engine/Source/Runtime/Analytics/AnalyticsET/Private/AnalyticsET.cpp, source line 0x14E (CollectData logging).
- The same AnalyticsET.cpp source path at line 0x178 (SendEvent logging).

The function builds analytics request URLs with relative paths:
- CollectData.1?SessionID=%s&AppID=%s&AppVersion=%s&UserID=%s
- SendEvent.1?SessionID=%s&AppID=%s&AppVersion=%s&UserID=%s&EventName=%s%s

It builds payload fields including Events, EventName, DateOffset and IsEditor, plus event attributes named AttributeNameN / AttributeValueN. For CollectData it prepares Content-Type: application/json; charset=utf-8. For SendEvent it prepares Content-Type: text/plain. It uses POST and obtains the HTTP module through FUN_01205580 before making virtual HTTP-interface calls.

This is a confirmed higher-level consumer of the generic HTTP module, but it is **analytics telemetry, not Fortnite MCP/profile/service traffic**. Its relative request paths and query parameters are AnalyticsET-specific. Do not treat CollectData.1 or SendEvent.1 as MCP routes, and do not use this function to infer the MCP BaseServiceMcp host.

The caller inspection remains useful because it confirms the HTTP module accessor is used by a distinct engine service layer. It does not close the target MCP-to-HTTP call edge.

**Next targeted inspection:** classify another direct caller of FUN_01205580 outside the AnalyticsET cluster, starting with FUN_0070dbd0 (call site 0x0070dc6b). Decompile the complete function and look for MCP-specific strings/route templates, profile operations, request URL construction, HTTP methods and headers. If it is another unrelated consumer, classify it and move to another caller rather than assuming it is MCP.

No local client launch, config/PAK modification, network request, or proprietary-file upload occurred during this inspection.


## Follow-up — 2026-12-29: Fortnite health-ping HTTP consumer

The owner supplied the complete decompilation of FUN_0070dbd0. Its embedded source path and diagnostic identify it as FortniteGame code:

- Source: FortniteGame/Source/FortniteGame/Private/FortGlobals.cpp
- Diagnostic: "Starting health ping for %s. URL: %s"

The function accepts two string-like structures after its this pointer. The diagnostic uses one as the health-ping identifier and the other as the URL. It obtains the HTTP subsystem through FUN_01205580 and invokes the subsystem object's virtual method at offset +0x20, which returns an object/reference-counted pair consistent with a newly created HTTP request.

It then:
- prepares a callback path involving FUN_006fb8a0 and FUN_006d4be0;
- copies the supplied URL string into a temporary buffer and passes that buffer, its length, callback-related data and timing data through the callback/helper setup;
- invokes additional HTTP request virtual methods at offsets +0x28, +0x24 and +0x38;
- passes a four-character UTF-16 buffer sourced from DAT_026efbfc to the +0x24 method, consistent with configuring the HTTP verb;
- finally invokes the +0x38 method, which aligns with the previously identified ProcessRequest slot on the WinINet request vtable.

This is the first inspected consumer from FortniteGame source, rather than a generic Engine module. It confirms that FortniteGame uses the shared HTTP subsystem for a health-ping request. It is not yet evidence that this specific request is an MCP/profile operation. The function calls itself a health ping, and its URL is supplied by the caller rather than constructed from a known MCP route here.

### Remaining ambiguity in this decompilation

The indirect call at request vtable offset +0x3C receives several callback/buffer/timing arguments; the decompiler does not expose a reliable recovered method signature for it. The URL buffer is passed through this callback/helper sequence. A later call at offset +0x28 is rendered with no explicit arguments despite the earlier identification of that slot as SetURL. The call-site ABI/prototype therefore needs inspection in Listing before claiming that this function directly calls SetURL with the supplied URL. Likewise the exact HTTP verb string at DAT_026efbfc is not yet decoded.

**Next targeted inspection:** in the Decompiler, select each of these indirect-call statements and let Ghidra synchronize the Listing cursor:
- request vtable offset +0x3C
- request vtable offset +0x28
- request vtable offset +0x24
- request vtable offset +0x38

Copy the assembly around those call sites, including argument setup and the CALL instructions. This will resolve the actual request-interface method mapping and show whether the supplied health-ping URL reaches SetURL. Also inspect the bytes at DAT_026efbfc after the call ABI is understood to identify the verb. If this path turns out to be only a generic health check, move to another FortniteGame caller that references the MCP route/config properties.

No local client launch, config/PAK modification, network request, or proprietary-file upload occurred during this inspection.


## Follow-up — 2026-12-29: health-ping SetURL call confirmed in Listing

The owner supplied the Listing around the request calls in FUN_0070dbd0:

~~~asm
0070dd13  MOV EAX,dword ptr [EBX]
0070dd15  MOV ECX,EBX
0070dd17  PUSH dword ptr [ESP + 0x2C]
0070dd1B  CALL dword ptr [EAX + 0x28]
~~~

This confirms that the call at request vtable offset +0x28 is not parameterless: the caller pushes one explicit stack argument. EBX is the request-object receiver in this block (the decompiler's corresponding request pointer is piVar2); ECX is set to EBX as this, and the call dispatches through the request vtable's +0x28 slot previously identified as SetURL. This resolves the apparent discrepancy in the decompiler, which rendered the indirect call with no explicit arguments.

The function's initial diagnostic labels param_2 as the URL ("Starting health ping for %s. URL: %s", with the URL represented by param_2), while param_3 is the health-ping name/identifier. Later it copies param_3 to a temporary buffer before the callback/helper call, then invokes SetURL with the stack argument at ESP+0x2C. This is consistent with the URL parameter being supplied to SetURL, but the exact relationship between that stack slot and the original param_2 should still be confirmed by tracing the stack slot's initialization or correcting the prototype.

The subsequent call sequence in the full decompilation uses request vtable offset +0x24 with a four-character UTF-16 value sourced from DAT_026efbfc, then calls the request vtable at +0x38, consistent with SetVerb followed by ProcessRequest. The verb bytes have not yet been decoded.

This establishes that FortniteGame's health-ping implementation constructs and processes an HTTP request with an explicit SetURL call. It remains a health-ping service call, not yet identified as an MCP profile/service route.

**Next targeted inspection:** inspect direct references/callers to FUN_0070dbd0 and determine how its URL argument (param_2) is constructed. Also inspect the bytes at DAT_026efbfc to identify the four-character HTTP verb. The caller-supplied URL and route may establish the service being pinged, but do not assume it is MCP until route/config evidence supports that.

No local client launch, config/PAK modification, network request, or proprietary-file upload occurred during this inspection.


## Follow-up — 2026-12-29: health-check orchestration and service URL sources

The owner supplied the decompiler output for `FUN_006fafd0`, which contains all three direct calls to `FUN_0070dbd0`. The enclosing function is a FortniteGame network-diagnostics path (source marker: `FortniteGame/Private/FortGlobals.cpp`; log strings state that network lag has been detected/ceased and diagnostics are being enabled/disabled).

### Observed health checks

In the network-lag detected branch (`param_2 != 0` and `param_3 == 1`), the function:

1. Constructs the identifier `Internet` and the URL `http://www.unrealengine.com`, then calls `FUN_0070dbd0` with the URL structure and identifier structure.
2. When `param_1 != 0), resolves a service-related object through `FUN_00d0ac30` / `FUN_00559360`, obtains the object at offset `+0x15C), constructs the identifier `FortniteService`, and calls an indirect virtual method through a vtable slot at `+0x1C). The returned value is passed to `FUN_0070dbd0` with the identifier.
3. It then obtains a second service-related object at offset `+0x94`, constructs the identifier `IdentityService`, invokes another indirect method through a vtable-derived slot at `+0x1C), and passes that returned value to `FUN_0070dbd0` with the identifier.

The function increments reference counts for the service-related objects before use and releases temporary strings/objects after the health-ping calls. The two provider methods' exact implementations and returned URL values have not yet been recovered.

### Interpretation and boundary

This establishes that `FUN_0070dbd0` is used by a Fortnite-specific health-check system for at least three categories: general Internet connectivity, a Fortnite service endpoint, and an identity-service endpoint. The general Internet URL is hard-coded; the Fortnite and identity URLs are obtained dynamically through service-object virtual calls.

This is **not evidence that the FortniteService or IdentityService health-check URLs are MCP profile endpoints**. No MCP route template, MCP configuration lookup, or direct link to `McpClientCommandUrl` / `McpDedicatedServerCommandUrl` is shown in this caller. Keep the health-ping path distinct from the still-unresolved MCP request path.

### Next targeted inspection

Inspect the two service-provider virtual calls in `FUN_006fafd0` (both use a vtable-derived slot at `+0x1C)) and trace the returned URL string values. Separately decode the four UTF-16 characters at `DAT_026efbfc`, supplied to the health-ping request's SetVerb slot. Then resume the MCP-specific search; do not treat these health-check URLs as MCP hosts unless route/config evidence supports that identification.

No local client launch, PAK/config modification, network request, or proprietary-file upload occurred during this inspection.


## Follow-up — 2026-12-29: health-check HTTP verb confirmed as GET

The owner inspected the bytes referenced by `DAT_026efbfc`, which is passed by `FUN_0070dbd0` to the request vtable slot already identified as SetVerb. The observed bytes are:

- `0x026efbfc`: `47` (`G`)
- `0x026efbfe`: `45` (`E`)
- `0x026efc00`: `54` (`T`)
- `0x026efc02`: `00` (UTF-16LE null terminator)

The code copies 8 bytes from this address. Interpreted as UTF-16LE, the complete value is `GET\0`. Therefore the HTTP health-check requests issued by `FUN_0070dbd0` use the GET verb.

Combined with the caller `FUN_006fafd0`, the confirmed health-check categories are:
- `Internet` → `http://www.unrealengine.com` (literal URL);
- `FortniteService` → URL returned dynamically by a service-object virtual method at vtable offset `+0x1C`;
- `IdentityService` → URL returned dynamically by another service-object virtual method at vtable offset `+0x1C`.

Both dynamic service URL values remain unrecovered. These checks are FortniteGame health diagnostics; this finding does not identify either dynamic URL as an MCP endpoint and does not resolve the MCP-to-HTTP request edge.

### Next direction

The health-check verb subtask is complete. Continue the separate MCP investigation rather than assuming these diagnostic URLs are MCP hosts. A later pass may identify the concrete implementations behind the two service-object virtual methods if their endpoint values become relevant.


## Follow-up — 2026-12-30: MCP callback wrapper stores a weak object reference

The owner supplied decompiler output for `FUN_00562d60`, a constructor-like helper used by the Fortnite MCP caller `FUN_00864400`. It allocates a 0x20-byte object, assigns an initial vtable pointer, initializes a reference-like member through `FUN_00d9f4c0(param_2)`, stores the supplied callback pointer (`param_3)) at object slot `+0x0C`, obtains an additional 8-byte value from `FUN_00c71df0`, then changes the object's vtable pointer to a second table.

The owner then examined `FUN_00d9f4c0`. It reads a pointer from `param_2 + 8` and stores it in the first word of the destination pair. It passes that pointer to `FUN_00da02d0` and stores the returned value in the second word. If `param_2` is null, it instead stores `0xFFFFFFFF` and zero.

The pair of an object pointer and a separately obtained object-identity/serial value is strongly consistent with Unreal's weak UObject reference representation. This interpretation is supported by the previously classified role of `FUN_00da02d0` in UObject serial-number bookkeeping, but the exact recovered type name is not present in the target binary.

**Interpretation:** the MCP callback wrapper retains a weak reference to the associated Unreal object and stores the callback function pointer. This is callback/lifetime bookkeeping, not URL construction and not the HTTP transport call itself. The direct MCP-dispatcher-to-HTTP request edge remains unresolved.

**Next targeted inspection:** return to `FUN_00864400` and follow its dispatch call into `FUN_0091f790`, which resolves and dispatches the reflected MCP operation `AssignWorkerToBuilding`. Focus on the point where the operation key, request data, and callback wrapper are combined; do not expand unrelated UObject reference helpers.


## Follow-up — 2026-12-30: reflected MCP operation dispatch wrapper

The owner supplied the decompiler output for `FUN_0091f790`, which is called from the previously examined Fortnite MCP path `FUN_00864400`.

Observed actions:

- It initializes local string-like structures and calls `FUN_00565c00` with the literal `McpClientCommandUrl`.
- It copies the two supplied string-like inputs (`param_2` and `param_3`) into local temporary storage.
- It assigns `param_4` to a local field.
- It calls `FUN_0091b370(param_5)`; the helper's semantics and the exact role of `param_5` remain unresolved.
- It resolves a reflected function identifier through `FUN_00da3580(DAT_0318a424, DAT_0318a428)`. The referenced globals were previously correlated with the reflected operation name `AssignWorkerToBuilding`.
- It reads the object pointer from `*param_1`, then calls the object's virtual method at byte offset `+0xD0`, passing the resolved reflected identifier and the address of the prepared local data structure beginning at `local_34`.
- It subsequently calls `FUN_0091b370(&local_20)` and `FUN_00919650()`; the exact cleanup/ownership semantics of these helpers are not assigned from this function alone.

### Interpretation and boundary

This function is a Fortnite-side reflected-operation dispatch wrapper associated with the `McpClientCommandUrl` key and the `AssignWorkerToBuilding` reflected operation. It prepares input data and invokes an object-level virtual method with the resolved operation identifier and prepared data.

This is a more direct MCP operation-dispatch stage than the earlier health-check code. However, the virtual call at `+0xD0` is not yet demonstrated to be an HTTP request method, and this function does not itself show a WinINet call or the final URL. The direct MCP-operation-to-HTTP transport edge remains unresolved.

### Next targeted inspection

Inspect `FUN_0091b370`, which this wrapper calls both with `param_5` and with the local temporary structure `&local_20`. Determine its actual behavior before assigning meaning to the callback/data argument. Then continue tracing the object virtual call at `+0xD0` toward the MCP request implementation.


## Follow-up — 2026-12-30: FUN_0091b370 classified as object/string assignment helper

The owner supplied the decompiler output for `FUN_0091b370`, which is called twice by the reflected MCP dispatch wrapper `FUN_0091f790`.

The function compares destination (`param_1`) and source (`param_2`) structures. For the object-like member at the start of the structure:

- If the source has a non-null object and a nonzero state/count field, it calls the source object's virtual method at byte offset `+0x28), passing the destination address.
- If the source is empty, it releases an existing destination object through its virtual method at byte offset `+0x24), passes zero to that method, clears/frees the destination pointer, and resets the destination state field.

It then copies a UTF-16 string-like member from the source structure into the destination, updates its length/capacity fields, and copies an additional 32-bit field.

This is consistent with a structure assignment/copy helper that manages an object-like reference together with a string. The exact interface/type and the semantic meaning of the two virtual methods are not recovered. Do not rename this helper as a specific Unreal type based on this evidence alone.

### Relevance to MCP tracing

In `FUN_0091f790`, this helper is used during preparation/cleanup around the reflected operation dispatch. It does not construct an HTTP URL, invoke WinINet, or prove a connection to the HTTP request object. The useful next target remains the caller object's virtual method at byte offset `+0xD0`, which receives the reflected operation identifier and prepared local data.

**Next targeted inspection:** identify the concrete target of the `+0xD0` virtual call in `FUN_0091f790`. Trace the object at `*param_1` back through `FUN_00864400) to its initialization/vtable, then resolve the `+0xD0` entry. Avoid further generic expansion of `FUN_0091b370` unless a new call-site dependency requires it.


## Follow-up — 2026-12-30: MCP operation is gated by local hero/building lookups

The owner supplied the caller `FUN_00864400`, which invokes `FUN_0091f790`.

Before the MCP dispatch, `FUN_00864400` retrieves a Fortnite-related object/context from `param_1 + 0x18`, then calls `FUN_0084e810(&local_24, iVar1, param_2)`. It checks `local_20 < 2`; on that branch it reports `Unable to find a hero by that name.` If the check passes, it calls `FUN_0084e300(&local_30, iVar1, param_3)` and checks `local_2c < 2`; on failure it reports `No building of that type found in the profile`.

Only when both lookup checks pass does the routine:
- create the callback wrapper with `FUN_00562d60(&local_3c, param_1, FUN_008636c0)`;
- initialize the `McpClientCommandUrl` key through `FUN_00565c00`;
- call `FUN_0091f790(&local_24, &local_30, param_4, local_18)`;
- perform cleanup through `FUN_0064f6d0` / `FUN_00568bd0` and release local strings/references.

The function's error strings and branch order establish that this MCP path is gated by finding a hero and a building in the local profile. It is the `AssignWorkerToBuilding` gameplay operation, not a generic connectivity check.

### Relevance to the +0xD0 target

The first argument passed to `FUN_0091f790` is `&local_24`, which was populated by `FUN_0084e810`. The dispatcher later dereferences its first word and invokes a virtual method at offset `+0xD0`. The exact structure/type produced by `FUN_0084e810`, and the concrete target vtable, are not yet established. Therefore the next useful step is to inspect `FUN_0084e810` and determine what it places in `local_24` (and why `local_20` is tested against 2). Avoid guessing that the virtual target is an HTTP object.



## Follow-up — 2026-12-30: hero lookup returns a profile-associated string; dispatcher ABI needs verification

The owner supplied the decompiler output for `FUN_0084e810`, the hero lookup used by `FUN_00864400`.

Observed behavior:

- It resolves the enum `FortniteGame.EFortItemType` and iterates a collection of profile-related records.
- For each candidate record, it looks up the field `hero_name`.
- It compares that field's UTF-16 value against the caller-supplied name in `param_3`.
- On a match, it allocates/copies the associated string stored at the matched record's `+0x14), with the UTF-16 length read from `+0x18), into the output structure `param_1[0..2]`.
- If no match is found, the output pointer/length/capacity are set to zero.

This is consistent with a profile lookup that resolves a hero display/name field to an associated profile string value. The exact semantic identity of that returned string (for example, an identifier versus another profile field) is not established by this function alone.

### Important ABI/type discrepancy

The output written by `FUN_0084e810` has the layout of a string-like structure (data pointer, length, capacity). However, the decompiler output for `FUN_0091f790` treats its first parameter as an object pointer: it dereferences the first word and performs an indirect call at byte offset `+0xD0`.

The call site in `FUN_00864400` passes `&local_24`, which is also the output location populated by `FUN_0084e810`. These interpretations do not straightforwardly agree. A wrong/incomplete prototype, calling-convention inference, or stack/register argument mapping may be involved. Do not assign a concrete type to this dispatch object or interpret the `+0xD0` target until the actual Listing instructions at the call site and callee entry are checked.

### Next targeted inspection

In the Decompiler for `FUN_00864400`, click the line containing the call to `FUN_0091f790`. Ghidra should synchronize the Listing to that call instruction. Supply the Listing instructions around the call (approximately 8–12 instructions before and 3–5 after). This will establish how `&local_24` is actually passed (ECX versus a stack argument) and let us correct the function prototype/ABI interpretation before proceeding.


## Follow-up — 2026-12-30: FUN_0091f790 hidden this argument resolved at call site

The owner supplied Listing instructions around the call at `FUN_00864400:0x00864570`. The sequence is:

```asm
0086455B  LEA EAX,[ESP+0x2C]       ; local_18
0086455F  MOV ECX,ESI
00864561  PUSH EAX                 ; final stack argument
00864562  PUSH [ESP+0x54]           ; forwarded caller argument
00864566  LEA EAX,[ESP+0x1C]       ; local_30
0086456A  PUSH EAX
0086456B  LEA EAX,[ESP+0x2C]       ; local_24
0086456F  PUSH EAX
00864570  CALL FUN_0091f790
```

This confirms the hidden `__thiscall` argument is passed in ECX. Therefore `FUN_0091f790` receives:
- `param_1` (this) = `ESI`, the calling object in `FUN_00864400`;
- `param_2` = address of `local_24`, the hero lookup's string-like output;
- `param_3` = address of `local_30`, the building lookup's string-like output;
- `param_4` = the forwarded caller argument loaded from the stack;
- `param_5` = address of `local_18`, the callback-related structure.

This resolves the apparent type discrepancy. `FUN_0084e810` writes a string-like structure to `local_24), and that structure is passed as `param_2), not as the dispatch object's `this` pointer. Inside `FUN_0091f790`, the object dereferenced through `param_1` and used for the virtual call at byte offset `+0xD0) is the original calling object carried in ESI.

The `+0xD0) virtual call is therefore an operation-dispatch method on that object. Its concrete implementation and the object's exact class remain unknown; it is not established as an HTTP method.

### Next targeted inspection

Find the callers/references to `FUN_00864400` and inspect the context that supplies its ECX/this pointer. This should help identify the class or object whose vtable contains the `+0xD0) dispatch entry. Do not treat the hero/building string structures as the vtable-bearing object.


## Follow-up — 2026-12-30: outer caller supplies the MCP dispatcher object in EDI

The owner supplied Listing instructions around the only identified call site to `FUN_00864400`, at `0x00A44219). Immediately before the call, the caller executes `MOV ECX,EDI`, then calls `FUN_00864400`. This confirms that EDI is the hidden `__thiscall` object argument (`param_1)) received by `FUN_00864400`.

Inside `FUN_00864400`, this parameter is preserved/referred to as the function's object pointer and is passed onward by the `MOV ECX,ESI` instruction at `0x0086455F` before calling `FUN_0091f790). Thus the object dispatched through `FUN_0091f790)'s vtable slot `+0xD0) is the same caller-supplied object originally held in EDI at `0x00A44219). Its concrete class and the implementation behind the `+0xD0) slot remain unknown.

The surrounding instructions in the outer caller also update a field at `[ESI+0x10]` and prepare the explicit inputs, but the semantic meaning of that field is not established by this call-site excerpt.

### Next targeted inspection

Keep the Listing at `0x00A44219) and use the Decompiler panel to inspect the enclosing function (the function that calls `FUN_00864400`). Supply that enclosing function's decompiled code. We need to trace how its EDI object is obtained/initialized and identify the owning class before following its `+0xD0) virtual slot.


## Follow-up — 2026-12-31: outer wrapper FUN_00a44130 prepares values for the hero/building operation

The owner supplied the decompiler output for `FUN_00a44130`, the enclosing function at the only observed call site `0x00A44219` into `FUN_00864400`.

The function reads state from the object/value passed as `param_1`, including offsets `+0x0C), `+0x10), and `+0x54). Depending on whether the field at `+0x10` is zero, it uses either `FUN_00db0950` with a value selected through `+0x54) or `FUN_00db0930` with the pointer at `+0x0C) to populate temporary three-word string-like structures. It prepares two such local structures plus a further temporary value, updates the state/count field at `+0x10), then calls `FUN_00864400` with the prepared values. The previous Listing at `0x00A44217–0x00A44219` confirms the hidden `this) for `FUN_00864400` is carried in ECX from EDI.

This shows `FUN_00a44130` is an outer value-preparation/wrapper path for the hero/building operation. The exact meanings of the fields and helper-produced strings, and the precise type of the object in EDI, remain unresolved. Do not assign semantic names to these strings or infer that they are URLs.

### Next targeted inspection

Find references/callers to `FUN_00a44130` (click the function label in Listing and press X). Inspect the caller(s) to establish what is passed as `param_1` and where the wrapper's input state originates. This is the next useful step toward identifying the object that ultimately receives the reflected MCP dispatch at vtable offset `+0xD0).


## Follow-up — 2026-12-31: MCP gameplay action handler registration found

The owner supplied Listing instructions around `0x00963800), a DATA reference to `FUN_00a44130`. The surrounding sequence is:

```asm
00963800  PUSH FUN_00a44130
00963805  PUSH "McpHeroAssignToBuilding"
0096380A  PUSH "/Script/FortniteGame"
0096380F  CALL FUN_0093a270
00963814  ADD ESP,0x4
00963817  PUSH EAX
00963818  CALL FUN_00d59420
```

This directly associates the handler function `FUN_00a44130` with the named action `McpHeroAssignToBuilding` in the `/Script/FortniteGame` module. The returned value from `FUN_0093a270` is then passed onward to `FUN_00d59420`. The exact semantics and division of responsibility between those two helpers have not yet been established, so this is recorded as a registration sequence rather than assigning unverified names to either helper.

Adjacent registration sequences in the same code area include:
- `McpGrantSchematicXP` → `LAB_00a44d60`
- `McpHeroAssignToBuilding` → `FUN_00a44130`
- `McpHeroCreate` → `FUN_00a44250`
- `McpHeroDelete` → `LAB_00a44330`
- `McpHeroRename` → `FUN_00a443c0`

These entries establish a group of named FortniteGame MCP gameplay action handlers. Combined with the earlier `FUN_00864400` and `FUN_0091f790` findings, `McpHeroAssignToBuilding` is now tied to a concrete registered gameplay handler, local hero/building lookups, and a reflected dispatch call. The actual HTTP request/transport edge and MCP URL resolution remain unresolved.

### Next targeted inspection

Inspect `FUN_00d59420`, called immediately after the `FUN_0093a270` result is pushed. Determine what it does with the resolved value and how the handler registration is stored. Do not infer the helper's exact name/role from its position alone.


## Follow-up — 2026-12-31: registration helper is a thin forwarding wrapper

The owner supplied the decompiler output for `FUN_00d59420`:

```cpp
void FUN_00d59420(undefined4 param_1,undefined4 param_2,undefined4 param_3)
{
  FUN_00d47270(param_2,param_3);
  return;
}
```

The function does not use `param_1`; it forwards `param_2` and `param_3` to `FUN_00d47270`. No additional registration behavior is visible in this wrapper. The registration sequence following `FUN_0093a270` therefore leads into `FUN_00d47270` for the substantive operation.

**Next targeted inspection:** inspect `FUN_00d47270` and determine how the handler registration value and associated metadata are consumed or stored. Do not assign semantics to the wrapper parameters until the lower helper and call-site ABI are reconciled.


## Follow-up — 2026-12-31: MCP gameplay handler registry storage identified

The owner supplied the decompiler output for `FUN_00d47270`, reached from the `FUN_00d59420` forwarding wrapper. This function maintains a dynamic array on its `this` object:

- array data pointer: object offset `+0x178`;
- current entry count: `+0x17C`;
- allocated capacity: `+0x180`;
- entry size: `0x0C) bytes (three 32-bit words).

The function increments the count and grows/reallocates the array when the new count exceeds capacity. It then writes a 3-word entry at `data + old_count * 0x0C`:
1. `local_8`;
2. `local_4`;
3. `param_3`.

Before the append, it calls `FUN_00d0ab40(param_2, 1, 1)`. The helper `FUN_00d0ab40` was previously identified as constructing a two-word FName-like key from a string, with its output supplied through the hidden object/register argument. The fact that `local_8` and `local_4` are otherwise not assigned in this decompiler output is consistent with them being the two-word key output by that constructor. This output mapping should still be confirmed in Listing before treating it as fully proven.

In the registration sequence at `0x00963800), the action string `McpHeroAssignToBuilding` and handler pointer `FUN_00a44130` are passed through the registration wrappers. Combined with the 12-byte array entry layout, this strongly supports a registry of FName-like action keys paired with handler function pointers. The adjacent named entries (`McpGrantSchematicXP`, `McpHeroCreate`, `McpHeroDelete`, `McpHeroRename`) reinforce that interpretation.

### Interpretation and boundary

We have now traced the named action handler to a registration path that appends a key/handler pair to an object-owned dynamic array. This identifies the handler registry mechanism at a structural level. The exact runtime lookup/dispatch path from an incoming MCP operation to this array, and the MCP HTTP/base-URL path, remain unresolved.

### Next targeted inspection

In the Decompiler for `FUN_00d47270`, click the call to `FUN_00d0ab40(param_2, 1, 1)` so Listing jumps to the actual call instruction. Supply approximately 6–10 instructions before and 3–5 after the call. We need to confirm which register/address receives the two-word name key (`local_8`, `local_4`) and verify the helper's argument mapping. Do not change any function prototypes yet.


### Listing confirmation: FName-like key output location

The owner supplied the first instructions of `FUN_00d47270`. They confirm the constructor call's output mapping:

```asm
00d47275  PUSH 0x1
00d47277  PUSH 0x1
00d47279  PUSH [ESP + 0x1C]
00d4727D  MOV ESI,ECX
00d4727F  LEA ECX,[ESP + 0x14] ; local_8
00d47283  CALL FUN_00d0ab40
```

The registry object's hidden `this` pointer is preserved in ESI. The action-name argument is pushed for `FUN_00d0ab40`, while ECX is explicitly set to the address of `local_8`. Combined with the decompiler's subsequent writes of `local_8` and `local_4` into the first two words of the 12-byte entry, this confirms that the two-word constructor output is stored alongside the handler pointer. The pair is a name key constructed from the registered action string.

### Next targeted inspection

Inspect the decompiler output for `FUN_0093a270`, called by the registration sequence after pushing the handler pointer, action name, and module path `/Script/FortniteGame`. Its return value is then passed to the `FUN_00d59420` wrapper that reaches this registry append. Establish what `FUN_0093a270` resolves or returns; do not assume it is a UFunction or registry owner until its body confirms that.


## Follow-up — 2026-12-31: handler registry owner identified as FortCheatManager class

The owner supplied the decompiler output for `FUN_0093a270`:

```cpp
int FUN_0093a270(undefined4 param_1)
{
  if (DAT_0318c108 == 0) {
    FUN_00d507b0(param_1,L"FortCheatManager",&DAT_0318c108,
                 &LAB_00962820,0xa8,0x10000000,0,0,L"Game",
                 &LAB_00913540,FUN_00eecaf0,FUN_01372e50,
                 FUN_009548a0,FUN_0058f6d0,0);
  }
  return DAT_0318c108;
}
```

This is a lazy class-registration/accessor path for `FortCheatManager` in the package supplied by the caller. In the observed registration call sequence, the package argument is the literal `/Script/FortniteGame`. The helper `FUN_00d507b0` receives the class name `FortCheatManager`, the storage address `&DAT_0318c108`, a class-registration function pointer, class size/flags, config name `Game`, and additional class metadata/constructor callbacks. The returned `DAT_0318c108` is therefore the registered class object pointer (UClass-style metadata), with the exact semantics inherited from Unreal's generated static-class initialization pattern.

Call-site stack cleanup explains the registration chain: the package path is consumed by `FUN_0093a270`; the action name and handler pointer remain for the following `FUN_00d59420` call, with the returned FortCheatManager class pointer supplied as its first argument/hidden `this` value to the downstream `FUN_00d47270` registry append. That append stores a two-word key constructed from the action name and the handler pointer in the class-owned array.

This ties the MCP gameplay handler registrations (including `McpHeroAssignToBuilding`) to the `FortCheatManager` class registry in `/Script/FortniteGame`. The complete runtime lookup path that selects an entry and invokes its handler, and the HTTP/base-URL path that brings the incoming MCP operation to this dispatcher, remain unresolved.

### Next targeted inspection

Trace the class-owned registry's read/use side rather than continuing through generic class-construction internals. Search references to `DAT_0318c108` and inspect the functions that read the array fields at offsets `+0x178), `+0x17C), and `+0x180`. The goal is to find the runtime action-name lookup and handler invocation path that complements `FUN_00d47270)'s registration/write path.

## Follow-up — 2026-12-31: native-function binding reads the handler registry

The owner supplied the decompiler output for `FUN_00d47c50`. Its source diagnostic identifies the routine as part of Unreal's `CoreUObject/Private/UObject/Class.cpp` native-function binding path. The function:

- obtains a candidate containing object through `FUN_00d4fd50`;
- reads the registry array pointer at candidate offset `+0x178` and the entry count at `+0x17C`;
- walks the array in 12-byte steps (three 32-bit words per entry);
- compares the first two words of each entry with the two-word name stored at function-object offsets `+0x10` and `+0x14`;
- on a match, writes the third word (the registered native handler pointer) to function-object offset `+0x74`;
- if no entry matches, can emit the diagnostic `Failed to bind native function %s.%s`.

This is a strong structural match to the array written by `FUN_00d47270`: two-word function/action name key plus handler pointer. It establishes a **native function binding reader** for that registry, rather than merely another unrelated access to offset `+0x17C`.

The owner then supplied `FUN_00d4fd50`. Its body follows a pointer chain by repeatedly reading offset `+0x18), while checking metadata associated with the literal `/Script/CoreUObject`. It returns a pointer consumed by `FUN_00d47c50` as the registry-bearing object. The decompiler currently labels its return type `void`, although the caller consumes EAX as a pointer; the return type/prototype is therefore not trusted yet. The repeated `+0x18` traversal is consistent with following an Unreal object's outer/containment chain, but the exact selection condition and returned object's precise type remain unverified.

**Interpretation boundary:** The named `FortCheatManager` registration sequence and this `Class.cpp` reader now appear to describe the write and native-binding sides of a name-to-handler table. This is meaningful progress toward understanding how Fortnite MCP gameplay handlers are registered and bound. It does **not** yet prove that an incoming MCP HTTP request directly performs this lookup or invokes the resulting pointer; the runtime request-to-operation path remains open.

**Next targeted inspection:** examine `FUN_00d4fe50`, the helper that receives `/Script/CoreUObject`, to determine what object/metadata it returns. If necessary, inspect the Listing at the call from `FUN_00d47c50` to `FUN_00d4fd50` to confirm the implicit ECX argument and repair the latter's return type. Avoid searching all uses of numeric offset `0x17C` again; this specific 12-byte name/handler table is now identified.

## Follow-up — 2026-12-31: CoreUObject Class metadata initializer

The owner supplied the decompiler output for `FUN_00d4fe50`. The function returns an `int *` and lazily initializes/caches a pointer in `DAT_031c22d8`. During first initialization it constructs name metadata from the literal `Class`, obtains/resolves package-related objects using the `/Script/CoreUObject` path, initializes the object through virtual calls, and stores an additional metadata value at object offset `+0x7C`. Subsequent calls return the cached pointer. This is consistent with the static class metadata accessor for Unreal's `Class` type in CoreUObject (i.e. the class object describing UClass itself); exact virtual method names and the meaning of field `+0x7C` have not been independently recovered.

This explains why `FUN_00d4fd50` obtains this metadata while traversing the containing-object chain before `FUN_00d47c50` scans the native-function registry. However, the current decompiler signatures for `FUN_00d4fd50` and its call from `FUN_00d47c50` remain inconsistent: Ghidra shows a `void` return for `FUN_00d4fd50`, while the caller consumes EAX as the registry-bearing pointer; its displayed parameter list also needs to be reconciled with the actual Listing/calling convention. Do not treat the exact function prototype or returned object's identity as settled until the call-site Listing is checked.

**Next targeted inspection:** examine the Listing around the call to `FUN_00d4fd50` inside `FUN_00d47c50`, including a few instructions before and after the CALL. This should clarify which object is passed in registers/stack and whether EAX is the returned registry owner. Avoid further generic CoreUObject helper expansion until this ABI question is resolved. The incoming MCP request-to-handler invocation path remains unproven.

## Follow-up — 2026-12-31: Listing confirms registry-owner return from FUN_00d4fd50

The owner supplied the Listing around the call in `FUN_00d47c50`. At `0x00d47c55), the caller copies ECX to ESI, then calls `FUN_00d4fd50` at `0x00d47c57`. Immediately afterward, it copies EAX to EBP at `0x00d47c63`. The next instructions dereference EBP at offsets `+0x178` and `+0x17C` to obtain the registry array and entry count. This directly confirms that `FUN_00d4fd50` returns the pointer used as the registry-bearing object; Ghidra's displayed `void` return type is incorrect/incomplete. The call has no explicit stack argument, so the input object is supplied in ECX, consistent with the decompiler's first-argument representation.

The Listing therefore closes the ABI question: the original object is preserved in ESI, passed to the outer/containment-chain helper in ECX, and the helper's returned pointer is consumed through EBP as the registry owner. The precise semantic type of the returned object remains best described as the candidate containing/class object whose native-function registry is searched; do not promote it to a specific C++ type without further evidence.

This confirms the role of `FUN_00d47c50` as a native-function binding routine: it searches the selected class/object's name-to-handler table and stores the matched handler pointer into the reflected function object at `+0x74`. It is **not** by itself the inbound MCP request dispatcher or proof of the final invocation path.

**Next targeted direction:** trace where the native function pointer installed at function-object offset `+0x74` is invoked, or identify the Fortnite-side caller that resolves/invokes the named `FortCheatManager` functions. Do not continue investigating `FUN_00d4fe50`; its role as the CoreUObject `Class` metadata initializer has already been established sufficiently for this branch.

## Follow-up — 2026-12-31: Listing confirms registry-owner return from FUN_00d4fd50

The owner supplied the Listing around the call in `FUN_00d47c50`. At `0x00d47c55`, the caller copies ECX to ESI, then calls `FUN_00d4fd50` at `0x00d47c57`. Immediately afterward, it copies EAX to EBP at `0x00d47c63`. The next instructions dereference EBP at offsets `+0x178` and `+0x17C` to obtain the registry array and entry count. This directly confirms that `FUN_00d4fd50` returns the pointer used as the registry-bearing object; Ghidra's displayed `void` return type is incorrect/incomplete. The call has no explicit stack argument, so the input object is supplied in ECX, consistent with the decompiler's first-argument representation.

The Listing therefore closes the ABI question: the original object is preserved in ESI, passed to the outer/containment-chain helper in ECX, and the helper's returned pointer is consumed through EBP as the registry owner. The precise semantic type of the returned object remains best described as the candidate containing/class object whose native-function registry is searched; do not promote it to a specific C++ type without further evidence.

This confirms the role of `FUN_00d47c50` as a native-function binding routine: it searches the selected class/object's name-to-handler table and stores the matched handler pointer into the reflected function object at `+0x74`. It is **not** by itself the inbound MCP request dispatcher or proof of the final invocation path.

**Next targeted direction:** trace where the native function pointer installed at function-object offset `+0x74` is invoked, or identify the Fortnite-side caller that resolves/invokes the named `FortCheatManager` functions. Do not continue investigating `FUN_00d4fe50`; its role as the CoreUObject `Class` metadata initializer has already been established sufficiently for this branch.

## Interpretation refinement — 2026-12-31: native-function table is not an inbound MCP dispatcher

The Listing evidence for `FUN_00d47c50` requires a terminology refinement to the earlier descriptions of the `FortCheatManager` array. The array populated by `FUN_00d47270` and read by `FUN_00d47c50` is best classified as a class-owned **native-function lookup/binding table**: it maps reflected function names to native implementation pointers, which the CoreUObject `Class.cpp` binding routine installs into function objects (at offset `+0x74`). It is not evidence of an inbound MCP network-request dispatch table.

The observed Fortnite registration maps the reflected name `McpHeroAssignToBuilding` to native implementation `FUN_00a44130`. That implementation reaches `FUN_00864400`, which sets up `McpClientCommandUrl` and the reflected MCP operation `AssignWorkerToBuilding`. This indicates that the registered native method is part of the **outbound client-to-MCP operation path**. The registration/binding mechanism and the network request path are distinct layers.

**Research direction correction:** do not spend further effort trying to prove that `FUN_00d47c50` receives incoming MCP requests. The useful unresolved edge is outbound: from the prepared `McpClientCommandUrl` operation in `FUN_00864400` / `FUN_0091f790` to the actual HTTP request. The next targeted inspection is the Listing around the indirect virtual call through vtable offset `+0xD0` in `FUN_0091f790`, including the argument pushes and register setup. The concrete implementation behind that virtual slot is still unknown.

## Follow-up — 2026-12-31: reflected MCP operation invoked through ProcessEvent

The owner supplied the Listing around the indirect call in `FUN_0091f790`. The sequence at `0x0091f88c`–`0x0091f8a3` is:

- `LEA EAX,[ESP+0x14]` / `PUSH EAX`: push a pointer to the prepared parameter data (`local_34` in the Listing).
- Push the two name-key words `DAT_0318a428` and `DAT_0318a424`, with `ECX=EBX), then call `FUN_00da3580`.
- Push the EAX result of that lookup.
- Set `ECX=EBX) and call the object's virtual slot at `[ESI+0xD0]`, where `ESI=[EBX]` is its vtable pointer.

This call pattern strongly matches Unreal `UObject::ProcessEvent(UFunction*, void*)`: resolve a reflected function by its two-word name, then invoke it on object `EBX` with the prepared parameter block. The parameter ordering is consistent with the reflected function pointer being the first stack argument at the virtual call and the parameter-data pointer being the second. The exact symbol name for virtual slot `+0xD0` has not been recovered from this binary, so the identification is high-confidence by calling pattern, not a directly recovered symbol.

This materially advances the previously observed outbound MCP sequence. The Fortnite code associated with `McpClientCommandUrl` now has a demonstrated reflected-function lookup followed by a ProcessEvent-style invocation. In the known `AssignWorkerToBuilding` path, that is the local reflected operation invocation stage. This does **not** yet show the implementation's subsequent construction of an HTTP request, nor identify the MCP base hostname; the reflected operation's implementation-to-WinINet edge remains open.

**Next targeted direction:** follow the concrete reflected function/operation being resolved by `DAT_0318a424` / `DAT_0318a428` and determine what implementation is invoked and how it constructs/sends the MCP request. Keep the ProcessEvent identification labelled as a strong inference until an independent vtable/source cross-check is available.

## Follow-up — 2026-12-31: AssignWorkerToBuilding name initializer distinguished from implementation

The owner supplied the decompiler output for the function at `0x00479c60`. Its complete visible body is a single call to `FUN_00d0ac30(L"AssignWorkerToBuilding", 1, 1)`, followed by return. This identifies the routine only as a reflected-name/FName initializer (or generated name-construction wrapper) for `AssignWorkerToBuilding`; it is **not** the gameplay operation implementation and does not itself issue the MCP request. Earlier descriptions of the address as a registration wrapper should be read narrowly: this function constructs the operation's name metadata used by the reflected lookup path.

The outbound call sequence remains: `FUN_0091f790` passes the name globals `DAT_0318a424`/`DAT_0318a428` to `FUN_00da3580` to resolve a reflected function, then invokes the returned function on object `EBX` through the virtual slot at `+0xD0) (strongly matching `UObject::ProcessEvent`). The concrete function object, owning class, and implementation body still need to be established.

**Next targeted inspection:** inspect the Listing for `0x00479c60` around its call to `FUN_00d0ac30` and note the value loaded into ECX before the call. This should clarify where the constructed name pair is stored. Also use the references to `DAT_0318a424`/`DAT_0318a428` to identify the generated reflected-function metadata path. Do not equate this initializer with the function body.

## Follow-up — 2026-12-31: AssignWorkerToBuilding FName storage connected to reflected lookup

The owner supplied Listing for the generated initializer at `0x00479c60`. It pushes the literal `AssignWorkerToBuilding`, pushes two `1` arguments, loads `DAT_0318a424` into ECX, and calls `FUN_00d0ac30`. The adjacent initializer at `0x00479c40` performs the same operation for `ApplyAlteration`, using separate storage `DAT_0318a41c`. This directly identifies `DAT_0318a424` as the destination for the reflected-name initialization; the paired global word at `DAT_0318a428` is used together with it later.

This closes the name-dataflow connection to `FUN_0091f790`: its Listing pushes `DAT_0318a428` and `DAT_0318a424` into `FUN_00da3580`, then pushes the returned EAX pointer and invokes the object virtual slot `+0xD0`. Thus the exact generated name initialized from `L"AssignWorkerToBuilding"` is the same two-word name storage used by the reflected-function lookup before the ProcessEvent-style call. The name initializer itself is not the operation implementation. The ProcessEvent identification remains a strong structural inference by call pattern; the exact symbol for slot `+0xD0` is not recovered.

**Next targeted inspection:** examine the decompiler output for `FUN_00da3580` itself. Determine exactly what object it searches and what the returned pointer represents. This is the next bridge between the known FName-like key and the reflected function object that gets invoked. The implementation-to-HTTP request edge and MCP base hostname remain unresolved.

## Follow-up — 2026-12-31: reflected function lookup wrapper identified

The owner supplied the decompiler output for `FUN_00da3580`. It delegates the actual lookup to `FUN_00d4cd90(param_1, param_2, 1)` and returns the resulting pointer. When the result is null and the diagnostic guard `DAT_031c3b98` is enabled, it formats and emits `Failed to find function %s in %s`. The embedded source marker is Unreal `CoreUObject/Private/UObject/ScriptCore.cpp`, line 0x3ce.

In the caller Listing (`FUN_0091f790`), ECX is set to the target object `EBX` before this wrapper call, while the two words `DAT_0318a424`/`DAT_0318a428` for the reflected name are pushed as arguments. The returned EAX pointer is then pushed for the virtual call at target-object vtable slot `+0xD0`, with the prepared parameter-data pointer also supplied. This strongly identifies `FUN_00da3580` as a UObject-level reflected-function lookup wrapper and the returned value as a UFunction-like pointer consumed by the subsequent ProcessEvent-style invocation. The exact C++ symbol name and the detailed search algorithm remain unverified until `FUN_00d4cd90` is inspected.

The call chain is now more specifically separated:
- `0x00479c60`: initializes the reflected name `AssignWorkerToBuilding` in `DAT_0318a424` (with the adjacent word `DAT_0318a428`).
- `FUN_00da3580`: resolves the reflected function by that name on the target object; logs a ScriptCore.cpp diagnostic if lookup fails.
- `FUN_0091f790`: invokes the returned function on the target object using the virtual `+0xD0` call with prepared parameters (strongly matching ProcessEvent).

**Next targeted inspection:** examine `FUN_00d4cd90`, the actual lookup implementation. Determine whether it searches the target object's class/superclass chain or performs a different reflected lookup. Do not assign an exact public API name until its body supports that identification. The function implementation-to-HTTP request edge and MCP base hostname remain unresolved.

## Follow-up — 2026-12-31: underlying reflected function search routine

The owner supplied the decompiler output for `FUN_00d4cd90`, called by `FUN_00da3580`. It accepts a target object/class pointer, a two-word reflected name, and a final flag. The routine first performs a name-key lookup through `FUN_017a3080` against the function table associated with the current object/class (base pointer at `+0xAC), using 0x14-byte records and taking the resulting function pointer from record offset `+0x08`. If found, that pointer is returned.

When the initial lookup fails and the final flag is `1` (the value supplied by `FUN_00da3580`), the function performs additional lookups using structures at offsets `+0x124), `+0x160)/`+0x164), and `+0xE8), and contains recursive lookup calls. The layout and control flow are consistent with fallback through interface and/or inherited class function tables, but the exact semantic names of those fields and the precise order/role of each fallback should remain provisional until the relevant Listing/register data is reviewed. Do not state specific offset names such as SuperClass or Interfaces as proven from this decompiler output alone.

The embedded caller diagnostic in `FUN_00da3580` comes from `CoreUObject/Private/UObject/ScriptCore.cpp` and reports `Failed to find function %s in %s`. Together, the two functions are strongly consistent with Unreal's `UClass::FindFunctionByName` path: `FUN_00d4cd90` searches the target class's reflected function metadata and returns the matching function object (UFunction-like pointer), or null.

The complete local operation sequence is now:
1. Generated name initializer `0x00479c60` constructs `AssignWorkerToBuilding` in global name storage `DAT_0318a424)/`DAT_0318a428`.
2. `FUN_0091f790` passes that key and target object `EBX` to `FUN_00da3580`.
3. `FUN_00da3580` delegates to `FUN_00d4cd90` for reflected-function lookup.
4. The returned function object is passed to the target object's virtual `+0xD0` slot with the prepared parameter data; this strongly matches `UObject::ProcessEvent(UFunction*, void*)`.

This confirms the reflected lookup/invocation stage of the outbound MCP operation, but not the implementation's subsequent MCP request construction, HTTP send, or base-host resolution.

**Next targeted inspection:** identify the concrete target object supplied to `FUN_0091f790` (preserved as the hidden object argument from `FUN_00864400`). Inspect the Listing around the call to `FUN_00864400` in its caller `FUN_00a44130), especially the ECX setup and stack arguments. This is more useful now than broad numeric-offset searching; it should help identify the class whose reflected function is being looked up and invoked. The exact fallback-table roles inside `FUN_00d4cd90` can be revisited only if that class resolution requires them.

## Follow-up — 2026-12-31: Listing resolves FUN_00d4fd50 calling convention and return

The owner supplied the Listing for `FUN_00d4fd50`. Unlike the decompiler's incorrect `undefined FUN_00d4fd50()` prototype, the instructions establish that the function receives its starting object in ECX (`MOV ESI,ECX`) and returns a pointer in EAX (`MOV EAX,ESI` on a match; zero otherwise). The function preserves the starting object in ESI, walks the outer/containment chain through the pointer at object offset `+0x18), and returns the first object that passes its class-metadata test.

For each candidate, it obtains the CoreUObject `Class` metadata through `FUN_00d4fe50`, passing the literal `/Script/CoreUObject` as a stack argument. It reads the candidate's class pointer at object offset `+0x0C`, then applies an unsigned range-style comparison using fields at `+0x58) and `+0x5C) of the class metadata. Preserve this as the observed class test; the exact semantic names of those fields/flags have not been independently recovered. This confirms the role of `FUN_00d4fe50` as the CoreUObject Class metadata accessor in this path. Its decompiler signature also omits the explicit stack argument, which the Listing shows is passed.

This resolves the prior ABI uncertainty: `FUN_00d4fd50` does return the candidate object pointer expected by `FUN_00d47c50`; its previous `void) signature was a decompiler/prototype error. The function itself is a general object/outer-chain class test (it has multiple unrelated callers), not the MCP request dispatcher. The native-function registry binding interpretation remains based on `FUN_00d47c50` scanning the FortCheatManager-compatible 12-byte name/handler entries.

**Next targeted inspection:** inspect the Listing at the call site `FUN_00d47c50:0x00d47c57`, not the body of `FUN_00d4fd50`. Copy the few instructions before and after the CALL so we can identify the object passed in ECX by the native-function binder. This will clarify which object's outer chain is searched; it will not alone prove incoming MCP execution.

## Follow-up — 2026-12-31: native-function binder Listing confirms owner and registry lookup

The owner supplied the Listing around the call at `FUN_00d47c50:0x00d47c57`. This directly resolves the object/argument question:

- At `0x00d47c55`, the incoming ECX object is saved in ESI.
- At `0x00d47c57`, the binder calls `FUN_00d4fd50` with that same object still in ECX. The returned pointer is saved in EBP.
- The binder tests bit `0x400` in the original function object at `ESI+0x58`. When the bit is clear, it writes fallback pointer `FUN_00daa110` to `ESI+0x74` and returns.
- When the bit is set, it reads the entry count from `[EBP+0x17C]` and array pointer from `[EBP+0x178]`.
- It reads the function object's two-word name from `[ESI+0x10]` and `[ESI+0x14]`.
- It computes the end of the array using count × 12 bytes, then walks entries in 12-byte steps, comparing the first two dwords of each record to the function object's name pair.

This is direct Listing evidence that the object passed to `FUN_00d4fd50` is the function object being bound, and that the returned containing/class object supplies the name-to-handler array. Combined with the earlier `FortCheatManager` registration sequence and `FUN_00d47270` writer, this ties the binder's lookup to the same class-owned native-handler registry.

The decompiler output previously supplied for `FUN_00d47c50` shows that a matching record's third dword (the native handler pointer) is assigned to function-object offset `+0x74`; a missing entry may produce the `Failed to bind native function` diagnostic. The supplied Listing excerpt ends during the search loop, before the match and no-match blocks, so those final branch effects are retained from the earlier decompiler output rather than claimed as independently re-shown in this Listing excerpt.

**Interpretation boundary:** This establishes Unreal's native-function binding mechanism for the registered handler array. It does not establish that the binder is called per incoming network request, nor does it by itself prove the MCP request parser invokes one of these handlers. The exact symbolic meaning of flag `0x400` is also still unknown.

**Next targeted inspection:** inspect the remaining Listing from `0x00d47ca5` through approximately `0x00d47d80` to capture the successful-match store and the no-match diagnostic together. Then stop expanding the generic binder unless that tail changes the interpretation; return to tracing the Fortnite MCP operation/request dispatch path.

## Follow-up — 2026-12-31: native-function binding match and miss branches confirmed in Listing

The owner supplied the remaining Listing range `0x00d47ca5–0x00d47d77` for `FUN_00d47c50`, completing the examination of both lookup outcomes.

- If the name comparison finds a matching 12-byte registry entry, control reaches `0x00d47d6b`. The instructions load the third dword of the entry (`[EAX+0x08]`), then write that pointer to the bound function object's `[ESI+0x74]`. This directly confirms installation of the registered native handler pointer.
- If no entry matches, the function reaches the diagnostic path. It checks flag bit `0x100` at function-object offset `+0x58`; if that bit is set, the diagnostic is skipped. It also checks `DAT_031c1a90` against level `3`; when below 3 the diagnostic is skipped. Otherwise it constructs the function/class names and emits `Failed to bind native function %s.%s` through `FUN_00cec730`.
- The diagnostic path releases temporary strings and returns without installing a registry handler.
- Earlier Listing at `0x00d47c5c–0x00d47c6e` established the separate branch: when flag bit `0x400` at `[ESI+0x58]` is clear, `FUN_00daa110` is installed at `[ESI+0x74]` and the function returns. When the bit is set, the registry lookup runs.

The complete function therefore has three observed outcomes: (1) non-`0x400` path installs the fallback pointer; (2) `0x400` path with matching key installs the registered handler pointer; (3) `0x400` path with no key optionally logs a binding failure and leaves this function without a matched handler pointer. The symbolic names/semantics of flag bits `0x400` and `0x100` remain unrecovered.

Combined with the earlier FortniteGame registrations, this completes the static analysis of the `FortCheatManager` name-to-native-handler registration and CoreUObject binding mechanism. It does **not** show an incoming MCP HTTP request selecting/invoking these functions. The direct MCP request-to-operation dispatch path, target-build redirect validation, and auth/profile startup sequence remain open. Phase 1 remains incomplete.

**Next direction:** stop expanding `FUN_00d47c50`; its registry lookup and handler-pointer store are now covered. Return to the Fortnite-specific MCP request path and determine what consumes the reflected `McpClientCommandUrl` operation and how it invokes the registered UFunction/native handler. Keep this separate from proving base-host configuration and profile/auth bootstrap.

## Follow-up — 2027-01-01: Fortnite MCP reflected lookup immediately before virtual dispatch

The owner supplied Listing instructions from `FUN_0091f790` at `0x0091f870–0x0091f8c4`. The sequence around the indirect call is:

- `0x0091f886`: load the vtable pointer from the object at EBX into ESI.
- `0x0091f88c–0x0091f89b`: pass the object EBX as ECX to `FUN_00da3580`, together with the two globals `DAT_0318a424)/`DAT_0318a428` and an output/local structure address `&local_34`.
- `0x0091f8a0`: push the EAX result from `FUN_00da3580` as the sole explicit stack argument to the next call.
- `0x0091f8a1–0x0091f8a3`: restore EBX as ECX and invoke the virtual method at byte offset `+0xD0` in the EBX object's vtable.

This confirms that the `+0xD0` method is invoked on the same operation object (EBX) and receives the result of the reflected lookup keyed by the two globals previously associated with the `AssignWorkerToBuilding` reflected name. The surrounding function also copies an input state/string-like structure to a local temporary before this call and copies that temporary back to the caller-provided structure afterward. The exact role of that structure is not established by this excerpt.

**Interpretation boundary:** this is a concrete Fortnite-side reflected-lookup-then-virtual-dispatch sequence associated with the MCP operation path. The instruction is an indirect call through the operation object's vtable; it is not itself a direct call to the returned pointer. Therefore the concrete target function at vtable slot `+0xD0`, its class, and whether it eventually invokes the bound native handler remain unresolved. The exact return/output behavior of `FUN_00da3580` should also be confirmed from its body. The MCP request parser/network request linkage remains open.

**Next targeted inspection:** inspect the decompiler output for `FUN_00da3580`. Establish what object/value it returns, what it writes through `&local_34`, and whether the two global name words are used as a reflected function key. Then trace the concrete implementation of the operation object's vtable slot `+0xD0` by identifying the object's class/vtable. Do not equate this call with native-handler invocation until the callee is identified.

## Follow-up — 2027-01-01: reflected function lookup followed by ProcessEvent-shaped dispatch

The owner supplied the decompiler output for `FUN_00da3580`. It calls `FUN_00d4cd90(param_1, param_2, 1)` and returns that result. If the result is null and diagnostic flag `DAT_031c3b98` is enabled, it formats the object/function names and emits the CoreUObject `ScriptCore.cpp` diagnostic `Failed to find function %s in %s`. The source path is `Engine/Source/Runtime/CoreUObject/Private/UObject/ScriptCore.cpp`, line `0x3CE`. This is a strong match for Unreal's checked reflected-function lookup (commonly `FindFunctionChecked`): it returns the reflected function object, and reports a missing function by name and owning object. The exact recovered API name is not present in the binary and remains an interpretation based on the source diagnostic and call behavior.

Re-reading the caller Listing at `FUN_0091f790:0x0091f88c–0x0091f8a3` reveals an important stack detail. The caller first pushes `&local_34`, then pushes the two 32-bit name words from `DAT_0318a428` and `DAT_0318a424`, calls `FUN_00da3580` with the target object in ECX, and then pushes the returned EAX pointer before calling the same object's virtual method at vtable byte offset `+0xD0`.

The first push (`&local_34`) remains on the stack as the second argument to the subsequent virtual call; the two name words are consumed by the lookup call. The subsequent call therefore has the ABI/argument layout expected for an Unreal reflected event invocation of the form `ProcessEvent(UFunction*, void* Parameters)`: ECX is the target object, the pushed EAX value is the reflected function pointer, and the already-pushed `&local_34` is the parameter-frame pointer. This is a **high-confidence ProcessEvent-shaped identification** based on call-site stack layout and the preceding UFunction lookup. The concrete implementation behind vtable slot `+0xD0` has not yet been independently mapped, so retain that qualification.

This advances the Fortnite-specific path beyond a generic reflected lookup: `FUN_0091f790` resolves the reflected function named by the two globals previously associated with `AssignWorkerToBuilding`, then invokes the target object's virtual event-dispatch slot with a parameter structure. The surrounding function also copies caller-provided string/state data into and out of a temporary structure around the call.

**Interpretation boundary:** this confirms a reflected function lookup followed by a ProcessEvent-compatible invocation. It does not by itself prove that the looked-up function is the same `FortCheatManager` native handler registered under `McpHeroAssignToBuilding`; those are distinct observed names and the target object's precise class/outer chain is not yet established. Nor does it identify the incoming network request parser. The registration/binding mechanism and this operation-side reflection invocation are now documented as related but not yet fully joined pieces of the path.

**Next targeted inspection:** inspect `FUN_00d4cd90` to confirm its lookup semantics and check whether it returns a UFunction-like object. Then identify the concrete vtable implementation for the target object at slot `+0xD0), ideally by finding its vtable pointer/class. Do not assume that `McpHeroAssignToBuilding` and `AssignWorkerToBuilding` are the same registered name.

## Follow-up — 2027-01-01: reflected function-map lookup internals

The owner supplied the decompiler output for `FUN_00d4cd90`, called by `FUN_00da3580` before the operation object's virtual call at byte offset `+0xD0`. The routine returns a pointer-sized result and performs a name-based lookup:

- It calls `FUN_017a3080` using the supplied two-word name structure to obtain a lookup/index result.
- It uses that result to locate a `0x14)-byte entry in a map/table rooted at object offset `+0xAC). The pointer returned from entry offset `+0x08) is the immediate function-lookup result.
- If the direct lookup misses and the include/recursive option (`param_4 == 1`) is enabled, it checks additional structures, including a second `0x14)-byte-entry map rooted at `+0x124), a `0x0C)-byte-entry array rooted at `+0x160) with count at `+0x164), and another map rooted at `+0xE8).
- The extended path performs recursive function lookups and calls `FUN_016650d0` to store/cache lookup results. Another branch is gated by a nonzero field at object offset `+0x20).
- It returns a nonzero function pointer when any lookup path succeeds, otherwise zero.

The primary map is consistent with a class-owned reflected function map, with entries containing a name-key/index structure and a function pointer at +8. The extended path is consistent with additional class/interface/inheritance-related lookup and caching, but the roles of the secondary maps, the +0x160 array, and the +0x20 gate have not yet been individually identified. Do not label these structures as a specific Unreal field until their consumers or exact class layout are verified.

Together with `FUN_00da3580` (which wraps this lookup and can emit the CoreUObject `ScriptCore.cpp` diagnostic `Failed to find function %s in %s`) and the caller Listing in `FUN_0091f790`, this further supports the interpretation that the MCP-associated operation path resolves a reflected function object, then passes that result and a parameter-frame pointer to the same target object's virtual slot `+0xD0`. That call remains a high-confidence `ProcessEvent(UFunction*, Parameters))-compatible invocation; the concrete vtable implementation and target object's class are not yet independently verified.

**Next targeted inspection:** inspect the Listing for `FUN_00da3580` around its call to `FUN_00d4cd90`. The decompiler signatures show two explicit parameters for `FUN_00da3580`, while its caller also sets ECX to the target object and supplies an additional stack value (`&local_34`) that remains for the subsequent virtual call. Confirm the register/stack mapping at the helper call so we know whether the reflected lookup is performed against the target object's class or another object. Avoid naming the secondary lookup structures until that mapping is clear.


## Follow-up — 2027-01-01: class-based function lookup confirmed from Listing

The owner supplied Listing from FUN_00da3580 around its call to FUN_00d4cd90:

    00da3585  PUSH 0x1
    00da3587  PUSH dword ptr [ESP + Stack[0x8]]
    00da358b  MOV  EBX,ECX
    00da358d  PUSH dword ptr [ESP + Stack[0x4]]
    00da3591  MOV  ECX,dword ptr [EBX + 0x0C]
    00da3594  CALL FUN_00d4cd90
    00da3599  MOV  ESI,EAX
    00da359b  TEST ESI,ESI
    00da359d  JNZ  LAB_00da36ba

This resolves the register/stack ambiguity in the preceding decompiler-based note:

- FUN_00da3580 receives the operation target object in ECX and saves it in EBX.
- It then loads [EBX+0x0C] into ECX before calling FUN_00d4cd90. In the UE4 UObject layout, +0x0C is the object's class pointer; the lookup is therefore performed against the target object's class (UClass-like metadata), not against the instance as the lookup object's this.
- The two stack values pushed by the helper are the two name words supplied by the caller (DAT_0318a424 / DAT_0318a428); it also passes 1 as the extended-lookup option. The returned EAX value is retained in ESI and tested for null before the diagnostic path.
- At the original caller FUN_0091f790, the lookup result is then pushed, the original target object is restored to ECX, and the same object's virtual method at byte offset +0xD0 is invoked. The earlier-pushed &local_34 parameter-frame pointer remains on the stack for this call.

The combined sequence is now strongly consistent with the normal Unreal pattern: resolve a reflected function by name through the object's class, then invoke it on the object using a ProcessEvent(UFunction*, Parameters)-compatible virtual method. The likely underlying lookup is UClass::FindFunctionByName; the wrapper's missing-function diagnostic in ScriptCore.cpp is consistent with a checked lookup such as FindFunctionChecked. These recovered API names remain source-pattern interpretations, not symbols proven by the target binary.

**What this resolves:** the prior uncertainty about which object is searched. FUN_00d4cd90 is called with the target object's class pointer, while the subsequent +0xD0 virtual call is made on the original instance.

**What remains open:** the concrete class of the target instance, the implementation behind its +0xD0 vtable slot, whether this reflected operation reaches the earlier FortCheatManager native-handler registry, and the connection from this operation path to HTTP request construction/send. This still does not establish the incoming network request parser.

**Next targeted inspection:** identify the target instance/class used by FUN_0091f790, then resolve the implementation behind that instance's vtable slot +0xD0. The earlier proposed Listing check inside FUN_00da3580 is complete and should not be repeated.


## Follow-up — 2027-01-01: operation instance preserved at FUN_0091f790 entry

The owner supplied the beginning of the Listing for FUN_0091f790 (0x0091f790–0x0091f81F). The prologue reserves local stack space and saves EBX/ESI/EDI. At 0x0091f7A9, `MOV EBX,ECX` preserves the incoming object pointer in EBX. The function then initializes local string-like storage and calls FUN_00565c00 with the literal `McpClientCommandUrl`; it also copies a caller-supplied string-like value into local_34 (including a capacity allocation path through FUN_00ca6c50 and memcpy). These operations prepare local data; this partial Listing does not establish additional semantics for FUN_00565c00 or the configuration value.

When combined with the previously supplied Listing later in this same function (0x0091f886 onward), the preserved EBX value is the object used for class-based reflected lookup and then for the virtual invocation at byte offset +0xD0. Thus the same object pointer supplied in ECX at function entry is retained across the setup and dispatch sequence. This confirms the target-instance dataflow inside FUN_0091f790; it does not identify the instance's concrete runtime class or the implementation behind its +0xD0 vtable slot.

**Resolved:** FUN_0091f790 saves its incoming ECX object pointer in EBX at entry, and the later reflected lookup/invocation sequence uses that preserved object.

**Still open:** identify the concrete class of the incoming object, map the concrete +0xD0 virtual implementation, determine whether this operation reaches the FortCheatManager native-handler registry, and trace the operation to HTTP request construction/send. The incoming MCP request parser also remains untraced.

**Next:** trace the incoming object at the call site/callers of FUN_00864400 to identify its concrete class, then map that class's +0xD0 slot. Do not repeat the already completed helper lookup analysis in FUN_00da3580.

## Follow-up — 2027-01-01: caller register identifies operation target source

The owner supplied Listing from the `FUN_00864400` call site at `0x00A44219`, within the caller function's displayed range `0x00A441AF–0x00A4423F`.

At `0x00A44217`, `MOV ECX,EDI` is immediately followed by `CALL FUN_00864400` at `0x00A44219`. This establishes that the object passed as `FUN_00864400`'s incoming `this` pointer is the value held in EDI at that point. By contrast, the nearby helper calls at `0x00A441C0`, `0x00A441DD` and `0x00A441F5` are invoked with ECX=ESI. The snippet therefore distinguishes the EDI target passed to `FUN_00864400` from the separate ESI-based state/context used by the wrapper's preparation logic.

The shown block also reads/writes fields at ESI offsets `+0x0C`, `+0x10` and `+0x54`, but their exact semantic names are not established. The snippet begins at `0x00A441AF`, after the function prologue and any earlier assignments to EDI; it does not yet show where EDI originates. Therefore it identifies the immediate target register but not the target's concrete class or ownership.

**Resolved:** `FUN_00864400` receives EDI as its incoming object pointer at call site `0x00A44219`.

**Still open:** trace the definition/source of EDI earlier in the enclosing function; identify the object's concrete class; map its vtable slot `+0xD0` implementation; and trace the reflected operation toward HTTP request construction/send. Do not infer the meaning of the ESI fields or a concrete class from this partial block.

**Next targeted inspection:** inspect the Listing from the entry of the enclosing function `FUN_00A44130` through `0x00A441AF`, including the prologue and the first assignments to EDI. This should reveal whether EDI is a parameter, a field-derived pointer, or the result of another lookup.

### 2027-01-01 checkpoint update

The target object is now strongly linked to the `FortCheatManager` native-function registration path. `McpHeroAssignToBuilding` is registered to handler `FUN_00A44130` in `/Script/FortniteGame`; that class registry is populated on the `FortCheatManager` class and read by the native-function binder. At handler entry, `FUN_00A44130` copies incoming `ECX` to `EDI` (`0x00A44139`), and the later call site copies that same `EDI` back to `ECX` immediately before calling `FUN_00864400` (`0x00A44217–0x00A44219`). This strongly indicates the operation target is the `FortCheatManager` receiver instance, or a derived instance compatible with that native function.

The reflected `AssignWorkerToBuilding` lookup and the subsequent `+0xD0` virtual invocation therefore act on that same receiver object. This links the registered native handler to the distinct reflected function name; it does not mean the names `McpHeroAssignToBuilding` and `AssignWorkerToBuilding` are aliases.

The remaining work is to identify the concrete runtime class/vtable implementation, verify the `+0xD0` slot target, and connect this reflected operation to HTTP request construction/send. The incoming MCP request parser is also still untraced. See the latest dated follow-up in [FCB-015](docs/Ghidra-MCP-Call-Path-Analysis-FCB-015.md).

## Follow-up — 2027-01-01: FortCheatManager bulk native-handler registration callback

The owner supplied the complete decompiler output for `LAB_00962820` (600 displayed lines), a callback previously passed into `FUN_00D507B0` during the lazy registration/accessor path for the `/Script/FortniteGame` `FortCheatManager` class.

The callback enumerates **291 named native-handler registrations** in the supplied decompiler output: 32 names beginning `Mcp`, 12 beginning `MyFort`, and 247 other names (including general cheat, debug, gameplay and utility commands). The text contains 256 distinct handler-symbol labels, indicating that some named actions reuse handler implementations. These counts describe the supplied decompiler listing, not a separately measured runtime registry count.

Each decompiler entry follows the visible source-like pattern of obtaining `uVar1` through `FUN_0093A270` with `/Script/FortniteGame` and an action-name/handler pair, then passing `uVar1` to `FUN_00D59420`. The body of `FUN_0093A270` was previously inspected: it lazily initializes/resolves the `FortCheatManager` class metadata using the package path and returns `DAT_0318C108`. The registry append path through `FUN_00D59420` / `FUN_00D47270` stores the action-name key and native handler pointer in the class-owned array. A previously supplied Listing at `0x00963800` established the relevant stack choreography: the package path is consumed by `FUN_0093A270`, while the action name and handler pointer remain for the following registration wrapper. Therefore do not treat the decompiler's apparent three-argument rendering of each `FUN_0093A270` expression as proof that all three values are consumed by that accessor; its inspected body uses the package argument to resolve the class, and the following wrapper completes registration.

The supplied callback includes the exact entry `McpHeroAssignToBuilding` → `FUN_00A44130`, corroborating the earlier targeted registration finding. It also shows a wider FortCheatManager command registry containing MCP-oriented commands (for example `McpRefreshProfile`, `McpRefreshCatalog`, `McpHeroCreate`, `McpHeroDelete`, and `McpHeroRename`), MyFort commands, and many cheat/debug/gameplay utilities. The 291 registrations should not all be described as MCP operations.

**Interpretation correction:** `LAB_00962820` is a bulk native-handler registration callback, not an inheritance-discovery or vtable-implementation routine. This output confirms the registry's breadth and the `McpHeroAssignToBuilding` mapping, but it does not establish FortCheatManager's parent class, the concrete runtime subclass of the receiver, or the implementation behind vtable slot `+0xD0`.

**Resolved:** the supplied callback enumerates the FortCheatManager native-handler registration set; `McpHeroAssignToBuilding` maps to `FUN_00A44130` within it. Counts from the listing: 291 named entries, 32 `Mcp*`, 12 `MyFort*`, 247 other entries.

**Still open:** exact class inheritance and dynamic receiver class; concrete implementation at vtable `+0xD0`; operation-to-HTTP construction/send edge; incoming MCP request parser. The action-registration table is not itself proof of a server-side MCP request parser or successful HTTP transport.

**Next targeted inspection:** stop pursuing `LAB_00962820` for inheritance. Return to the target receiver's virtual dispatch: inspect the `FortCheatManager` class metadata/vtable setup or resolve which function pointer is installed at slot `+0xD0`, then trace the reflected operation toward the HTTP request object and WinINet transport.

## Follow-up — 2027-01-01: class metadata construction and superclass callback in FUN_00D507B0

The owner supplied the decompiler output for `FUN_00D507B0`, which is called by the previously inspected `FUN_0093A270` FortCheatManager class accessor. The body appears to be a generic class-registration/metadata-construction helper. It allocates one of two object sizes (`0x184` or `0x1D0`) based on a stack-resident flag, initializes a name-like value with `FUN_00D0AC30`, and obtains the class object through one of two constructors/helpers (`FUN_00D432B0(0)` or `FUN_00D436F0(0)`). The returned class pointer is then used as the object for subsequent virtual calls.

A callback read from stack location `in_stack_00000034` is invoked and its result is treated as an `int *` class-like pointer (`piVar4`). The helper compares it with the newly obtained class pointer (`piVar1`), then invokes the new class object's vtable slot at byte offset `+0x114`, passing either null or the callback result. This is strongly consistent with a superclass/UStruct relationship initialization step, but the exact method name and argument role are not yet proven from this decompiler output alone. The class object also receives a value at word offset `0x1F` (byte offset `+0x7C`), and another virtual method at vtable byte offset `+0x04` is invoked. Later registration/configuration paths branch on bit `0x04000000` in the second 32-bit word of the class object and may use another virtual call at vtable offset `+0x08`.

**Important decompiler limitation:** Ghidra's inferred prototype is internally inconsistent. `param_3` is typed as `code *`, is dereferenced as storage for the newly created class pointer (`*(undefined4 *)param_3 = uVar3`), and is later invoked as a function (`(*param_3)()`). Those uses cannot all describe the same correctly typed C parameter. The output also exposes several function-pointer-like stack values as `char`/`undefined` locals (`cStack00000038`, `in_stack_0000003c`). Treat the decompiler's parameter names and types as unreliable until the caller's Listing and stack/register mapping are checked.

The previously recorded `FUN_0093A270` call for FortCheatManager supplies multiple callbacks, including `LAB_00962820` (the native-handler registration callback) and `LAB_00913540`, plus other constructor/metadata callbacks. The current decompilation makes the callback at stack offset `+0x34` particularly interesting because its return value is passed to the new class object's `+0x114` virtual method. It is a candidate superclass accessor, but that mapping must be verified against the actual caller stack layout before asserting that `LAB_00913540` is the parent-class getter.

**Resolved:** `FUN_00D507B0` participates in constructing/registering class metadata and includes a callback-returned class-like pointer that is passed to virtual slot `+0x114` on the newly created class object. This strongly suggests superclass metadata setup.

**Still open:** exact callback-to-argument mapping; whether `LAB_00913540` is the superclass accessor; the actual FortCheatManager parent class; concrete dynamic receiver class; concrete implementation at operation receiver vtable slot `+0xD0`; operation-to-HTTP send edge; incoming MCP request parser.

**Next targeted inspection:** inspect `LAB_00913540` in the decompiler. Its result may identify the class pointer passed to `FUN_00D507B0` as the superclass. If the callback mapping is unclear from its body, verify it with Listing around the `FUN_00D507B0` call in `FUN_0093A270`. Do not infer the parent class from this helper's current decompiler prototype alone.

## Correction — 2027-01-01: LAB_00913540 is not established as the superclass accessor

The owner supplied the decompiler output for `LAB_00913540`:

```cpp
void UndefinedFunction_00913540(int *param_1)
{
  if (*param_1 != 0) {
    FUN_0083ff50(param_1);
  }
}
```

This function returns `void`, accepts an `int *`, checks whether the first 32-bit value is nonzero, and conditionally calls `FUN_0083FF50` with the same pointer. It does not return a class/UClass pointer. Therefore the prior hypothesis that `LAB_00913540` itself is the superclass accessor is not supported and is withdrawn. Its actual purpose may be an initialization/registration callback or another pointer-based helper, but the available output does not establish that role.

The earlier observation inside `FUN_00D507B0` remains: a callback loaded from stack location `in_stack_00000034` is invoked, and its result is passed to the newly created class-like object's virtual slot `+0x114` (or null when it equals the new object). This still suggests that some callback may provide superclass-like metadata, but the supplied output for `LAB_00913540` does not identify that callback. The inconsistent decompiler prototype for `FUN_00D507B0` means the actual caller Listing/stack mapping is required.

**Resolved:** `LAB_00913540` is a void, pointer-accepting conditional delegate to `FUN_0083FF50`; it is not shown to return superclass metadata.

**Superseded:** the preceding note's suggestion to treat `LAB_00913540` as the likely superclass accessor. That suggestion is withdrawn; the historical note is retained.

**Still open:** purpose of `LAB_00913540` / `FUN_0083FF50`; exact mapping of `FUN_00D507B0`'s stack callbacks; FortCheatManager parent class; concrete receiver class and vtable `+0xD0` implementation; operation-to-HTTP send edge; incoming MCP request parser.

**Next targeted inspection:** inspect the decompiler output for `FUN_0083FF50`, the only function called by `LAB_00913540`. This should identify what this callback actually does. After that, verify the `FUN_00D507B0` callback argument mapping from Listing rather than guessing which callback supplies superclass metadata.

## Follow-up — 2027-01-01: LAB_00913540 delegates to a constructor-like routine; base-constructor lead

The owner supplied the decompiler output for `LAB_00913540`:

```cpp
void UndefinedFunction_00913540(int *param_1)
{
  if (*param_1 != 0) {
    FUN_0083ff50(param_1);
  }
}
```

This confirms that `LAB_00913540` is not a superclass accessor: it returns no value and conditionally delegates to `FUN_0083FF50` when its first pointed-to word is nonzero. Its actual role is now more likely a guarded constructor thunk/wrapper, although the exact callback slot in `FUN_00D507B0` still needs to be confirmed from the caller Listing.

The owner then supplied the decompiler output for `FUN_0083FF50`:

```cpp
undefined4 * __thiscall FUN_0083ff50(undefined4 *param_1,undefined4 param_2)
{
  FUN_015aa7e0(param_2);
  *param_1 = &PTR_FUN_027b8fac;
  // initialize multiple fields on param_1
  ...
  return param_1;
}
```

The order is significant: `FUN_015AA7E0(param_2)` is called first, then the current object's vtable pointer is set to `PTR_FUN_027B8FAC`, followed by initialization of numerous members. This is strongly consistent with a derived-class constructor calling a base-class constructor on the same object before installing the derived vtable. Accordingly, `FUN_015AA7E0` is now the primary candidate for the `FortCheatManager` base-class constructor, assuming `LAB_00913540` is indeed the class-constructor callback supplied in the `FUN_0093A270` registration sequence. The parent class name is not yet known.

The constructor also performs one-time initialization guarded by `DAT_031889FC`, including constructing/copying the asset-like path `/Game/Building/TextureData/WallOuter/Diffuses/AIDebugTrans`, calls `FUN_008B4650`, `FUN_025F3A9B(&LAB_02616140)`, initializes fields including `param_1[0x29] = 0xBF800000`, and calls `FUN_00D44B80(&DAT_031889F0)`. The path and field values are recorded as observed initialization details; their exact semantic purposes are not established here.

**Resolved:** `LAB_00913540` conditionally calls `FUN_0083FF50`; `FUN_0083FF50` is constructor-like and calls `FUN_015AA7E0` before installing its own vtable pointer and initializing its fields. This is a strong base-constructor lead.

**Still open:** confirm that `LAB_00913540` occupies the class-constructor callback slot in `FUN_00D507B0`; inspect `FUN_015AA7E0` to identify its base class; map the parent-class accessor callback separately; identify the runtime receiver class and implementation of its `+0xD0` slot; trace the reflected operation to HTTP request construction/send; trace the incoming MCP request parser.

**Next targeted inspection:** inspect the decompiler output for `FUN_015AA7E0`. It is the function called before `FUN_0083FF50` installs `PTR_FUN_027B8FAC` and is the best next lead for identifying the parent class. If the returned class name is not obvious from that function, then inspect its vtable/global references and verify the constructor callback argument position in Listing at the `FUN_00D507B0` call.

## Follow-up — 2027-01-01: constructor chain extends through FUN_015AA7E0

The owner supplied the decompiler output for `FUN_015AA7E0`, called by `FUN_0083FF50` before that function installs its own vtable pointer. The relevant sequence is:

```cpp
FUN_00d9ec20(param_2);
*param_1 = &PTR_FUN_02c1a34c;
// initialize fields
uVar1 = FUN_019f3750(L"/Script/Engine");
param_1[8] = uVar1;
```

This extends the constructor-like chain by one level: `LAB_00913540` conditionally calls `FUN_0083FF50`; `FUN_0083FF50` calls `FUN_015AA7E0`; and `FUN_015AA7E0` calls `FUN_00D9EC20` before writing `PTR_FUN_02C1A34C` as its own vtable pointer and initializing its fields. This is consistent with successive constructor/base-constructor calls, but exact C++ class names and inheritance edges are not recovered from these decompiler outputs alone.

`FUN_015AA7E0` obtains a value from `FUN_019F3750(L"/Script/Engine")` and stores it in `param_1[8]` (byte offset `+0x20`). This establishes an association with the `/Script/Engine` package lookup, not that the value is the parent class. The helper's return semantics and the field's semantic name remain unknown.

Observed field initialization includes: `param_1[8] = 0` before the package lookup; bit-clears in `param_1[9]` using masks `0xFFFFFFFB` and `0xFFFFFFFD`; zeroing `param_1[0xF]` through `param_1[0x14]`; constants `0x41B80000`, `0x41A80000`, `0x461C4000`, and `0x41F00000` written to indices `0x0B`, `0x0C`, `0x0A`, and `0x0D`; and byte value `2` written at `param_1[0x0E]`. These are preserved as raw observations rather than assigning unverified property names.

**Resolved:** `FUN_015AA7E0` is constructor-like and calls `FUN_00D9EC20` before installing `PTR_FUN_02C1A34C`; it then performs an Engine-package lookup through `FUN_019F3750` and stores the result at offset `+0x20`.

**Still open:** identify `FUN_00D9EC20` and its vtable; determine whether the constructor sequence corresponds to a particular class inheritance chain; identify the callback slot in `FUN_00D507B0`; verify the FortCheatManager parent class; map the receiver's `+0xD0` implementation; trace reflected operation to HTTP construction/send; trace incoming MCP request parser.

**Next targeted inspection:** inspect `FUN_00D9EC20` decompiler output. It is the next constructor called before `FUN_015AA7E0` installs its own vtable pointer. Avoid interpreting the `/Script/Engine` lookup result as a superclass until `FUN_019F3750` and the member field are understood.

## Follow-up — 2027-01-01: FUN_00D9EC20 identified as the UObject base-constructor path

The owner supplied the decompiler output for `FUN_00D9EC20`, reached from `FUN_015AA7E0` and previously identified in the constructor-like chain. The routine writes `PTR_FUN_027411C0` into the instance's first word, calls `FUN_00D704D0`, checks initializer/object consistency, updates the initializer state, and returns the instance pointer.

The decisive evidence is its embedded CoreUObject diagnostic from `UObjectGlobals.cpp` (`0x8BD`):

```text
UObject(const FObjectInitializer&) constructor called but it's not the object that's currently being constructed with NewObject. Maybe you trying to construct it on the stack which is not supported.
```

The function checks the global construction-state flag `DAT_031C37C0`, then compares the object pointer held through `param_2` with the current `param_1`. If the initializer indicates an object is already being constructed and the pointers do not match (and the initializer pointer is not null), it emits the diagnostic through `FUN_00CEC730` / `FUN_00CDE7B0`. It then stores `param_1` into the initializer's first word and clears the byte at initializer offset `+0x0A`.

This is strong evidence that `FUN_00D9EC20` implements the `UObject(const FObjectInitializer&)` base-object constructor path. The current observed call chain is `LAB_00913540` → `FUN_0083FF50` → `FUN_015AA7E0` → `FUN_00D9EC20`. The successive routines install their own vtable pointers after calling the next constructor-like routine, which is consistent with layered base-to-derived object construction. The exact class names and formal inheritance edges for `FUN_0083FF50` and `FUN_015AA7E0` remain unknown.

`FUN_015AA7E0`'s earlier call to `FUN_019F3750(L"/Script/Engine")` and storage of that return at instance offset `+0x20` must not be conflated with the superclass relationship: this new `FUN_00D9EC20` evidence establishes the UObject base-constructor layer, but does not identify the intermediate class name or the FortCheatManager parent class.

**Resolved:** `FUN_00D9EC20` is strongly identified as the `UObject(const FObjectInitializer&)` constructor path from its CoreUObject source diagnostic and initializer-state handling.

**Still open:** identify the intermediate classes represented by `FUN_015AA7E0` and `FUN_0083FF50`; verify the callback argument slot in `FUN_00D507B0`; recover FortCheatManager's parent class by name; identify the runtime receiver's `+0xD0` implementation; trace reflected operation to HTTP construction/send; trace incoming MCP request parser.

**Next targeted inspection:** stop descending through the constructor chain at this point: the UObject base layer is reached. The more useful next step is to verify the callback roles and parent-class metadata using Listing around the `FUN_00D507B0` call in `FUN_0093A270`, then inspect the relevant class metadata/vtable to resolve the receiver's `+0xD0` slot. Do not treat the `/Script/Engine` lookup value at `+0x20` as a superclass pointer without independent evidence.

## Correction and resolution — 2027-01-01: superclass callback mapped to FUN_009548A0

The owner supplied Listing for `FUN_0093A270`, including the full `FUN_00D507B0` setup call for `FortCheatManager` at `0x0093A270–0x0093A2B7`. The 15 stack arguments are pushed in reverse order. At callee entry, the mapping is:

| Entry stack offset | Supplied value | Role indicated by the helper |
|---|---|---|
| `+0x04` | original package argument | package / outer namespace argument |
| `+0x08` | `FortCheatManager` | class name |
| `+0x0C` | `DAT_0318C108` | storage for the registered class pointer |
| `+0x10` | `LAB_00962820` | native-handler registration callback |
| `+0x14` | `0xA8` | class size argument |
| `+0x18` | `0x10000000` | class flags argument |
| `+0x1C`, `+0x20` | zero, zero | additional class metadata arguments |
| `+0x24` | `Game` | config name |
| `+0x28` | `LAB_00913540` | guarded constructor callback |
| `+0x2C` | `FUN_00EECAF0` | callback / metadata argument (exact role not assigned) |
| `+0x30` | `FUN_01372E50` | callback / metadata argument (exact role not assigned) |
| `+0x34` | `FUN_009548A0` | class-parent accessor callback |
| `+0x38` | `FUN_0058F6D0` | callback / metadata argument (exact role not assigned) |
| `+0x3C` | zero | final flag/argument |

The raw listing's symbol at `+0x2C` is `FUN_00eecaf0` (spelled exactly without spaces); the table above abbreviates no symbol semantics. The mapping follows the 32-bit push order and the callee stack-relative name `in_stack_00000034`.

In `FUN_00D507B0`, the callback at `in_stack_00000034` is invoked and its returned class-like pointer (`piVar4`) is passed to the newly created class object's vtable slot at byte offset `+0x114` (null is passed if the callback returns the same pointer as the class object). Therefore **`FUN_009548A0` is the superclass/class-parent accessor callback for `FortCheatManager`**, based on the observed argument mapping and use of its returned pointer.

`LAB_00913540`, at entry stack offset `+0x28`, is a separate callback. Its supplied decompiler output shows that it conditionally calls `FUN_0083FF50(param_1)` when `*param_1 != 0`. `FUN_0083FF50` is constructor-like: it calls `FUN_015AA7E0` before writing its own vtable pointer, and the latter calls `FUN_00D9EC20`, which is identified by its embedded Unreal `UObject(const FObjectInitializer&)` diagnostic. This makes the `LAB_00913540` slot consistent with a constructor callback, not the superclass accessor.

**Resolved:** the `FortCheatManager` superclass callback argument is `FUN_009548A0` (entry stack `+0x34`). The guarded constructor callback `LAB_00913540` is a separate argument at `+0x28`. The prior suggestion to inspect `LAB_00913540` as the superclass accessor is conclusively superseded.

**Next targeted inspection:** inspect the decompiler output for `FUN_009548A0`. It should reveal the exact parent class metadata returned for `FortCheatManager`. This is now the direct next task; do not revisit `LAB_00913540` for superclass discovery.


**Documentation correction (2027-01-01):** the callback table above now spells the `+0x2C` symbol exactly as shown in the Listing: `FUN_00EECAF0`. The previous temporary rendering with an inserted space was a transcription typo; no reverse-engineering conclusion changed.

## Follow-up — 2027-01-01: superclass callback delegates to FUN_019F6CB0

The owner supplied the decompiler output for the now-mapped superclass callback `FUN_009548A0`:

```cpp
void FUN_009548a0(void)
{
  FUN_019f6cb0(L"/Script/Engine");
  return;
}
```

This confirms that the callback delegates to `FUN_019F6CB0` with the package path `/Script/Engine`. In `FUN_00D507B0`, the callback at callee-entry stack offset `+0x34` is invoked and its result is treated as a class-like pointer passed to the newly created class object's virtual slot `+0x114`. However, Ghidra currently infers `FUN_009548A0` as returning `void` and does not show an explicit returned value in the decompilation.

This creates a prototype/ABI question rather than proving the callback's result. The machine-level routine may preserve `EAX` from `FUN_019F6CB0` through to `RET`, while Ghidra has an incomplete or incorrect return type; alternatively the helper/callback ABI needs further investigation. The `/Script/Engine` argument identifies a package path supplied to the helper, but does not by itself identify the parent class by name.

**Resolved:** `FUN_009548A0` is the callback supplied at `FUN_00D507B0` entry stack offset `+0x34`; its decompiled body calls `FUN_019F6CB0(L"/Script/Engine")`. The callback's actual return semantics remain unverified.

**Still open:** inspect `FUN_019F6CB0` and the Listing for `FUN_009548A0` to determine whether a class-like pointer is returned in `EAX`; identify the exact parent class; resolve the `FortCheatManager` dynamic receiver and its vtable `+0xD0` implementation; trace reflected operation to HTTP request construction/send; trace incoming MCP request parser.

**Next targeted inspection:** inspect the decompiler output for `FUN_019F6CB0`. Also capture its call/return Listing in `FUN_009548A0` if the helper's return type does not make the pointer flow explicit. Do not equate `/Script/Engine` with a class named `Engine` without further evidence.

## Follow-up — 2027-01-01: FortCheatManager superclass identified as Engine.CheatManager

The owner supplied the decompiler output for `FUN_019F6CB0`:

```cpp
int FUN_019f6cb0(undefined4 param_1)
{
  if (DAT_0326a49c == 0) {
    FUN_00d507b0(param_1,L"CheatManager",&DAT_0326a49c,&LAB_01a20020,0x5c,0x10000000,0,0,L"Engine",
                 &LAB_019d6bf0,FUN_00eecaf0,FUN_01372e50,FUN_0058f990,FUN_0058f720,0);
  }
  return DAT_0326a49c;
}
```

This resolves the superclass accessor result. `FUN_019F6CB0` lazily registers/obtains a class named `CheatManager` in the `/Script/Engine` package (the caller `FUN_009548A0` supplies that package path). It returns the cached class pointer `DAT_0326A49C`. Since the `FortCheatManager` class-registration helper invokes `FUN_009548A0` from its callback slot at callee-entry stack offset `+0x34` and passes the callback result to the newly created class object's virtual slot `+0x114`, the superclass of `FortCheatManager` is **`/Script/Engine.CheatManager`**.

The verified chain is therefore: `FortCheatManager` (`/Script/FortniteGame`) → `CheatManager` (`/Script/Engine`). The intermediate constructor-like routines `FUN_0083FF50` and `FUN_015AA7E0` remain not yet mapped to exact class names; their call sequence down to `FUN_00D9EC20` demonstrates UObject construction but is not sufficient to rename those intermediate types.

**Resolved:** `FortCheatManager`'s superclass is `CheatManager` from `/Script/Engine`, via callback `FUN_009548A0` → `FUN_019F6CB0` → cached class pointer `DAT_0326A49C`.

**Still open:** exact class identities for the intermediate constructor layers; exact dynamic class of a runtime receiver beyond its FortCheatManager compatibility; implementation behind receiver vtable slot `+0xD0`; reflected operation to HTTP request construction/send; incoming MCP request parser.

**Next targeted inspection:** with the class hierarchy now established, return to the operational dispatch question: identify the concrete implementation at the FortCheatManager-compatible receiver's vtable slot `+0xD0`, then trace the reflected operation toward the HTTP request object and WinINet transport. Do not spend further time on the superclass accessor unless a discrepancy appears.

## Follow-up — 2027-01-01: FortCheatManager direct superclass identified as Engine.CheatManager

The owner supplied the decompiler output for `FUN_019F6CB0`. It lazily calls `FUN_00D507B0` with class name `CheatManager`, class-pointer storage `DAT_0326A49C`, package/config metadata for `Engine`, and class callbacks, then returns `DAT_0326A49C`.

The previously verified `FortCheatManager` class registration at `FUN_0093A270` passes `FUN_009548A0` in the callee-entry stack slot `+0x34`. `FUN_00D507B0` invokes that callback and passes its return value to the new class object's virtual slot `+0x114`, which is the observed parent-class relationship setup. `FUN_009548A0` calls `FUN_019F6CB0(L"/Script/Engine")`; the helper resolves `CheatManager` in the Engine package and returns the cached class pointer. Therefore the direct superclass is **`/Script/Engine.CheatManager`**, and the class relationship is `/Script/FortniteGame.FortCheatManager` → `/Script/Engine.CheatManager`.

The constructor-like chain `LAB_00913540` → `FUN_0083FF50` → `FUN_015AA7E0` → `FUN_00D9EC20` remains useful evidence for construction, with the final routine identified as the UObject FObjectInitializer constructor path. The exact class identities of the two intermediate constructor-like layers remain unresolved.

**Resolved:** `FortCheatManager` directly derives from Engine's `CheatManager`; the superclass accessor is `FUN_009548A0` → `FUN_019F6CB0` → `DAT_0326A49C`.

**Still open:** exact intermediate constructor class names; exact dynamic class of a runtime receiver beyond its FortCheatManager compatibility; implementation behind receiver vtable slot `+0xD0`; reflected operation to HTTP request construction/send; incoming MCP request parser.

**Next targeted inspection:** resume operational analysis. Identify the implementation behind the FortCheatManager-compatible receiver's virtual slot `+0xD0`, then trace the reflected operation toward HTTP request creation and WinINet transport. Do not spend further effort identifying the already-resolved superclass unless contradictory evidence appears.


## Follow-up — 2027-01-01: bulk Ghidra dataset audit and reflected receiver chain refinement

The owner created a separate private repository containing a bulk Ghidra export for the pinned main-root client. The private dataset's initial commit is `0cfda289f1da757bb121629be679e61402119df4`. Its manifest and repository tree were independently checked during this review.

### Dataset coverage and limits

The private export contains:
- 98,059 function-index rows, with entry address, Ghidra name, body size, signature, external flag, and thunk flag.
- 743,767 direct call-edge rows across 17 CSV parts.
- 472 individual decompiler/listing text exports.
- 28 seed-resolution rows: 24 `FOUND` and 4 `NOT_FOUND`.

All 743,767 call-edge rows in the exported parts were marked `resolved_function=true`. This describes the exporter's resolution flag for direct call-edge destinations; it does not mean that virtual calls, function-pointer calls, Unreal reflection, or runtime dispatch have been resolved. The 472 individual TXT files are a selected subset, not a complete decompilation of all 98,059 indexed functions.

The four `NOT_FOUND` seeds are not all missing code:
- `00962820` is the native-handler registration callback label `LAB_00962820`.
- `0120a5a0` is the ProcessRequest implementation label `LAB_0120a5a0`.
- `0120cb20` is the SetURL implementation label `LAB_0120cb20`.
- `0120c8a0` is the SetContentAsString implementation label `LAB_0120c8a0`.

These entries need label/listing context rather than treatment as ordinary function-index rows. The export includes label-context handling for this reason.

### Reflected operation receiver refinement

The exported decompilation for `FUN_00864400` makes the object flow more precise. The function loads:

```cpp
iVar1 = *(int *)(*(int *)(param_1 + 0x18) + 0xb6c);
```

It later calls `FUN_0091f790`. The corresponding Listing at the call site sets `ECX=ESI`, where ESI contains that loaded `iVar1`, immediately before the call. Therefore the hidden this/receiver passed to `FUN_0091f790` is the nested pointer obtained through `[param_1+0x18]+0xb6c`, not simply the outer object passed to `FUN_00864400`.

This refines the earlier description of the `+0xD0` dispatch target: the target object is **not established as the FortCheatManager instance itself**. The outer handler is on the registered `McpHeroAssignToBuilding` / `FortCheatManager` native-function path, but the concrete class and semantic identity of the nested receiver remain unresolved.

Inside `FUN_0091f790`, the code performs the two-word reflected-function lookup through `FUN_00da3580), pushes the returned function pointer and prepared parameter data, then calls the nested receiver's vtable slot `+0xD0`. The call pattern remains strongly consistent with `UObject::ProcessEvent(UFunction*, Parameters)`; the concrete vtable implementation and runtime class have not been independently recovered.

The exported function index also confirms a second direct caller of `FUN_0091f790`, `FUN_007b1b40` at call site `0x007b1de0`. Its selected decompilation is included in the next targeted export scope rather than inferred from the call graph alone.

### HTTP consumer classification boundary

The direct-call index shows many references to the generic HTTP subsystem accessor `FUN_01205580`. One previously inspected caller, `FUN_01480040`, is AnalyticsET and is not Fortnite MCP/profile traffic. Other callers must be classified individually; sharing the HTTP accessor does not make them MCP requests.

Existing FCB-015 evidence still establishes the generic WinINet request, SetURL, ProcessRequest, request factory, and URL parsing path. No new direct edge from the reflected `AssignWorkerToBuilding` or `ConsumeItems` operation to a specific HTTP request instance has yet been established. The MCP `BaseServiceMcp` base URL source also remains unresolved. The incoming MCP request parser remains a separate open question.

### Next targeted action

Use the targeted Ghidra exporter to collect:
1. the full `FUN_007b1b40` caller and all selected MCP operation functions;
2. every function that references the two MCP URL-key globals and reflected operation-name globals;
3. all direct callers of the HTTP subsystem accessors, request factory, and WinINet transport;
4. defined-string references for BaseServiceMcp, identity/auth, profile, catalog, session, and notification services;
5. the four LAB_ label instruction contexts.

Do not infer that every HTTP accessor caller is MCP. Classify consumers from their source markers, strings, call-site arguments, and request data flow. No client was launched and no production service was contacted during this dataset review.
