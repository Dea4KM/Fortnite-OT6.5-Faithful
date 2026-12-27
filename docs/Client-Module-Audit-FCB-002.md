# Client Module Audit — FCB-002

**Record ID:** FCB-002  
**Operation:** Recursive native-binary and Unreal descriptor inventory  
**Scan timestamp:** 2026-12-27T23:26:03.4241265+02:00  
**Status:** Completed; no dedicated server artifact identified by this scan  
**Evidence:** [Generated module audit report](../reports/Fortnite-Client-Module-Audit-20261227-232603.md)

## Addendum — FCB-003 build identity resolution

The follow-up recursive build-layer scan established the nested layer's identity:
- Main tree: UE 4.12.0 / CL 2870186, PE x86.
- Nested `.lysEB/Install`: UE 4.14.0 / CL 3240987, PE x64.

This resolves the question in this report's original sections 3 and 6 about which Build.version belongs to the nested tree. The earlier wording below records the state at the time of FCB-002 and is superseded by [FCB-003](Client-Build-Layer-Audit-FCB-003.md). The nested client has its own 864,813,522-byte Fortnite game PAK. Keep the two layers separate.


## 1. Scope and provenance

The scan recursively enumerated files beneath the client root, including the nested `.lysEB/Install` tree. It reports:

- PowerShell 5.1.26100.10248
- 1,484 files enumerated
- 0 enumeration warnings/errors
- No game files modified, hashed, deleted, launched, or sent over the network

The report is archived unchanged in the repository. It includes relative paths and the client-root folder label, not a personal absolute path.

## 2. Aggregate findings

| Type | Count |
|---|---:|
| DLL | 166 |
| EXE | 9 |
| `.modules` | 0 |
| `.target` | 0 |
| `.uproject` | 0 |
| `.uplugin` | 0 |
| INI | 4 |

The audit reports no Unreal module/target manifests and no project/plugin descriptors anywhere beneath the scanned root.

## 3. Two binary trees are present

### Main root tree

The main tree's Fortnite client is:

`FortniteGame/Binaries/Win32/FortniteClient-Win64-Shipping.exe`

- Size: 50,140,608 bytes
- PE machine: x86 (0x014C)

The name contains `Win64`, but the PE header inspected by the scanner reports x86. The PE header is stronger architecture evidence than the filename.

The main tree also contains:
- `Engine/Binaries/Win32/CrashReportClient.exe` — 11,168,768 bytes, x86
- `Engine/Binaries/Win32/UnrealCEFSubProcess.exe` — 7,363,584 bytes, x86
- `FortniteGame/Binaries/Win32/FortniteLauncher.exe` — 147,968 bytes, x86, file/product version 1.0.0.0
- `Engine/Binaries/ThirdParty/CEF3/Win32/wow_helper.exe` — 67,072 bytes, PE machine x64

The `wow_helper.exe` architecture is an observed detail; do not infer that the main game client is 64-bit from it.

### Nested `.lysEB/Install` tree

A second Fortnite client executable exists at:

`.lysEB/Install/FortniteGame/Binaries/Win64/FortniteClient-Win64-Shipping.exe`

- Size: 70,151,104 bytes
- PE machine: x64 (0x8664)

The nested tree also contains:
- `.lysEB/Install/Engine/Binaries/Win64/CrashReportClient.exe` — 15,962,624 bytes, x64
- `.lysEB/Install/Engine/Binaries/Win64/UnrealCEFSubProcess.exe` — 9,852,928 bytes, x64
- `.lysEB/Install/FortniteGame/Binaries/Win64/FortniteLauncher.exe` — 147,968 bytes, x86, file/product version 1.0.0.0
- Win64 CEF, PhysX, Ogg, Vorbis, and Visual C++ runtime DLLs

This establishes that the scanned directory contains two distinct binary layouts: a main 32-bit game tree and a nested 64-bit game tree. It does not yet establish which one the distribution intended to be launched, whether the nested tree is complete, or which build descriptor belongs to it.

## 4. Server-related candidates

The filename filter for `server`, `dedicated`, or `zone` returned only unrelated false positives:
- A Windows API timezone DLL
- ICU timezone resource files
- Slate DropZoneIndicator image assets

No obvious Fortnite server executable or server-named module was identified.

**Bounded conclusion:** FCB-002 found no obvious dedicated-server binary or Unreal server module manifest in the scanned tree. This is not proof that server functionality is absent: code could be embedded in differently named binaries or the relevant executable/module may not be included in this distribution.

## 5. Configuration and descriptors

- Four `.ini` files were counted across the recursive tree. The report did not emit their individual paths; their locations must be listed in a targeted follow-up.
- No `.modules`, `.target`, `.uproject`, or `.uplugin` files were found anywhere under the scanned root.

FCB-001 found no loose INI files in the two expected top-level config directories. The recursive count of four therefore warrants a path-specific follow-up, especially to establish whether they belong to the nested installation.

## 6. Interpretation

1. The distribution contains an apparent 32-bit main client tree and a separate 64-bit nested installation tree.
2. The executable suffix `Win64` cannot be trusted as an architecture indicator; PE headers must be used.
3. The nested tree is a significant candidate for explaining the folder suffix `2252016-3240987`, but FCB-002 did not inspect its `Build.version`, so no build/changelist is assigned to it yet.
4. No separate dedicated-server executable was found by filename in the complete scan, but the result is not conclusive about code compiled into another binary.
5. The four INI files need exact relative paths and contents inspected before their role is known.

## 7. Limitations

This audit did not:
- Read any `Build.version` files outside the FCB-001 root descriptor.
- Hash or list PAK contents.
- Inspect binary imports/exports or embedded strings.
- Determine which client tree the launcher actually starts.
- Execute either client.
- Capture runtime logs or network requests.
- Verify that the nested install is complete or usable.

## 8. Next investigation

FCB-003 will identify every `Build.version`, every PAK container, and both client/launcher executables recursively, recording relative paths, PE architectures, file versions, and descriptor hashes. It will not hash large PAKs. This will determine whether the nested tree is a separate build and whether its content containers are present.
