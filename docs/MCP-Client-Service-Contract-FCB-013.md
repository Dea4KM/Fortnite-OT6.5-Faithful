# MCP Client Service-Contract Investigation — FCB-013

**Record ID:** FCB-013  
**Operation:** Read-only inspection of the main client executable's printable MCP/service strings and hash-verified network/profile configuration  
**Status:** Initial local execution completed successfully for the pinned client PE scan. FCB-009 INI re-read was skipped because the workbench was unavailable; the 300-entry result listing is capped (346 total matches). A complete listing is required before ruling out standalone hostname candidates.  
**Target:** Main root UE 4.12.0 / CL 2870186 only  
**Purpose:** Determine how the client resolves MCP service hosts and what identity, profile, session, catalog, matchmaking, notification, and XMPP contracts are visible from the shipped client/configuration.

## 1. Evidence carried forward

FCB-010 established the following from the six extracted text inputs:

- DefaultEngine.ini selects DefaultPlatformService=MCP.
- The project enables OnlineSubsystemMcp, XMPP, notification handling, notification transport management, and XMPP notification transport.
- Configured MCP routes are relative paths, not complete base URLs:
  - Client profile: /api/game/v2/profile/{accountId}/client/{fname}?profileId={profileId}
  - Dedicated-server profile: /api/game/v2/profile/{accountId}/dedicated_server/{fname}?profileId={profileId}
  - Cheat profile: /api/game/v2/profile/{accountId}/cheat/{fname}?profileId={profileId}
  - Catalog: /api/storefront/v2/catalog
  - Homebase: /api/game/v2/homebase/{accountId}
  - Outpost: /api/game/v2/outpost/{accountId}
  - World/session enumeration: /api/matchmaking/session/search
- Identity configuration enables XMPP reconnect. Session and game-access sections contain HTTP retry settings; OnlineStoreMcp uses namespace fn; private XMPP chat is friends-only.
- DefaultEngine.ini contains absolute URLs in other sections, including an analytics URL and Epic Purchase Flow URLs. Their presence does not establish an MCP base URL.
- The inspected configuration candidates did not establish the MCP service hostname/base URL.
- The project configuration and dedicated-server INI disagree on bEnableDefaultServiceTracker; effective precedence remains unresolved.

FCB-012 then scanned all 64 PE files in the main root and found extensive OnlineSubsystemMcp, McpClientCommandUrl, and McpDedicatedServerCommandUrl strings in the shipping client executable. It did not inspect string call sites or recover a service hostname.

## 2. FCB-013 questions

This pass is designed to narrow, not assume, the following:

1. Does the shipping client contain absolute HTTP(S) service URL literals or URL/base-address property names associated with MCP?
2. Which identity, login, profile, catalog, session, matchmaking, XMPP, notification, and service-tracker strings are present in the client binary?
3. Which relevant values are already explicit in the three verified INI files, and which are not?
4. Are any absolute URLs in the configs unrelated (analytics, purchase flow, platform integration) and therefore unsuitable as an MCP base without code linkage?

The scan cannot resolve a string's consuming code path. It records candidates and offsets so a later targeted disassembly or runtime trace can be scoped to concrete evidence.

## 3. Scope and identity gates

The committed tool validates:

- Engine/Build/Build.version is UE 4.12.0 / CL 2870186.
- FortniteGame/Binaries/Win32/FortniteClient-Win64-Shipping.exe is exactly 50,140,608 bytes with SHA-256 FF41A6CFEB4FD6E72959D9FDF3BA9E031259832432713E12B21CF3F2E4C528A6.
- When the FCB-009 workbench is available, BaseEngine.ini, DefaultEngine.ini, and DefaultGame.ini must match the recorded file sizes and SHA-256 values before they are read. Their absence does not block the client PE string scan.

It then:
- Scans the shipping client PE for printable ASCII and UTF-16LE string runs related to HTTP(S), /api/, MCP, service hosts/base URLs, auth/login/identity, profile/account, session/matchmaking, catalog/store, XMPP, and notifications.
- Records occurrence counts, encoding, and up to five byte offsets per unique string.
- Reads only the three hash-verified FCB-009 INIs and emits relevant settings with source line numbers.
- Redacts URL query strings and common bearer/JWT-like values in binary-string output and common secret-bearing settings in config output.

## 4. Safety boundaries

- Read-only. No executable is launched, no client file is changed, and no server is contacted.
- No PAK, cooked asset, map, save, local log, registry, environment variable, process command line, launcher cache, credential, or token file is inspected.
- The nested .lysEB UE4.14 layer is not used.
- Reports contain relative paths, sizes, hashes, matched text candidates, and offsets. They do not include the absolute client/workbench roots.
- String matches do not establish that the client calls an endpoint, that an endpoint is live, or that a URL is the MCP base address.
- A missing string does not prove that the value is absent; the program may construct, encrypt, compress, or retrieve it dynamically.

## 5. Run procedure

Use Windows PowerShell 5.1. The FCB-009 workbench is optional. Run the following in one PowerShell window. When the default FCB-009 folder exists, the tool checks all three source hashes and scans the INIs. When it does not exist, the tool skips the INI re-read and still completes the pinned executable string scan; the previous configuration findings remain in FCB-010.

    $ErrorActionPreference = 'Stop'
    $script = Join-Path $env:USERPROFILE 'Downloads\Inspect-MCPClientServiceContract-FCB013.ps1'
    $url = 'https://raw.githubusercontent.com/Dea4KM/Fortnite-OT6.5-Faithful/main/tools/Inspect-MCPClientServiceContract-FCB013.ps1'
    Invoke-WebRequest -Uri $url -OutFile $script
    Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
    $clientRoot = 'C:\Fortnite OT6.5 Faithful\Fortnite (2252016-3240987)'
    & $script -ClientRoot $clientRoot

If the FCB-009 workbench exists in a different location, optionally add -WorkbenchRoot 'D:\Path\To\FCB-009-20261228-041941'. If that explicitly supplied folder is wrong or its three files are missing/modified, the tool stops rather than silently using unverified configuration. Do not select the nested .lysEB installation.

When the workbench is unavailable, the report records that the INI re-read was skipped and points back to the archived FCB-010 report. No PAK re-extraction is required for the client PE string scan.

The report is written under Documents\Fortnite-Research-Reports with a name beginning Fortnite-MCP-Service-Contract-FCB-013-. Review it for private content before uploading only that Markdown report into the repository's reports/ folder. Do not upload the shipping executable or extracted INIs.

If the report reaches its output caps, rerun with a larger cap only for the affected section, for example:

    & $script -ClientRoot $clientRoot -MaxBinaryStrings 600 -MaxConfigLines 500

## 6. Executed result — 2026-12-28

**Run:** 2026-12-28T19:50:43.2318503+02:00; Windows PowerShell 5.1.26100.10248.  
**Status:** Successful bounded PE scan; configuration re-read skipped; candidate output capped.  
**Report:** [FCB-013 report](../reports/Fortnite-MCP-Service-Contract-FCB-013-20261228-195043.md); sanitized GitHub blob SHA `3cc88cb407a00ee837be6b0ed538fd50c434c28b`.  
**Tool:** [FCB-013 scanner](../tools/Inspect-MCPClientServiceContract-FCB013.ps1); updated source blob includes embedded absolute-path redaction.

### Identity and scope

- The report confirms UE 4.12.0 / CL 2870186 / `++Fortnite+Release-Live`.
- The shipping client PE matches the pinned 50,140,608-byte file and SHA-256 `FF41A6CFEB4FD6E72959D9FDF3BA9E031259832432713E12B21CF3F2E4C528A6`.
- The FCB-009 workbench was unavailable. No INI files were re-read; FCB-010 remains the source for previously verified configuration.
- The scan was read-only: no executable launched, no network request made, no PAK opened, and no client file modified.

### Observed binary strings

- 346 unique strings matched the scanner patterns; 300 were emitted and 46 were omitted by the output cap.
- The emitted absolute URL-like candidates point to certificate/OCSP/CRL and certificate-policy resources, cURL documentation, W3C and Jabber/XMPP protocol namespaces, and Google Talk/Jingle-related protocol references. None is an evident Fortnite MCP base URL.
- MCP-relevant names and embedded source-file markers identify client code areas for `OnlineIdentityMcp`, `OnlineSessionAsyncMcp`, `OnlineSessionInterfaceMcp`, `OnlineAccountMappingMcp`, `OnlineCatalogServiceMcp`, `OnlineGameAccessMcp`, `McpProfile`, `McpProfileGroup`, `FortMcpWorlds`, and `FortMcpContext`.
- Additional visible API/service markers include `OnlineIdentity.Login`, `OnlineIdentity.ClientAuth`, `OnlineIdentity.RefreshAuth`, `OnlineIdentity.VerifyAuth`, `OnlineIdentity.GenerateExchangeCode`, `OnlineCatalogService.QueryCategories`, `QueryCurrencies`, `QueryItems`, `QueryOffers`, `BaseServiceMcp.QueryBackendVersion`, and `QueryGameBackendVersion`.
- These are printable string and compiled source-path observations, not resolved call sites. They do not establish which requests run at startup, which services are mandatory, or whether any endpoint is live.

### Interpretation and caveat

The current emitted list does **not** identify an MCP hostname or complete MCP service URL. However, the scanner sorts bare domain-like strings into its lowest-priority group. Because 46 of 346 matches were omitted, a standalone hostname could be among those omitted records. Therefore the host lookup remains unresolved; this report cannot support a definitive negative hostname conclusion.

The GitHub archival copy was sanitized after review: embedded absolute Windows source/build paths were replaced with `[REDACTED_PATH]\\<filename>`. The original local report is unchanged. The scanner was updated to apply the same redaction to future reports.

**Next action:** Rerun the same pinned client scan with `-MaxBinaryStrings 600` (maximum supported by the tool), upload the new report, and review all 346 candidates before proceeding to targeted static analysis. Do not start a backend or contact a production service based on these strings.

## 7. Decision after execution

- If the client PE reveals an absolute URL literal, correlate it with MCP/service-related class/property strings and INI consumers before treating it as a base URL.
- If only relative routes and service class names are found, the hostname remains unresolved. The next step is a narrower static inspection of the code references around the relevant URL properties or a controlled runtime trace of the client's outbound requests. No request should be sent to a retired production service merely to test it.
- Identify the minimum startup contracts separately: identity/account acquisition, client profile query/update, catalog, Homebase/Outpost, matchmaking/session search, and notification/XMPP are distinct service concerns. Do not assume every configured route is required for offline startup.
- Keep local profile/API emulation separate from authoritative mission simulation. Do not activate QA CheatScript grant commands or inject inventory/resources.

## 8. Related records

- FCB-010 configuration/module triage: docs/Configuration-and-Module-Triage-FCB-010.md
- FCB-010 complete report: reports/Fortnite-Configuration-Inspection-FCB-010-20261228-043218.md
- FCB-012 complete main-root PE inventory dossier: docs/Complete-MainRoot-Binary-Inventory-FCB-012.md
- FCB-012 report: reports/Fortnite-All-MainRoot-Binaries-FCB-012-20261228-165446.md
- FCB-013 scan tool: tools/Inspect-MCPClientServiceContract-FCB013.ps1
- Chronological scan/build log: docs/Scan-and-Build-Log.md
