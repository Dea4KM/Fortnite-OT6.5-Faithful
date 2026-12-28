# Fortnite PAK Reader Compatibility Test

- Scan timestamp (local, ISO 8601): 2026-12-28T02:52:32.2350164+02:00
- PowerShell version: 5.1.26100.10248
- Operation: read-only PAK footer/index inspection and repak info/list.
- No extraction, rewrite, patch, or content modification was performed.

## 1. Input metadata

- repak executable: repak.exe
- repak size: 4541952 bytes
- repak SHA-256: FCD538E5994B9BB833622D425AE346F4E0692F02D4B0025114A559F9B6286022
- repak version probe exit code: 0
- repak version output: repak_cli 0.2.3
- PAK file: FortniteGame\Content\Paks\FortniteGame-WindowsClient.pak
- PAK size: 13434345568 bytes

## 2. Footer inspection

- Result: Footer inspection error: Cannot convert argument "val2", with value: "13434345568", for "Min" to type "System.Int32": "Cannot convert value "13434345568" to type "System.Int32". Error: "Value was either too large or too small for an Int32.""

## 3. repak info

- Exit code: 0
- Parsed PAK version: V3
- Mount point: ../../../
- Encrypted index: false
- Used compression methods: None
- Reported file entries: 42280

~~~text
mount point: ../../../
version: V3
version major: CompressionEncryption
encrypted index: false
encrytion guid: None
compression: None
path hash seed: None
42280 file entries
~~~

## 4. repak list

- Exit code: 0
- Non-empty listed lines: 42280
- Selected configuration/descriptor paths found: 12
- FortniteGame/Config/DedicatedServerEngine.ini
- FortniteGame/Config/DefaultDeviceProfiles.ini
- FortniteGame/Config/DefaultEngine.ini
- FortniteGame/Config/DefaultGame.ini
- FortniteGame/Config/DefaultGameUserSettings.ini
- FortniteGame/Config/DefaultInput.ini
- FortniteGame/Config/DefaultScalability.ini
- FortniteGame/Config/Fortnite/AssetMigrations.ini
- FortniteGame/Config/LocGatherConfig.ini
- FortniteGame/FortniteGame.uproject
- FortniteGame/Plugins/OnlineGameplayFramework/OnlineGameplayFramework.uplugin
- FortniteGame/Plugins/Social/Social.uplugin

- Full list output: Fortnite-PAK-Reader-Test-20261228-025232-full-list.txt
- Full list size: 3598724 bytes
- Full list SHA-256: 18020EF169558935C40D7F0D1F79B79963A011C18A3C377F12B511EDB43A50AE

## 5. Interpretation limits

- This test reads only the PAK footer and index. No file payload was decompressed or extracted.
- A successful repak info/list result does not prove that every payload can be decompressed.
- The footer SHA-1 check applies to the index bytes only. It is not a full PAK or payload integrity check.
- Used compression methods are reported by the reader; payload extraction is a separate test.
- Absolute local paths were omitted from the report and list output.
