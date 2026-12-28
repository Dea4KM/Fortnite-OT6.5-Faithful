# Fortnite PAK Configuration and Descriptor Extraction â€” FCB-009

- Timestamp (local, ISO 8601): 2026-12-28T04:19:41.2339243+02:00
- Status: SUCCESS
- Target: main Fortnite UE 4.12.0 / CL 2870186 PAK only.
- PAK filename: FortniteGame-WindowsClient.pak
- PAK size: 13434345568 bytes
- repak: repak_cli 0.2.3
- repak.exe SHA-256: FCD538E5994B9BB833622D425AE346F4E0692F02D4B0025114A559F9B6286022

## Footer and index verification

- Footer version: 3
- Footer index SHA-1: 27372249e359120174f79fc56d0ea3719a4dd938
- Computed index SHA-1: 27372249e359120174f79fc56d0ea3719a4dd938
- Footer/index result: MATCH
- Index offset: 13428379100
- Index size: 5966424

## PAK metadata

- PAK version: V3
- Mount point: ../../../
- Encrypted index: false
- Reported compression methods: None
- repak list exit code: 0

## Extracted files

- repak unpack exit code: 0
- Extracted file count: 7
- Output directory (relative): FCB-009-20261228-041941
- Expected: Engine/Config/BaseEngine.ini | 189789 bytes
- Expected: FortniteGame/Config/DefaultEngine.ini | 61636 bytes
- Expected: FortniteGame/Config/DefaultGame.ini | 39644 bytes
- Expected: FortniteGame/FortniteGame.uproject | 3041 bytes
- Expected: FortniteGame/Plugins/OnlineGameplayFramework/OnlineGameplayFramework.uplugin | 512 bytes
- Expected: FortniteGame/Plugins/Social/Social.uplugin | 440 bytes
- Expected: FortniteGame/Content/Maps/FortniteEmptyDedicated.umap | 5938 bytes
- Extracted: Engine/Config/BaseEngine.ini | 189789 bytes | SHA-256: 8EDBD741D76296E5E83574EB35C4B2F2466941E4AEED2C8515E792436381F205
- Extracted: FortniteGame/Config/DefaultEngine.ini | 61636 bytes | SHA-256: F2345F536903BB8CB0D8400B66589427F9534D5D15740C3F7BABED69DB012D40
- Extracted: FortniteGame/Config/DefaultGame.ini | 39644 bytes | SHA-256: 47D36F34B513F12F328D8CF575506DB4C394D3B4F793D92A39B7176C7453DAC8
- Extracted: FortniteGame/FortniteGame.uproject | 3041 bytes | SHA-256: 50A9831D76E0D2792FA3FBBE378098DBCF9780DCD4AF38FB78CA221D82B3A067
- Extracted: FortniteGame/Plugins/OnlineGameplayFramework/OnlineGameplayFramework.uplugin | 512 bytes | SHA-256: D895771894CBABE1BCEB6650BAA31F69B49EE628F61D2B94C4340B39895C6E29
- Extracted: FortniteGame/Plugins/Social/Social.uplugin | 440 bytes | SHA-256: B769DB52A53C00D30839254B0E26736E5AD6F76BCE415BF82CB975156A621B22
- Extracted: FortniteGame/Content/Maps/FortniteEmptyDedicated.umap | 5938 bytes | SHA-256: E44358F91CDDFDF883C2686FB6B55A97BA417549089349653E3AE3B40D1939C0

## Scope and limitations

- Only the seven explicitly listed paths are included; the output is checked to contain exactly seven files.
- Expected sizes are cross-checked against the earlier UnrealPak listing.
- The original PAK is opened read-only; no client files are patched or rewritten.
- The .umap is extracted as a binary asset for local inspection only; it is not uploaded.
- Upload only this Markdown report. Do not upload extracted INI, JSON descriptors, map assets, PAKs, or other game payload.
- Footer/index SHA-1 validates the PAK index only. The recorded SHA-256 values identify the extracted files but are not independent reference hashes.