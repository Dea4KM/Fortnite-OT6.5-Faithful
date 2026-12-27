# UnrealPak Discovery and Compatibility Probe

- Scan timestamp (local, ISO 8601): 2026-12-28T01:45:43.4719053+02:00
- PowerShell version: 5.1.26100.10248
- Scope: selected common Unreal/Epic installation folders plus any additional paths supplied by the user.
- The only execution test runs each candidate with no arguments to capture its command-line usage. No PAK file is opened, read, listed, extracted, or changed.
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

#### No-argument usage probe

- Status: Completed
- Exit code: 1

~~~text
LogPakFile:Error: No pak file name specified. Usage:
LogPakFile:Error:   UnrealPak <PakFilename> -Test
LogPakFile:Error:   UnrealPak <PakFilename> -List
LogPakFile:Error:   UnrealPak <PakFilename> -Extract <ExtractDir>
LogPakFile:Error:   UnrealPak <PakFilename> -Create=<ResponseFile> [Options]
LogPakFile:Error:   UnrealPak <PakFilename> -Dest=<MountPoint>
LogPakFile:Error:   UnrealPak GenerateKeys=<KeyFilename>
LogPakFile:Error:   UnrealPak GeneratePrimeTable=<KeyFilename> [-TableMax=<N>]
LogPakFile:Error:   UnrealPak <PakFilename1> <PakFilename2> -diff
LogPakFile:Error:   UnrealPak -TestEncryption
LogPakFile:Error:   Options:
LogPakFile:Error:     -blocksize=<BlockSize>
LogPakFile:Error:     -bitwindow=<BitWindow>
LogPakFile:Error:     -compress
LogPakFile:Error:     -encrypt
LogPakFile:Error:     -order=<OrderingFile>
LogPakFile:Error:     -diff (requires 2 filenames first)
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

#### No-argument usage probe

- Status: Completed
- Exit code: 1

~~~text
LogPakFile:Error: No pak file name specified. Usage:
LogPakFile:Error:   UnrealPak <PakFilename> -Test
LogPakFile:Error:   UnrealPak <PakFilename> -List
LogPakFile:Error:   UnrealPak <PakFilename> -Extract <ExtractDir>
LogPakFile:Error:   UnrealPak <PakFilename> -Create=<ResponseFile> [Options]
LogPakFile:Error:   UnrealPak <PakFilename> -Dest=<MountPoint>
LogPakFile:Error:   UnrealPak GenerateKeys=<KeyFilename>
LogPakFile:Error:   UnrealPak GeneratePrimeTable=<KeyFilename> [-TableMax=<N>]
LogPakFile:Error:   UnrealPak <PakFilename1> <PakFilename2> -diff
LogPakFile:Error:   UnrealPak -TestEncryption
LogPakFile:Error:   Options:
LogPakFile:Error:     -blocksize=<BlockSize>
LogPakFile:Error:     -bitwindow=<BitWindow>
LogPakFile:Error:     -compress
LogPakFile:Error:     -encrypt
LogPakFile:Error:     -order=<OrderingFile>
LogPakFile:Error:     -diff (requires 2 filenames first)
~~~

## 3. Search warnings

No recursive search warnings were recorded.

## 4. Limits

- Default roots cover common Epic/Unreal installation locations only. They are not a full-disk search.
- Supply extra -SearchRoots paths if UnrealPak may be installed elsewhere.
- A successful no-argument usage probe only confirms the executable starts and emits CLI usage; it does not prove PAK compatibility.
- This tool does not open or modify game PAK files.
- No client files were modified.
