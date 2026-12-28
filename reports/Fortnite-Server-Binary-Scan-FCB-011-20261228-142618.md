# FCB-011 FortniteServer Binary and Module Scan

- Timestamp (local, ISO 8601): 2026-12-28T14:26:18.6724131+02:00
- PowerShell: 5.1.26100.10248
- Verified build: UE 4.12.0 / CL 2870186 / ++Fortnite+Release-Live
- Scope: main-root Engine\Binaries\Win32 and FortniteGame\Binaries; manifest/name inventory outside the nested .lysEB layer.
- Mode: read-only metadata and embedded-string scan. No files are modified or executed.
- Nested .lysEB build layer is explicitly excluded.

## Main-root binary inventory

- `Engine/Binaries/Win32/CrashReportClient.exe` | 11168768 bytes | x86 (0x014C) | SHA-256 `B462099873D04B5AB508D706CD2EAC62B8DE218D365727724882D356B2F015B2`
- `Engine/Binaries/Win32/UnrealCEFSubProcess.exe` | 7363584 bytes | x86 (0x014C) | SHA-256 `549E382FEB606455B9FDDB372FCB31D7187261AE2714C42A4CA3A0FF97C687ED`
- `FortniteGame/Binaries/Win32/FortniteClient-Win64-Shipping.exe` | 50140608 bytes | x86 (0x014C) | SHA-256 `FF41A6CFEB4FD6E72959D9FDF3BA9E031259832432713E12B21CF3F2E4C528A6`
- `FortniteGame/Binaries/Win32/FortniteLauncher.exe` | 147968 bytes | x86 (0x014C) | SHA-256 `FBF48599EA966593C68332DCB2782CE7B3B0C988DC642B8C49B174BE4EC0A068`

## Module and target manifests

- No .modules or .target files found in the main root outside .lysEB.

## Fortnite/server-named file candidates

- No main-root file names matched FortniteServer, FortGameMode, or DedicatedServer outside .lysEB.

## Embedded string search

Search targets are the EXE/DLL files listed in the main-root binary inventory above. Each file is read as raw bytes and decoded as ASCII and UTF-16LE for exact case-insensitive identifier matching.
Offsets are zero-based byte offsets in the original file. At most 5 offsets per term and encoding are recorded.

### FortniteGame/Binaries/Win32/FortniteClient-Win64-Shipping.exe

- `FortGameModeEmptyDedicated` [UTF-16LE]: 3 occurrence(s); byte offsets: 38021570, 38031746, 38647622
- `FortGameModeFrontEnd` [UTF-16LE]: 3 occurrence(s); byte offsets: 37699294, 37710106, 38581582
- `OnlineSubsystemMcp` [ASCII]: 1760 occurrence(s); byte offsets: 44508623, 44508775, 44509183, 44509591, 44510063
- `OnlineSubsystemMcp` [UTF-16LE]: 75 occurrence(s); byte offsets: 37311888, 37314384, 37314464, 37314552, 37314624
- `McpDedicatedServerCommandUrl` [UTF-16LE]: 1 occurrence(s); byte offsets: 36076000
- `McpClientCommandUrl` [UTF-16LE]: 1 occurrence(s); byte offsets: 36827872
- `FortMcpProfileAccount` [UTF-16LE]: 3 occurrence(s); byte offsets: 37805250, 37815870, 38002858
- `FortMcpWorlds` [ASCII]: 42 occurrence(s); byte offsets: 37051202, 37051946, 37066058, 37066650, 37067274
- `FortMcpWorlds` [UTF-16LE]: 5 occurrence(s); byte offsets: 36747236, 36748532, 37806022, 38029718, 38039826
- `FortGameInstance` [ASCII]: 16 occurrence(s); byte offsets: 36642883, 36644259, 36652771, 36653403, 36661403
- `FortGameInstance` [UTF-16LE]: 7 occurrence(s); byte offsets: 36689794, 36690106, 36691578, 36692202, 37920426

- Target identifiers were found in 1 scanned PE image(s).
## Interpretation limits

- A positive hit proves only that the identifier bytes occur in that file; it does not prove a class is registered, loadable, or usable by a server target.
- No hit does not prove the implementation is absent. Names may be stripped, encoded, stored in another representation, or located in files outside this bounded scan.
- The search excludes the nested `.lysEB` installation and excludes Engine ThirdParty binaries. It does not scan the 13.4 GB PAK payload or attempt disassembly.
- Project metadata declares FortniteServer as ServerOnly; this scan tests whether relevant identifiers or separately named files are present in the selected main-root binaries.
- No binary is executed, patched, or uploaded by this script.

