# Fortnite PAK Selective Extraction â€” FCB-008

- Timestamp (local, ISO 8601): 2026-12-28T03:36:16.6346618+02:00
- Status: SUCCESS
- Target: main Fortnite UE 4.12.0 / CL 2870186 PAK only.
- PAK filename: FortniteGame-WindowsClient.pak
- PAK size: 13434345568 bytes
- Required main-client PAK size: 13434345568 bytes
- repak: repak_cli 0.2.3
- repak.exe SHA-256: FCD538E5994B9BB833622D425AE346F4E0692F02D4B0025114A559F9B6286022
- Expected repak.exe SHA-256: FCD538E5994B9BB833622D425AE346F4E0692F02D4B0025114A559F9B6286022

## Footer and index preflight

- Footer version: 3
- Footer index SHA-1 status: MATCH
- Index offset: 13428379100
- Index size: 5966424
- Stored index SHA-1: 27372249e359120174f79fc56d0ea3719a4dd938
- Computed index SHA-1: 27372249e359120174f79fc56d0ea3719a4dd938

## repak metadata

- PAK version: V3
- Mount point: ../../../
- Encrypted index: false
- Reported compression methods: None
- Required entry listed: True

## Extraction

- Requested entry: FortniteGame/Config/DedicatedServerEngine.ini
- Expected uncompressed size from the earlier UnrealPak listing: 317 bytes
- repak unpack exit code: 0
- Extracted output path (relative): FCB-008-20261228-033616/FortniteGame/Config/DedicatedServerEngine.ini
- Extracted file count: 1
- Extracted file size: 317 bytes
- Extracted file SHA-256: 527EEE35A59F7FCDFFB8BADD27A5CA2CB445346EB3A44E22F863362FDF0E1A2D

## Scope and limitations

- The script verifies the legacy PAK footer and index SHA-1 before extraction.
- It requires repak 0.2.3, PAK V3, mount point ../../../, an unencrypted index, and no reported compression methods.
- It uses repak unpack with one exact --include path and a new, non-existing output directory.
- It refuses to overwrite an existing FCB-008 output directory and checks that exactly one file was extracted.
- The original PAK is opened by readers only; the script does not patch or rewrite the client.
- The extracted game configuration file is local research material. Upload only this Markdown report, not the extracted INI.
- The footer SHA-1 validates the PAK index only. It does not validate every PAK payload.