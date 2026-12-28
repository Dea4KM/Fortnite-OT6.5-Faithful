# FCB-012 Complete Main-Root PE Inventory and Identifier Scan

- Timestamp (local, ISO 8601): 2026-12-28T16:54:46.4389463+02:00
- PowerShell: 5.1.26100.10248
- Verified build: UE 4.12.0 / CL 2870186 / ++Fortnite+Release-Live
- Scope: every EXE/DLL and .modules/.target file under the main root, excluding the nested .lysEB installation.
- Includes Engine ThirdParty and nonstandard binary locations.
- Mode: read-only metadata and exact embedded string search. No binary is executed or modified.
- String scan maximum per PE: 96 MiB.

## Scope counts

- All files under supplied root: 1484
- Files excluded from nested .lysEB layer: 224
- Main-root files considered: 1260
- Main-root EXE/DLL files: 64
- Main-root .modules/.target manifests: 0
- Main-root server/game-mode-named files: 0

## Complete main-root PE inventory

- `Engine/Binaries/ThirdParty/CEF3/Win32/d3dcompiler_43.dll` | 2106216 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `2F23182EC6F4889397AC4BF03D62536136C5BDBA825C7D2C4EF08C827F3A8A1C`
- `Engine/Binaries/ThirdParty/CEF3/Win32/d3dcompiler_47.dll` | 3466856 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `EFBDBBCD0D954F8FDC53467DE5D89AD525E4E4A9CFFF8A15D07C6FDB350C407F`
- `Engine/Binaries/ThirdParty/CEF3/Win32/ffmpegsumo.dll` | 961536 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `8341793D3C03D59B0A2E334E7D2757EDC8C8A25B9D831EDB930086E9FC1F39A3`
- `Engine/Binaries/ThirdParty/CEF3/Win32/libcef.dll` | 45054976 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `1CAC35EA746D6E234BDA33E63A758E7B172324C245B3739D2B75F855320DDA78`
- `Engine/Binaries/ThirdParty/CEF3/Win32/libEGL.dll` | 74752 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `21470CE5FDB0E1098F7F63A83922112F5DD88184B121F0FE8954D2E69779BC0C`
- `Engine/Binaries/ThirdParty/CEF3/Win32/libGLESv2.dll` | 1643008 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `F88BC88E5396BA3D64609B21429678DAB841B0C331A82774784BC4D608219F69`
- `Engine/Binaries/ThirdParty/CEF3/Win32/wow_helper.exe` | 67072 bytes | x64 (0x8664) | strings: Scanned | SHA-256 `1F9103AF0BB28F1D15874877E4901602808719A416A5212F7F65666C4567B4D7`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2012/icudt53.dll` | 1024 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `5283C193FE88827DD12FE627813EF356095AF17CC5793114D5386B0F2F978B32`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2012/icudtd53.dll` | 3072 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `EFA6C6D1D4271B2E3859C95EC732064EDD0ECE4B9E2FDC7228911F4665666D2F`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2012/icuin53.dll` | 1839616 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `D0A34C62CB636D5D237E15063878177BC983940CD672079E6E72FF9A79DA0115`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2012/icuind53.dll` | 2580480 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `13A01E8337CD95459A5B55788AE2246479D75033E4B5C62520DCFCEC9C9CFA4E`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2012/icuio53.dll` | 53248 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `2C30A50E68E16E82DF4E167DBDEECC303F5F602BC6513CC4222DCD3B47CD56BF`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2012/icuiod53.dll` | 95232 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `FD5DF729F0B1A742E1D26B77FEACF739235684E749952B4BB15209BAB3C8AD0E`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2012/icule53.dll` | 260608 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `08ADBEF393B590C06F38EDC1DFDB57CD17404A2D9C7C7D811E20442AD0AB8406`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2012/iculed53.dll` | 397312 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `C5CE0C57D56561C2F7C6D4E68F62137469912E3C8F5C349CF39D5E238ABAA464`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2012/iculx53.dll` | 49664 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `87C5A6DE8C2B7C8F0464E004FF8B5FDE47E50AF38E1ADEAFE50D386D41E33A54`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2012/iculxd53.dll` | 95232 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `27205A3301F049D9B047022A5E8ED27FC242A7F305902A4B60017FD1025FC584`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2012/icutu53.dll` | 209408 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `7293A7B27D6978FE42B6BC8C59A72018793E09B63F365B9D2EBAB052394F7C29`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2012/icutud53.dll` | 358912 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `D89701FE30645E0C2D632FAFBC2746AEAB011CFEDA0286BAB4321F7C352F0515`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2012/icuuc53.dll` | 1359360 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `5D58A6FEAB413ABA9D4BF2A0613184069AFB21815AD9EA019D237453421448C8`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2012/icuucd53.dll` | 1836544 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `21A71D57EC077B5AAD74E067DAC64E7783198D27681CF67C60EBDD4A49FE6588`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2013/icudt53.dll` | 1024 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `1102EC1381E84DB5D0322FF002EE156A6E45978AC7445845002C0F4BCA5C101C`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2013/icudtd53.dll` | 2560 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `BD6F598C083518188D212FED86AC58ACFE1278B3E982408260AB2FE3AFB50382`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2013/icuin53.dll` | 1830912 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `FEC243651745CCEBA822B57A484AC42BF6032630774DD2D914C3791A4F52F069`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2013/icuind53.dll` | 2587136 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `51E69C59216D0674FE6E3CCCD5693F5362C807FDF0194FD1F7B077B84840D0B4`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2013/icuio53.dll` | 53248 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `73BB4582A8BC5D61C4CB0C640E6966B2EFE08FFE2F7B330DD1A9075FE7FED7B7`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2013/icuiod53.dll` | 95744 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `5FF8F5EE2B504313C6AED75D366BB0E899C29E1969F79AA3BE350726B82AD6E1`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2013/icule53.dll` | 258560 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `B01FCF1DFDCF5D9CEE2E7B65E338DBE44EF5383BE242E2649722BCA21F18E4C1`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2013/iculed53.dll` | 397312 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `9B5A5FD3942556C193E220B1FE652E09E5E21793C7309E2DEB2C7920F7CECCB5`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2013/iculx53.dll` | 49664 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `54AF1972483DF5A18E101A2DB9C259992C471A338BD7D5ECCF6DC09EF5376C85`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2013/iculxd53.dll` | 95232 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `04E41F03BFA36884DDD35B40040E6AD4B5F855AE851E4AA58C5E0910AC2224AA`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2013/icutu53.dll` | 207360 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `379AA5CD65E87E6AFEEFFA687F59678F788417CF92FF97C95664DEEACA02FAEE`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2013/icutud53.dll` | 355840 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `94658F84D45145E8189CD5236DB916B775D3A23748957CCC68D358A545A87DAE`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2013/icuuc53.dll` | 1355264 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `60B205B54325D4929A38B6A87E1718587E9548B68EC3E07F3964AD3B4DB599C0`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2013/icuucd53.dll` | 1840640 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `929512CB433EA2D31FB512F0C222FC35EC7DCEEFAA372DBD3FC60C57FB02F9D9`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2015/icudt53.dll` | 1024 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `6286A67F8FDB944422A305178EE13EF93D073FBE6836F69A0DBE5BEDE2E436B4`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2015/icudtd53.dll` | 3072 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `56E577DF81D3FFA82B94EBCAEABFAB051DF24D601087B4630E7A62AC63A4220B`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2015/icuin53.dll` | 1833472 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `33E031A77B4D44C0C1AF4D1BA7371BC7B8021F46452D0F63870C8BB72615A975`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2015/icuind53.dll` | 2539008 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `144C94A334B2EDF39E5186FBC0DDD2BC749B8442F06C67008D48FD2DB0CAF29C`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2015/icuio53.dll` | 48640 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `72F9398BB862A18A12BDFF60E6B2B34070288D24ADC70F9FC80E169C3211B7FC`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2015/icuiod53.dll` | 79360 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `B191E499F23A81EC9F01609CD2E5C1E775D2E68126C425D74359B3926E6FD01A`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2015/icule53.dll` | 259072 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `39DFC4BAE41DD894FAF6290C714B456C3824402353D68E35AB1B97F866B8CBD1`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2015/iculed53.dll` | 399872 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `64174A622C9DA7DCB5CC7DF01A29D53847635800F4920C050E488EF5EDCDEF21`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2015/iculx53.dll` | 46592 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `6B45E28DDE4D054944FA02DED1D3172AF176A4437C36B66C7A3F4863CDCF274C`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2015/iculxd53.dll` | 80896 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `4BB9AFA6AA669669C3FA959ADE29137A602DD5139BD8FC50E336ED8EEA8DA8E3`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2015/icutu53.dll` | 205312 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `AFFC8CC16303875280BD76204A31E03298F13131BEB5FD5021082AA05C969627`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2015/icutud53.dll` | 358400 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `08028E11BEF36C619F1D17B21DA38A7795F1F242E063B58189A6AAF4F38834A9`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2015/icuuc53.dll` | 1352704 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `FCBAA3DC1E331CFDBB15DC3BCC60B9DC74F91D53263330F17EE2A0188E7DBB7F`
- `Engine/Binaries/ThirdParty/ICU/icu4c-53_1/Win32/VS2015/icuucd53.dll` | 1804800 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `C51FD1A22DBCB2BCE5D156306456F6EF01EF88C7DF7637FF313C59AEA81B85BF`
- `Engine/Binaries/ThirdParty/Ogg/Win32/VS2013/libogg.dll` | 18432 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `B249CEE026DBE347CA8E2D47CEADE5788587767BA7E348CE951A38E53FBBC314`
- `Engine/Binaries/ThirdParty/PhysX/APEX-1.3/Win32/VS2013/APEX_ClothingPROFILE_x86.dll` | 1294848 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `1579EA00A18D18028812141804C7376561352E25E4432230CD4DDB536A6E322F`
- `Engine/Binaries/ThirdParty/PhysX/APEX-1.3/Win32/VS2013/APEX_DestructiblePROFILE_x86.dll` | 1728000 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `4174B77DEA626E681BAC4A17A854D12F747F684D041A9109584B062C8660BDD0`
- `Engine/Binaries/ThirdParty/PhysX/APEX-1.3/Win32/VS2013/APEX_LegacyPROFILE_x86.dll` | 2282496 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `404092FAFDDC824F6A635E4B9BDDC21D1261A7517DF31E51C76CAAB2E4AFB41D`
- `Engine/Binaries/ThirdParty/PhysX/APEX-1.3/Win32/VS2013/ApexFrameworkPROFILE_x86.dll` | 1126912 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `A34D7F12A8785F27D138B0823B55ADD3B1A201F1C6982CEFBD5FAADF6E38A4CE`
- `Engine/Binaries/ThirdParty/PhysX/PhysX-3.3/Win32/VS2013/nvToolsExt32_1.dll` | 43520 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `E241A277887407DA0E66986DE02807A2753D24E43CAD43197A233DA822A08A8B`
- `Engine/Binaries/ThirdParty/PhysX/PhysX-3.3/Win32/VS2013/PhysX3CommonPROFILE_x86.dll` | 1850880 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `BC6E082871D7604DC19FEB7D79A8FE1638AD48D8C9BDCD07F4CD1F01C545C5EA`
- `Engine/Binaries/ThirdParty/PhysX/PhysX-3.3/Win32/VS2013/PhysX3CookingPROFILE_x86.dll` | 155136 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `F7C7FEA96579DD3F0BFF8CD73DC7A76C7820714998CC502763679FA01D93BAE6`
- `Engine/Binaries/ThirdParty/PhysX/PhysX-3.3/Win32/VS2013/PhysX3PROFILE_x86.dll` | 3073024 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `0F3D3375942C62DEDF3A1B19039FA60733A5D650A1E9F07C7906B688A1058221`
- `Engine/Binaries/ThirdParty/Vorbis/Win32/VS2013/libvorbis.dll` | 1631744 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `48DA7B103110CD1AD6D2A6C24B87B8990F2D761E7F2370FC62B909EA63F8B5B0`
- `Engine/Binaries/ThirdParty/Vorbis/Win32/VS2013/libvorbisfile.dll` | 31744 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `2F062396A74BA609A61A4DAD0DEE3752CCC55AA2BDD4AF916DD310D2D1DAC011`
- `Engine/Binaries/Win32/CrashReportClient.exe` | 11168768 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `B462099873D04B5AB508D706CD2EAC62B8DE218D365727724882D356B2F015B2`
- `Engine/Binaries/Win32/UnrealCEFSubProcess.exe` | 7363584 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `549E382FEB606455B9FDDB372FCB31D7187261AE2714C42A4CA3A0FF97C687ED`
- `FortniteGame/Binaries/Win32/FortniteClient-Win64-Shipping.exe` | 50140608 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `FF41A6CFEB4FD6E72959D9FDF3BA9E031259832432713E12B21CF3F2E4C528A6`
- `FortniteGame/Binaries/Win32/FortniteLauncher.exe` | 147968 bytes | x86 (0x014C) | strings: Scanned | SHA-256 `FBF48599EA966593C68332DCB2782CE7B3B0C988DC642B8C49B174BE4EC0A068`

## Module and target manifests

- No .modules or .target files found in the main root outside .lysEB.

## Fortnite/server-named file candidates

- No main-root file names matched FortniteServer, FortGameMode, or DedicatedServer outside .lysEB.

## Embedded string search results

### Engine/Binaries/Win32/CrashReportClient.exe

- `DedicatedServer` [UTF-16LE]: 1 occurrence(s); byte offsets: 7932478

### Engine/Binaries/Win32/UnrealCEFSubProcess.exe

- `DedicatedServer` [UTF-16LE]: 1 occurrence(s); byte offsets: 6050166

### FortniteGame/Binaries/Win32/FortniteClient-Win64-Shipping.exe

- `FortGameModeEmptyDedicated` [UTF-16LE]: 3 occurrence(s); byte offsets: 38021570, 38031746, 38647622
- `FortGameModeFrontEnd` [UTF-16LE]: 3 occurrence(s); byte offsets: 37699294, 37710106, 38581582
- `DedicatedServer` [ASCII]: 4 occurrence(s); byte offsets: 38082356, 38669488, 43699118, 44081646
- `DedicatedServer` [UTF-16LE]: 20 occurrence(s); byte offsets: 36076006, 38194686, 38367072, 38549808, 39116834
- `OnlineSubsystemMcp` [ASCII]: 1760 occurrence(s); byte offsets: 44508623, 44508775, 44509183, 44509591, 44510063
- `OnlineSubsystemMcp` [UTF-16LE]: 75 occurrence(s); byte offsets: 37311888, 37314384, 37314464, 37314552, 37314624
- `McpDedicatedServerCommandUrl` [UTF-16LE]: 1 occurrence(s); byte offsets: 36076000
- `McpClientCommandUrl` [UTF-16LE]: 1 occurrence(s); byte offsets: 36827872
- `FortMcpProfileAccount` [UTF-16LE]: 3 occurrence(s); byte offsets: 37805250, 37815870, 38002858
- `FortMcpWorlds` [ASCII]: 42 occurrence(s); byte offsets: 37051202, 37051946, 37066058, 37066650, 37067274
- `FortMcpWorlds` [UTF-16LE]: 5 occurrence(s); byte offsets: 36747236, 36748532, 37806022, 38029718, 38039826
- `FortGameInstance` [ASCII]: 16 occurrence(s); byte offsets: 36642883, 36644259, 36652771, 36653403, 36661403
- `FortGameInstance` [UTF-16LE]: 7 occurrence(s); byte offsets: 36689794, 36690106, 36691578, 36692202, 37920426

- Target identifiers found in 3 PE image(s); 64 PE image(s) scanned; 0 skipped.

## Interpretation limits

- This scan covers EXE/DLL files across the entire main root outside `.lysEB`, including Engine ThirdParty and nonstandard locations. It does not scan the nested UE4.14 layer.
- The string pass uses exact case-insensitive ASCII and UTF-16LE matches; it does not disassemble code, resolve Unreal reflection metadata, or prove that a class can load.
- PE files larger than the configured maximum are inventoried and hashed, but their contents are skipped by the string pass; the skipped count and per-file reason are recorded.
- No string hit is not proof of absence. Identifiers may be stripped, encoded, stored in another representation, or implemented outside PE files.
- No binary is executed, patched, or modified. The 13.4 GB PAK is not opened by this script.

