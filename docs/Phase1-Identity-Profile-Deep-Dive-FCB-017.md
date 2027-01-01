# FCB-017 — Phase 1 Identity and Profile Bootstrap Deep-Dive Export

**Status:** Ghidra export run successful; private-repository upload and semantic review pending.  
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

The raw export is intended for the private repository [Fortnite-OT65-Ghidra-Analysis](https://github.com/Dea4KM/Fortnite-OT65-Ghidra-Analysis), not this public project repository.

At the time this dossier was written, the private repository's `main` branch was at commit `a88afd85a37add2bfebb5803754d6faa0b3aa04f`. Its root contained the earlier `phase1-targeted-export-20270101-214034` dataset but **did not contain** `phase1-deepdive-20270101-223348`. The current session did not have access to the local Windows staging folder, so the new export has not been uploaded or independently checked in GitHub. Do not treat the export as archived until that folder appears in the private repository and its tree is verified.

No proprietary executable, PAK, DLL, Ghidra project/database, save, credential, token, or personal absolute path belongs in this public repository.

## What this run does and does not establish

**Established by the run:** the selected 15 function addresses are defined and were successfully decompiled by the script; every one of the 19 selected reference targets had cross-references; 42 context rows were emitted; the Ghidra program was not modified.

**Not established by the run:** the order of CreateAccount/Login/RefreshAuth/VerifyAuth; the initial unauthenticated bootstrap request; the minimum profile/catalog/backend-version response set; the FortMcp/McpProfile initialization order; which operation owns or supplies the base MCP host; the exact MCP-operation-to-HTTP send edge; or runtime behavior on the local client.

Earlier FCB-013/FCB-015 work already shows that some identity requests require an authenticated user and that separate request builders exist. Those observations must not be collapsed into a complete startup sequence without reviewing the new function bodies and reference contexts.

## Next steps

1. Upload the exact local export folder to the private analysis repository and verify the resulting commit/tree.
2. Review the 15 decompilations and 42 reference contexts against the function/reference indexes.
3. Record only source-supported request ordering, state preconditions, request fields, response handling, and profile bootstrap dependencies in a dated FCB-017 continuation.
4. Keep the outstanding CL2870186 redirect test isolated to a disposable client copy and a local HTTP logger. No retired production endpoint should be contacted.

## Related records

- [FCB-013 — MCP Client Service Contract](MCP-Client-Service-Contract-FCB-013.md)
- [FCB-015 — Ghidra MCP Call-Path Analysis](Ghidra-MCP-Call-Path-Analysis-FCB-015.md)
- [FCB-016 — External OT6.5 Research and Local MCP Redirect](External-OT65-Research-FCB-016.md)
- [Scan and Build Log](Scan-and-Build-Log.md)
