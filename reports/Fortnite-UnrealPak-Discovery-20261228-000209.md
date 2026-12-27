# UnrealPak Discovery and Compatibility Probe

- Scan timestamp (local, ISO 8601): 2026-12-28T00:02:09.0709903+02:00
- PowerShell version: 5.1.26100.10248
- Scope: selected common Unreal/Epic installation folders plus any additional paths supplied by the user.
- The only execution test is UnrealPak.exe -Help. No PAK file is opened, read, listed, extracted, or changed.
- Absolute search paths are not written to this report; paths are relative to a named search root.

## 1. Search roots

- Root 1: Epic Games â€” exists and was searched recursively
- Root 2: Unreal Projects â€” exists and was searched recursively

## 2. UnrealPak candidates

### Candidate 1

- Search root: Epic Games
- Relative path: UE_4.12\Engine\Binaries\Win64\UnrealPak.exe
- Size: 6216640 bytes
- PE architecture: x64 (0x8664)
- File version: 
- Product version: 
- Associated Engine Build.version: found
- Engine version: 4.12.5
- Changelist: 3039270
- Branch: ++UE4+Release-4.12
- Build.version SHA-256: F35D6F09F53678C9D0BF12C998A8578835A2EF7FEEE002CDE72F0976E3F70E84

#### Help probe

- Status: Completed
- Exit code: 1

~~~text
LogPakFile:Display: Added 0 entries to add to pak file.
LogPakFile:Error: No files specified to add to pak file.
~~~

### Candidate 2

- Search root: Epic Games
- Relative path: UE_4.14\Engine\Binaries\Win64\UnrealPak.exe
- Size: 6272448 bytes
- PE architecture: x64 (0x8664)
- File version: 
- Product version: 
- Associated Engine Build.version: found
- Engine version: 4.14.3
- Changelist: 3249277
- Branch: ++UE4+Release-4.14
- Build.version SHA-256: DB5183EC1A6B7A518A5F411E8A6B129D9AC3DAF5D405F4E675A96ECF654634CA

#### Help probe

- Status: Completed
- Exit code: 1

~~~text
LogPakFile:Display: Added 0 entries to add to pak file.
LogPakFile:Error: No files specified to add to pak file.
~~~

## 3. Search warnings

No recursive search warnings were recorded.

## 4. Limits

- Default roots cover common Epic/Unreal installation locations only. They are not a full-disk search.
- Supply extra -SearchRoots paths if UnrealPak may be installed elsewhere.
- A successful help probe only confirms the executable starts and prints its CLI usage; it does not prove PAK compatibility.
- This tool does not open or modify game PAK files.
- No client files were modified.
