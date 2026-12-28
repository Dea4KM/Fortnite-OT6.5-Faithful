# FCB-010 Configuration and Module Triage

- Timestamp (local, ISO 8601): 2026-12-28T04:32:18.6081804+02:00
- PowerShell: 5.1.26100.10248
- Scope: three JSON descriptors and three INI files from the verified FCB-009 workbench.
- Mode: read-only inspection; no game files are modified.
- Match limit: 500 configuration lines across all INI files.

## Input file identity

- FortniteGame/FortniteGame.uproject | 3041 bytes | SHA-256 `50A9831D76E0D2792FA3FBBE378098DBCF9780DCD4AF38FB78CA221D82B3A067`
- FortniteGame/Plugins/OnlineGameplayFramework/OnlineGameplayFramework.uplugin | 512 bytes | SHA-256 `D895771894CBABE1BCEB6650BAA31F69B49EE628F61D2B94C4340B39895C6E29`
- FortniteGame/Plugins/Social/Social.uplugin | 440 bytes | SHA-256 `B769DB52A53C00D30839254B0E26736E5AD6F76BCE415BF82CB975156A621B22`
- Engine/Config/BaseEngine.ini | 189789 bytes | SHA-256 `8EDBD741D76296E5E83574EB35C4B2F2466941E4AEED2C8515E792436381F205`
- FortniteGame/Config/DefaultEngine.ini | 61636 bytes | SHA-256 `F2345F536903BB8CB0D8400B66589427F9534D5D15740C3F7BABED69DB012D40`
- FortniteGame/Config/DefaultGame.ini | 39644 bytes | SHA-256 `47D36F34B513F12F328D8CF575506DB4C394D3B4F793D92A39B7176C7453DAC8`

## Descriptor: FortniteGame/FortniteGame.uproject

```json
{
    "FileVersion":  3,
    "EngineVersion":  "1595950",
    "PackageFileUE4Version":  "226",
    "PackageFileLicenseeUE4Version":  "0",
    "Modules":  [
                    {
                        "Name":  "GameplayTagsEditor",
                        "Type":  "Editor",
                        "LoadingPhase":  "PreDefault"
                    },
                    {
                        "Name":  "FortniteGame",
                        "Type":  "Runtime",
                        "LoadingPhase":  "Default"
                    },
                    {
                        "Name":  "FortniteGameplayDebugger",
                        "Type":  "Developer",
                        "LoadingPhase":  "Default"
                    },
                    {
                        "Name":  "FortniteLoadingScreen",
                        "Type":  "Runtime",
                        "LoadingPhase":  "PreLoadingScreen"
                    },
                    {
                        "Name":  "FortniteEditor",
                        "Type":  "Developer",
                        "LoadingPhase":  "Default"
                    },
                    {
                        "Name":  "FortniteServer",
                        "Type":  "ServerOnly",
                        "LoadingPhase":  "Default"
                    }
                ],
    "Plugins":  [
                    {
                        "Name":  "AndroidMedia",
                        "Enabled":  false
                    },
                    {
                        "Name":  "AndroidDeviceProfileSelector",
                        "Enabled":  false
                    },
                    {
                        "Name":  "AndroidMoviePlayer",
                        "Enabled":  false
                    },
                    {
                        "Name":  "ArchVisCharacter",
                        "Enabled":  false
                    },
                    {
                        "Name":  "BlankPlugin",
                        "Enabled":  false
                    },
                    {
                        "Name":  "CableComponent",
                        "Enabled":  false
                    },
                    {
                        "Name":  "CharacterAI",
                        "Enabled":  false
                    },
                    {
                        "Name":  "CodeLiteSourceCodeAccess",
                        "Enabled":  false
                    },
                    {
                        "Name":  "CustomMeshComponent",
                        "Enabled":  false
                    },
                    {
                        "Name":  "EpicSurvey",
                        "Enabled":  false
                    },
                    {
                        "Name":  "ExampleDeviceProfileSelector",
                        "Enabled":  false
                    },
                    {
                        "Name":  "IOSDeviceProfileSelector",
                        "Enabled":  false
                    },
                    {
                        "Name":  "KDevelopSourceCodeAccess",
                        "Enabled":  false
                    },
                    {
                        "Name":  "LeapMotionController",
                        "Enabled":  false
                    },
                    {
                        "Name":  "MacGraphicsSwitching",
                        "Enabled":  false
                    },
                    {
                        "Name":  "MessagingDebugger",
                        "Enabled":  false
                    },
                    {
                        "Name":  "NullSourceCodeAccess",
                        "Enabled":  false
                    },
                    {
                        "Name":  "OculusRift",
                        "Enabled":  false
                    },
                    {
                        "Name":  "OculusInput",
                        "Enabled":  false
                    },
                    {
                        "Name":  "Paper2D",
                        "Enabled":  false
                    },
                    {
                        "Name":  "PluginBrowser",
                        "Enabled":  false
                    },
                    {
                        "Name":  "PluginsEditor",
                        "Enabled":  false
                    },
                    {
                        "Name":  "ProceduralMeshComponent",
                        "Enabled":  false
                    },
                    {
                        "Name":  "PS4MoviePlayer",
                        "Enabled":  false
                    },
                    {
                        "Name":  "ScriptGeneratorPlugin",
                        "Enabled":  false
                    },
                    {
                        "Name":  "ScriptPlugin",
                        "Enabled":  false
                    },
                    {
                        "Name":  "SlateRemote",
                        "Enabled":  false
                    },
                    {
                        "Name":  "SpeedTreeImporter",
                        "Enabled":  false
                    },
                    {
                        "Name":  "SteamVR",
                        "Enabled":  false
                    },
                    {
                        "Name":  "SubversionSourceControl",
                        "Enabled":  false
                    },
                    {
                        "Name":  "UObjectPlugin",
                        "Enabled":  false
                    },
                    {
                        "Name":  "WinDualShock",
                        "Enabled":  false
                    },
                    {
                        "Name":  "XBoxOneMoviePlayer",
                        "Enabled":  false
                    },
                    {
                        "Name":  "Social",
                        "Enabled":  true
                    }
                ]
}
```

## Descriptor: FortniteGame/Plugins/OnlineGameplayFramework/OnlineGameplayFramework.uplugin

```json
{
    "FileVersion":  3,
    "FriendlyName":  "OGS Common Plugin",
    "Version":  1,
    "VersionName":  "1.0",
    "EngineVersion":  "4.2.0",
    "Description":  "Shared code for interacting with online gameplay services.",
    "Category":  "Epic Internal.OGS",
    "CreatedBy":  "Epic Games, Inc.",
    "CreatedByURL":  "http://epicgames.com",
    "EnabledByDefault":  true,
    "Modules":  [
                    {
                        "Name":  "ExcelBridgeEditor",
                        "Type":  "Editor"
                    },
                    {
                        "Name":  "LootTables",
                        "Type":  "Editor"
                    }
                ]
}
```

## Descriptor: FortniteGame/Plugins/Social/Social.uplugin

```json
{
    "FileVersion":  3,
    "FriendlyName":  "Social Plugin",
    "Version":  1,
    "VersionName":  "1.0",
    "EngineVersion":  "4.9.0",
    "Description":  "Social Module for Friends, Chat, Parties and Game Invites.",
    "Category":  "Epic Internal.OGS",
    "CreatedBy":  "Epic Games, Inc.",
    "CreatedByURL":  "http://epicgames.com",
    "EnabledByDefault":  true,
    "Modules":  [
                    {
                        "Name":  "Social",
                        "Type":  "Runtime"
                    }
                ]
}
```

## INI candidates: Engine/Config/BaseEngine.ini

Relevant section headers:
- [/Script/EngineSettings.GameMapsSettings]
- [URL]
- [HTTP]
- [/Script/Engine.GameEngine]
- [/Script/OnlineSubsystemUtils.IpNetDriver]
- [/Script/Engine.DemoNetDriver]
- [OnlineSubsystem]
- [OnlineSubsystemSteam]
- [/Script/OnlineSubsystemSteam.SteamNetDriver]
- [OnlineSubsystemMcp]
- [OnlineSubsystemAmazon]
- [OnlineSubsystemFacebook]
- [OnlineSubsystemFacebook.OnlineIdentityFacebook]
- [OnlineSubsystemFacebook.OnlineFriendsFacebook]
- [OnlineSubsystemNull]
- [/Script/OnlineSubsystemUtils.OnlineBeacon]
- [/Script/OnlineSubsystemUtils.OnlineBeaconHost]
- [/Script/OnlineSubsystemUtils.PartyBeaconHost]
- [/Script/Lobby.LobbyBeaconClient]
- [/Script/HTML5Networking.WebSocketNetDriver]

Matching settings with source line numbers:

- L4 [/Script/EngineSettings.GameMapsSettings] GameInstanceClass=/Script/Engine.GameInstance
- L5 [/Script/EngineSettings.GameMapsSettings] EditorStartupMap=/Engine/Maps/Templates/Template_Default
- L6 [/Script/EngineSettings.GameMapsSettings] GameDefaultMap=/Engine/Maps/Entry
- L7 [/Script/EngineSettings.GameMapsSettings] ServerDefaultMap=/Engine/Maps/Entry
- L8 [/Script/EngineSettings.GameMapsSettings] GlobalDefaultGameMode="/Script/Engine.GameMode"
- L9 [/Script/EngineSettings.GameMapsSettings] LocalMapOptions=
- L12 [URL] Protocol=unreal
- L13 [URL] Name=Player
- L14 [URL] SaveExt=usa
- L15 [URL] Port=7777
- L16 [URL] PeerPort=7778
- L19 [HTTP] HttpTimeout=180
- L20 [HTTP] HttpConnectionTimeout=60
- L21 [HTTP] HttpReceiveTimeout=30
- L22 [HTTP] HttpSendTimeout=30
- L30 [/Script/Engine.Engine] GameViewportClientClassName=/Script/Engine.GameViewportClient
- L171 [/Script/Engine.Engine] bDisablePhysXHardwareSupport=True
- L184 [/Script/Engine.Engine] NetDriverDefinitions=(DefName="GameNetDriver",DriverClassName="/Script/OnlineSubsystemUtils.IpNetDriver",DriverClassNameFallback="/Script/OnlineSubsystemUtils.IpNetDriver")
- L185 [/Script/Engine.Engine] +NetDriverDefinitions=(DefName="DemoNetDriver",DriverClassName="/Script/Engine.DemoNetDriver",DriverClassNameFallback="/Script/Engine.DemoNetDriver")
- L472 [/Script/Engine.Engine] +ActiveClassRedirects=(OldClassName="BTService",NewClassName="/Script/AIModule.BTService")
- L502 [/Script/Engine.Engine] +ActiveClassRedirects=(OldClassName="BTService_BlackboardBase",NewClassName="/Script/AIModule.BTService_BlackboardBase")
- L503 [/Script/Engine.Engine] +ActiveClassRedirects=(OldClassName="BTService_BlueprintBase",NewClassName="/Script/AIModule.BTService_BlueprintBase")
- L504 [/Script/Engine.Engine] +ActiveClassRedirects=(OldClassName="BTService_DefaultFocus",NewClassName="/Script/AIModule.BTService_DefaultFocus")
- L751 [/Script/Engine.Engine] +ActiveClassRedirects=(OldClassName="PaperSpriteSheet",NewClassName="/Script/PaperSpritesheetImporter.PaperSpriteSheet")
- L1213 [/Script/Engine.Engine] +TaggedPropertyRedirects=(ClassName="GameMode",OldPropertyName="GameReplicationInfoClass",NewPropertyName="GameStateClass")
- L1215 [/Script/Engine.Engine] +ActiveClassRedirects=(OldClassName="GameInfo",NewClassName="/Script/Engine.GameMode")
- L1216 [/Script/Engine.Engine] +K2FieldRedirects=(OldFieldName="GameplayStatics.GetGameInfo",NewFieldName="GetGameMode")
- L1217 [/Script/Engine.Engine] +TaggedPropertyRedirects=(ClassName="WorldSettings",OldPropertyName="DefaultGameType",NewPropertyName="DefaultGameMode")
- L1224 [/Script/Engine.Engine] +TaggedPropertyRedirects=(ClassName="GameMode",OldPropertyName="PlayerReplicationInfoClass",NewPropertyName="PlayerStateClass")
- L1226 [/Script/Engine.Engine] +TaggedPropertyRedirects=(ClassName="GameState",OldPropertyName="GameClass",NewPropertyName="GameModeClass")
- L1227 [/Script/Engine.Engine] +TaggedPropertyRedirects=(ClassName="GameReplicationInfo",OldPropertyName="GameClass",NewPropertyName="GameModeClass")
- L1303 [/Script/Engine.Engine] +K2ParamRedirects=(NodeName="/Script/BlueprintGraph.K2Node_FunctionEntry", OldParamName="UserWidget.OnControllerAnalogValueChanged.ControllerEvent", NewParamName="InAnalogInputEvent")
- L1429 [/Script/Engine.GameEngine] MaxDeltaTime=0
- L1430 [/Script/Engine.GameEngine] ServerFlushLogInterval=30
- L1493 [Core.System] ZeroEngineVersionWarning=True
- L1494 [Core.System] UseStrictEngineVersioning=True
- L1496 [Core.System] CanStripEditorOnlyExportsAndImports=True
- L1547 [/Script/OnlineSubsystemUtils.IpNetDriver] AllowPeerConnections=False
- L1548 [/Script/OnlineSubsystemUtils.IpNetDriver] AllowPeerVoice=False
- L1549 [/Script/OnlineSubsystemUtils.IpNetDriver] ConnectionTimeout=60.0
- L1550 [/Script/OnlineSubsystemUtils.IpNetDriver] InitialConnectTimeout=60.0
- L1551 [/Script/OnlineSubsystemUtils.IpNetDriver] KeepAliveTime=0.2
- L1552 [/Script/OnlineSubsystemUtils.IpNetDriver] MaxClientRate=15000
- L1553 [/Script/OnlineSubsystemUtils.IpNetDriver] MaxInternetClientRate=10000
- L1554 [/Script/OnlineSubsystemUtils.IpNetDriver] RelevantTimeout=5.0
- L1555 [/Script/OnlineSubsystemUtils.IpNetDriver] SpawnPrioritySeconds=1.0
- L1556 [/Script/OnlineSubsystemUtils.IpNetDriver] ServerTravelPause=4.0
- L1557 [/Script/OnlineSubsystemUtils.IpNetDriver] NetServerMaxTickRate=30
- L1558 [/Script/OnlineSubsystemUtils.IpNetDriver] NetConnectionClassName="/Script/OnlineSubsystemUtils.IpConnection"
- L1559 [/Script/OnlineSubsystemUtils.IpNetDriver] MaxPortCountToTry=512
- L1562 [/Script/Engine.DemoNetDriver] NetConnectionClassName="/Script/Engine.DemoNetConnection"
- L1563 [/Script/Engine.DemoNetDriver] DemoSpectatorClass=Engine.PlayerController
- L1590 [/Script/UnrealEd.EditorEngine] HeightMapExportClassName="TerrainHeightMapExporterTextT3D"
- L1598 [/Script/UnrealEd.EditorEngine] InEditorGameURLOptions=
- L1735 [Kismet] CompileDisplaysTextBackend=false
- L1736 [Kismet] CompileDisplaysBinaryBackend=false
- L1737 [Kismet] CompileDisplaysAnimBlueprintBackend=false
- L1821 [CustomStats] +GameThread=RedrawViewports
- L1851 [MemReportCommands] +Cmd="Mem FromReport"
- L1893 [OnlineSubsystem] bHasVoiceEnabled=true
- L1895 [OnlineSubsystem] VoiceNotificationDelta=0.33
- L1898 [OnlineSubsystem] MaxLocalTalkers=1
- L1899 [OnlineSubsystem] MaxRemoteTalkers=16
- L1900 [OnlineSubsystem] bUseBuildIdOverride=false
- L1901 [OnlineSubsystem] BuildIdOverride=0
- L1902 [OnlineSubsystem] PartyPendingCreateResponseTimeout=0.0
- L1903 [OnlineSubsystem] PartyPendingJoinResponseTimeout=5.0
- L1904 [OnlineSubsystem] PartyPendingLeaveResponseTimeout=5.0
- L1905 [OnlineSubsystem] PartyPendingKickResponseTimeout=5.0
- L1906 [OnlineSubsystem] PartyPendingJoinRequestTimeout=5.0
- L1909 [OnlineSubsystemSteam] bEnabled=false
- L1910 [OnlineSubsystemSteam] SteamDevAppId=0
- L1911 [OnlineSubsystemSteam] GameServerQueryPort=27015
- L1912 [OnlineSubsystemSteam] bRelaunchInSteam=false
- L1913 [OnlineSubsystemSteam] GameVersion=1.0.0.0
- L1914 [OnlineSubsystemSteam] bVACEnabled=1
- L1915 [OnlineSubsystemSteam] bAllowP2PPacketRelay=true
- L1916 [OnlineSubsystemSteam] P2PConnectionTimeout=90
- L1919 [/Script/OnlineSubsystemSteam.SteamNetDriver] NetConnectionClassName="/Script/OnlineSubsystemSteam.SteamNetConnection"
- L1922 [OnlineSubsystemMcp] bEnabled=false
- L1923 [OnlineSubsystemMcp] bForceEnabledInEditor=false
- L1926 [OnlineSubsystemAmazon] bEnabled=false
- L1929 [OnlineSubsystemFacebook] bEnabled=false
- L1932 [OnlineSubsystemAmazon] bEnabled=false
- L1935 [OnlineSubsystemFacebook.OnlineIdentityFacebook] LoginUrl="https://www.facebook.com/dialog/oauth"
- L1936 [OnlineSubsystemFacebook.OnlineIdentityFacebook] LoginRedirectUrl="https://www.facebook.com/connect/login_success.html"
- L1937 [OnlineSubsystemFacebook.OnlineIdentityFacebook] LoginTimeout=60
- L1940 [OnlineSubsystemFacebook.OnlineFriendsFacebook] FriendsUrl= [REDACTED]
- L1941 [OnlineSubsystemFacebook.OnlineFriendsFacebook] FriendsFields=gender
- L1944 [OnlineSubsystemNull] bEnabled=true
- L1945 [OnlineSubsystemNull] Achievement_0_Id=null-ach-0
- L1946 [OnlineSubsystemNull] Achievement_0_bIsHidden=false
- L1947 [OnlineSubsystemNull] Achievement_0_Title="Achievement 0"
- L1948 [OnlineSubsystemNull] Achievement_0_LockedDesc="Achieve achievement 0"
- L1949 [OnlineSubsystemNull] Achievement_0_UnlockedDesc="Achievement 0 achieved"
- L1951 [OnlineSubsystemNull] Achievement_1_Id=null-ach-1
- L1952 [OnlineSubsystemNull] Achievement_1_bIsHidden=false
- L1953 [OnlineSubsystemNull] Achievement_1_Title="Achievement 1"
- L1954 [OnlineSubsystemNull] Achievement_1_LockedDesc="Achieve achievement 1"
- L1955 [OnlineSubsystemNull] Achievement_1_UnlockedDesc="Achievement 1 achieved"
- L1957 [OnlineSubsystemNull] Achievement_2_Id=null-ach-2
- L1958 [OnlineSubsystemNull] Achievement_2_bIsHidden=false
- L1959 [OnlineSubsystemNull] Achievement_2_Title="Achievement 2"
- L1960 [OnlineSubsystemNull] Achievement_2_LockedDesc="Achieve achievement 2"
- L1961 [OnlineSubsystemNull] Achievement_2_UnlockedDesc="Achievement 2 achieved"
- L1963 [OnlineSubsystemNull] Achievement_3_Id=null-ach-3
- L1964 [OnlineSubsystemNull] Achievement_3_bIsHidden=false
- L1965 [OnlineSubsystemNull] Achievement_3_Title="Achievement 3"
- L1966 [OnlineSubsystemNull] Achievement_3_LockedDesc="Achieve achievement 3"
- L1967 [OnlineSubsystemNull] Achievement_3_UnlockedDesc="Achievement 3 achieved"
- L1969 [OnlineSubsystemNull] Achievement_4_Id=null-ach-4
- L1970 [OnlineSubsystemNull] Achievement_4_bIsHidden=false
- L1971 [OnlineSubsystemNull] Achievement_4_Title="Achievement 4"
- L1972 [OnlineSubsystemNull] Achievement_4_LockedDesc="Achieve achievement 4"
- L1973 [OnlineSubsystemNull] Achievement_4_UnlockedDesc="Achievement 4 achieved"
- L1975 [OnlineSubsystemNull] Achievement_5_Id=null-ach-5
- L1976 [OnlineSubsystemNull] Achievement_5_bIsHidden=false
- L1977 [OnlineSubsystemNull] Achievement_5_Title="Achievement 5"
- L1978 [OnlineSubsystemNull] Achievement_5_LockedDesc="Achieve achievement 5"
- L1979 [OnlineSubsystemNull] Achievement_5_UnlockedDesc="Achievement 5 achieved"
- L1981 [OnlineSubsystemNull] Achievement_6_Id=null-ach-6
- L1982 [OnlineSubsystemNull] Achievement_6_bIsHidden=false
- L1983 [OnlineSubsystemNull] Achievement_6_Title="Achievement 6"
- L1984 [OnlineSubsystemNull] Achievement_6_LockedDesc="Achieve achievement 6"
- L1985 [OnlineSubsystemNull] Achievement_6_UnlockedDesc="Achievement 6 achieved"
- L1987 [OnlineSubsystemNull] Achievement_7_Id=null-ach-7
- L1988 [OnlineSubsystemNull] Achievement_7_bIsHidden=false
- L1989 [OnlineSubsystemNull] Achievement_7_Title="Achievement 7"
- L1990 [OnlineSubsystemNull] Achievement_7_LockedDesc="Achieve achievement 7"
- L1991 [OnlineSubsystemNull] Achievement_7_UnlockedDesc="Achievement 7 achieved"
- L1993 [OnlineSubsystemNull] Achievement_8_Id=null-ach-8
- L1994 [OnlineSubsystemNull] Achievement_8_bIsHidden=false
- L1995 [OnlineSubsystemNull] Achievement_8_Title="Achievement 8"
- L1996 [OnlineSubsystemNull] Achievement_8_LockedDesc="Achieve achievement 8"
- L1997 [OnlineSubsystemNull] Achievement_8_UnlockedDesc="Achievement 8 achieved"
- L1999 [OnlineSubsystemNull] Achievement_9_Id=null-ach-9
- L2000 [OnlineSubsystemNull] Achievement_9_bIsHidden=false
- L2001 [OnlineSubsystemNull] Achievement_9_Title="Achievement 9"
- L2002 [OnlineSubsystemNull] Achievement_9_LockedDesc="Achieve achievement 9"
- L2003 [OnlineSubsystemNull] Achievement_9_UnlockedDesc="Achievement 9 achieved"
- L2006 [/Script/OnlineSubsystemUtils.OnlineBeacon] BeaconConnectionInitialTimeout=5.0
- L2007 [/Script/OnlineSubsystemUtils.OnlineBeacon] BeaconConnectionTimeout=45.0
- L2010 [/Script/OnlineSubsystemUtils.OnlineBeaconHost] ListenPort=15000
- L2013 [/Script/OnlineSubsystemUtils.PartyBeaconHost] SessionTimeoutSecs=10
- L2014 [/Script/OnlineSubsystemUtils.PartyBeaconHost] TravelSessionTimeoutSecs=45
- L2017 [/Script/Lobby.LobbyBeaconClient] BeaconConnectionInitialTimeout=90.0
- L2018 [/Script/Lobby.LobbyBeaconClient] BeaconConnectionTimeout=45.0
- L2021 [StaticMeshLODSettings] LevelArchitecture=(NumLODs=4,LightMapResolution=32,LODPercentTriangles=50,SilhouetteImportance=4,Name=LOCTEXT("LevelArchitectureLOD","Level Architecture"))
- L2079 [InstalledDerivedDataBackendGraph] Local=(Type=FileSystem, ReadOnly=false, Clean=false, Flush=false, PurgeTransient=true, DeleteUnused=true, UnusedFileAge=34, FoldersToClean=-1, Path="%ENGINEVERSIONAGNOSTICUSERDIR%DerivedDataCache")
- L2164 [AutomationTesting] ImportTestPath=../../Content/EditorAutomation/
- L2165 [AutomationTesting] ImportTestPackagePath=/Engine/Content/EditorAutomation
- L2326 [Nadzorca] StartingEnginePort=5000
- L2327 [Nadzorca] StartingBeaconPort=15000
- L2344 [/Script/IOSRuntimeSettings.IOSRuntimeSettings] bEnableGameCenterSupport=False
- L2345 [/Script/IOSRuntimeSettings.IOSRuntimeSettings] bSupportsPortraitOrientation=False
- L2346 [/Script/IOSRuntimeSettings.IOSRuntimeSettings] bSupportsUpsideDownOrientation=False
- L2347 [/Script/IOSRuntimeSettings.IOSRuntimeSettings] bSupportsLandscapeLeftOrientation=True
- L2348 [/Script/IOSRuntimeSettings.IOSRuntimeSettings] bSupportsLandscapeRightOrientation=True
- L2349 [/Script/IOSRuntimeSettings.IOSRuntimeSettings] bSupportsMetal=True
- L2350 [/Script/IOSRuntimeSettings.IOSRuntimeSettings] bSupportsOpenGLES2=True
- L2353 [/Script/IOSRuntimeSettings.IOSRuntimeSettings] bSupportsMetalMRT=False
- L2369 [/Script/IOSRuntimeSettings.IOSRuntimeSettings] VersionInfo=1.0
- L2371 [/Script/IOSRuntimeSettings.IOSRuntimeSettings] MinimumiOSVersion=IOS_61
- L2372 [/Script/IOSRuntimeSettings.IOSRuntimeSettings] bSupportsIPad=True
- L2373 [/Script/IOSRuntimeSettings.IOSRuntimeSettings] bSupportsIPhone=True
- L2381 [/Script/AndroidRuntimeSettings.AndroidRuntimeSettings] bEnableGooglePlaySupport=false
- L2394 [/Script/AndroidRuntimeSettings.AndroidRuntimeSettings] StoreVersion=1
- L2395 [/Script/AndroidRuntimeSettings.AndroidRuntimeSettings] VersionDisplayName=1.0
- L2396 [/Script/AndroidRuntimeSettings.AndroidRuntimeSettings] MinSDKVersion=9
- L2397 [/Script/AndroidRuntimeSettings.AndroidRuntimeSettings] TargetSDKVersion=9
- L2428 [/Script/WindowsTargetPlatform.WindowsTargetSettings] MinimumOSVersion=MSOS_Vista
- L2481 [/Script/HTML5PlatformEditor.HTML5TargetSettings] DeployServerPort=53501
- L2484 [UnrealHeaderTool] GeneratedCodeVersion=V1
- L2487 [/Script/HTML5Networking.WebSocketNetDriver] AllowPeerConnections=False
- L2488 [/Script/HTML5Networking.WebSocketNetDriver] AllowPeerVoice=False
- L2489 [/Script/HTML5Networking.WebSocketNetDriver] ConnectionTimeout=60.0
- L2490 [/Script/HTML5Networking.WebSocketNetDriver] InitialConnectTimeout=120.0
- L2491 [/Script/HTML5Networking.WebSocketNetDriver] AckTimeout=10.0
- L2492 [/Script/HTML5Networking.WebSocketNetDriver] KeepAliveTime=20.2
- L2493 [/Script/HTML5Networking.WebSocketNetDriver] MaxClientRate=15000
- L2494 [/Script/HTML5Networking.WebSocketNetDriver] MaxInternetClientRate=10000
- L2495 [/Script/HTML5Networking.WebSocketNetDriver] RelevantTimeout=5.0
- L2496 [/Script/HTML5Networking.WebSocketNetDriver] SpawnPrioritySeconds=1.0
- L2497 [/Script/HTML5Networking.WebSocketNetDriver] ServerTravelPause=4.0
- L2498 [/Script/HTML5Networking.WebSocketNetDriver] NetServerMaxTickRate=30
- L2499 [/Script/HTML5Networking.WebSocketNetDriver] LanServerMaxTickRate=35
- L2500 [/Script/HTML5Networking.WebSocketNetDriver] WebSocketPort=8889
- L2501 [/Script/HTML5Networking.WebSocketNetDriver] NetConnectionClassName="/Script/HTML5Networking.WebSocketConnection"
- L2502 [/Script/HTML5Networking.WebSocketNetDriver] MaxPortCountToTry=512

## INI candidates: FortniteGame/Config/DefaultEngine.ini

Relevant section headers:
- [/Script/EngineSettings.GameMapsSettings]
- [HTTP]
- [/Script/OnlineSubsystemUtils.PartyBeaconHost]
- [/Script/OnlineSubsystemUtils.OnlineBeaconHost]
- [/Script/FortniteGame.FortPartyBeaconClient]
- [/Script/FortniteGame.FortLobbyBeaconClient]
- [OnlineSubsystem]
- [OnlineSubsystemMcp.McpProfile]
- [/Script/FortniteGame.FortMcpProfileAccount]
- [OnlineSubsystemMcp]
- [OnlineSubsystemMcp.OnlineIdentityMcp]
- [OnlineSubsystemMcp.OnlineSessionMcp]
- [OnlineSubsystemMcp.OnlineGameAccessMcp]
- [OnlineSubsystemMcp.OnlineStoreMcp]
- [OnlineSubsystemMcp.Xmpp]
- [/Script/OnlineSubsystemUtils.IpNetDriver]

Matching settings with source line numbers:

- L2 [/Script/EngineSettings.GameMapsSettings] GameInstanceClass=/Script/FortniteGame.FortGameInstance
- L3 [/Script/EngineSettings.GameMapsSettings] GameDefaultMap=/Game/Maps/FortniteEntry
- L4 [/Script/EngineSettings.GameMapsSettings] ServerDefaultMap=/Game/Maps/FortniteEmptyDedicated
- L5 [/Script/EngineSettings.GameMapsSettings] GlobalDefaultGameMode="/Script/FortniteServer.FortGameModeZone"
- L6 [/Script/EngineSettings.GameMapsSettings] GlobalDefaultServerGameMode="/Script/FortniteGame.FortGameModeEmptyDedicated"
- L7 [/Script/EngineSettings.GameMapsSettings] TransitionMap=/Game/Maps/FortniteTransition
- L8 [/Script/EngineSettings.GameMapsSettings] LocalMapOptions=
- L9 [/Script/EngineSettings.GameMapsSettings] EditorStartupMap=
- L12 [Core.Log] LogHttp=warning
- L14 [Core.Log] LogBeacon=verbose
- L18 [Core.Log] LogOnlineParty=verbose
- L20 [Core.Log] LogParty=verbose
- L24 [Core.System] ZeroEngineVersionWarning=False
- L36 [HTTP] HttpTimeout=120
- L45 [/Script/Engine.Engine] GameViewportClientClassName=/Script/FortniteGame.FortGameViewportClient
- L85 [/Script/Engine.Engine] +EnumRedirects=(EnumName="EFortBangType",OldEnumEntry="EBangType::PartyInvite",NewEnumEntry="EFortBangType::PartyInviteButton")
- L103 [/Script/Engine.Engine] +EnumRedirects=(EnumName="EFortBangType",OldEnumEntry="PartyInvite",NewEnumEntry="EFortBangType::PartyInviteButton")
- L128 [/Script/Engine.Engine] +K2ParamRedirects=(NodeName="/Script/BlueprintGraph.K2Node_CallFunction", OldParamName="FortPartyContext.GetActiveFriendsList.Result", NewParamName="OutActiveFriends")
- L129 [/Script/Engine.Engine] +K2ParamRedirects=(NodeName="/Script/BlueprintGraph.K2Node_CallFunction", OldParamName="FortPartyContext.GetPartyInvites.Result", NewParamName="OutPartyInvites")
- L187 [/Script/Engine.Engine] !NetDriverDefinitions=ClearArray
- L188 [/Script/Engine.Engine] +NetDriverDefinitions=(DefName="GameNetDriver",DriverClassName="/Script/OnlineSubsystemUtils.IpNetDriver",DriverClassNameFallback="/Script/OnlineSubsystemUtils.IpNetDriver")
- L189 [/Script/Engine.Engine] +NetDriverDefinitions=(DefName="BeaconNetDriver",DriverClassName="/Script/OnlineSubsystemUtils.IpNetDriver",DriverClassNameFallback="/Script/OnlineSubsystemUtils.IpNetDriver")
- L192 [/Script/OnlineSubsystemUtils.PartyBeaconHost] TravelSessionTimeoutSecs=90
- L195 [/Script/OnlineSubsystemUtils.OnlineBeaconHost] BeaconConnectionInitialTimeout=48.0
- L196 [/Script/OnlineSubsystemUtils.OnlineBeaconHost] BeaconConnectionTimeout=49.0
- L199 [/Script/FortniteGame.FortPartyBeaconClient] BeaconConnectionInitialTimeout=10.0
- L200 [/Script/FortniteGame.FortPartyBeaconClient] BeaconConnectionTimeout=51.0 // Using slightly different times to make it easier to diagnose from logs
- L201 [/Script/FortniteGame.FortPartyBeaconClient] ReconnectionInitialTimeout=100.0
- L202 [/Script/FortniteGame.FortPartyBeaconClient] ReconnectionTimeout=52.0
- L205 [/Script/FortniteGame.FortLobbyBeaconClient] BeaconConnectionInitialTimeout=50.0
- L206 [/Script/FortniteGame.FortLobbyBeaconClient] BeaconConnectionTimeout=45.0
- L256 [OnlineSubsystem] bHasVoiceEnabled=false
- L257 [OnlineSubsystem] DefaultPlatformService=MCP
- L258 [OnlineSubsystem] PollingIntervalInMs=20
- L259 [OnlineSubsystem] bUseBuildIdOverride=false
- L260 [OnlineSubsystem] BuildIdOverride=0
- L261 [OnlineSubsystem] PartyPendingCreateResponseTimeout=0
- L262 [OnlineSubsystem] PartyPendingJoinResponseTimeout=20
- L263 [OnlineSubsystem] PartyPendingLeaveResponseTimeout=10
- L264 [OnlineSubsystem] PartyPendingKickResponseTimeout=10
- L265 [OnlineSubsystem] PartyPendingJoinRequestTimeout=20
- L268 [OnlineSubsystemMcp.McpProfile] McpClientCommandUrl="/api/game/v2/profile/`accountId/client/`fname?profileId=`profileId"
- L269 [OnlineSubsystemMcp.McpProfile] McpDedicatedServerCommandUrl="/api/game/v2/profile/`accountId/dedicated_server/`fname?profileId=`profileId"
- L270 [OnlineSubsystemMcp.McpProfile] McpCheatCommandUrl="/api/game/v2/profile/`accountId/cheat/`fname?profileId=`profileId"
- L273 [/Script/FortniteGame.FortMcpProfileAccount] ListCatalogEntriesUrl="/api/storefront/v2/catalog"
- L274 [/Script/FortniteGame.FortMcpProfileAccount] GetHomebaseViewUrl="/api/game/v2/homebase/`accountId"
- L275 [/Script/FortniteGame.FortMcpProfileAccount] GetOutpostViewUrl="/api/game/v2/outpost/`accountId"
- L278 [OnlineSubsystemMcp] bEnabled=true
- L279 [OnlineSubsystemMcp] bEnableXmpp=true
- L280 [OnlineSubsystemMcp] bEnableNotificationHandler=true
- L281 [OnlineSubsystemMcp] bEnableNotificationTransportManager=true
- L282 [OnlineSubsystemMcp] bEnableNotificationTransportXmpp=true
- L283 [OnlineSubsystemMcp] bEnableDefaultServiceTracker=true
- L286 [OnlineSubsystemMcp.OnlineIdentityMcp] bShouldReconnectXmpp=true
- L289 [OnlineSubsystemMcp.OnlineSessionMcp] HttpRetryLimit=10
- L290 [OnlineSubsystemMcp.OnlineSessionMcp] +HttpRetryResponseCodes=409
- L293 [OnlineSubsystemMcp.OnlineGameAccessMcp] +HttpRetryResponseCodes=503
- L296 [OnlineSubsystemMcp.OnlineSessionMcp] HttpRetryLimit=4
- L297 [OnlineSubsystemMcp.OnlineSessionMcp] +HttpRetryResponseCodes=503
- L300 [OnlineSubsystemMcp.OnlineStoreMcp] StoreNamespace=fn
- L303 [OnlineSubsystemMcp.Xmpp] bPrivateChatFriendsOnly=true
- L310 [/Script/OnlineSubsystemUtils.IpNetDriver] bNoTimeouts=false
- L311 [/Script/OnlineSubsystemUtils.IpNetDriver] ConnectionTimeout=90.0
- L312 [/Script/OnlineSubsystemUtils.IpNetDriver] InitialConnectTimeout=120.0
- L313 [/Script/OnlineSubsystemUtils.IpNetDriver] MaxClientRate=30000
- L314 [/Script/OnlineSubsystemUtils.IpNetDriver] MaxInternetClientRate=20000
- L315 [/Script/OnlineSubsystemUtils.IpNetDriver] NetServerMaxTickRate=20
- L365 [Analytics] AppVersionET=1.0.0-%VERSION%
- L366 [Analytics] APIServerET="http://et2.epicgames.com/ET2/"
- L370 [AnalyticsDevelopment] AppVersionET=1.0.0-%VERSION%
- L371 [AnalyticsDevelopment] APIServerET="http://et2.epicgames.com/ET2/"
- L375 [AnalyticsDebug] AppVersionET=1.0.0-%VERSION%
- L376 [AnalyticsDebug] APIServerET="http://et2.epicgames.com/ET2/"
- L380 [AnalyticsTest] AppVersionET=1.0.0-%VERSION%
- L381 [AnalyticsTest] APIServerET="http://et2.epicgames.com/ET2/"
- L385 [/Script/Engine.PhysicsSettings] bSimulateSkeletalMeshOnDedicatedServer=false
- L450 [Plugins] -EnabledPlugins="SubversionSourceControl"
- L645 [/Script/Engine.AutomationTestSettings] +ImportExportTestDefinitions=(ImportFilePath=(FilePath="../../../FortniteGame/Content/Developers/QA/AutomationAssets/chamferboxtestsimpleNormalsOff.FBX"),ExportFileExtension=,bSkipExport=False,FactorySettings=)
- L646 [/Script/Engine.AutomationTestSettings] +ImportExportTestDefinitions=(ImportFilePath=(FilePath="../../../FortniteGame/Content/Developers/QA/AutomationAssets/chamferboxtestsimpleNormalsOn.FBX"),ExportFileExtension=,bSkipExport=False,FactorySettings=)
- L647 [/Script/Engine.AutomationTestSettings] +ImportExportTestDefinitions=(ImportFilePath=(FilePath="../../../FortniteGame/Content/Developers/QA/AutomationAssets/Prop_Wood_Crate_01_D.tga"),ExportFileExtension="BMP",bSkipExport=False,FactorySettings=)
- L655 [/Script/Engine.NavigationSystem] +SupportedAgents=(Name="Husk",Color=(B=175,G=64,R=0,A=160),DefaultQueryExtent=(X=278.000000,Y=278.000000,Z=250.000000),NavigationDataClassName=/Script/FortniteGame.FortNavMesh,AgentRadius=34.000000,AgentHeight=110.000000,AgentStepHeight=-1.000000,bCanCrouch=False,bCanJump=False,bCanWalk=False,bCanSwim=False,bCanFly=False)
- L656 [/Script/Engine.NavigationSystem] +SupportedAgents=(Name="Smasher",Color=(B=160,G=0,R=64,A=160),DefaultQueryExtent=(X=278.000000,Y=278.000000,Z=250.000000),NavigationDataClassName=/Script/FortniteGame.FortNavMesh,AgentRadius=70.000000,AgentHeight=180.000000,AgentStepHeight=-1.000000,bCanCrouch=False,bCanJump=False,bCanWalk=False,bCanSwim=False,bCanFly=False)

## INI candidates: FortniteGame/Config/DefaultGame.ini

Relevant section headers:
- [/Script/Engine.GameNetworkManager]
- [/Script/Engine.GameMode]
- [/Script/FortniteGame.FortGameMode]
- [/Script/FortniteServer.FortGameModeZone]
- [/Script/FortniteServer.FortGamePvPBase]
- [/Script/FortniteServer.FortGameModeOutpost]
- [/Script/FortniteGame.FortLobbyBeaconState]
- [/Script/FortniteGame.FortMcpWorlds]
- [/Script/FortniteGame.FortGameInstance]
- [/Script/Engine.GameSession]
- [/Script/FortniteGame.FortParty]
- [CheatScript.PartyDebug]

Matching settings with source line numbers:

- L9 [/Script/Engine.GameNetworkManager] TotalNetBandwidth=200000
- L10 [/Script/Engine.GameNetworkManager] MaxDynamicBandwidth=40000
- L11 [/Script/Engine.GameNetworkManager] MinDynamicBandwidth=20000
- L14 [/Script/Engine.GameMode] +GameModeClassAliases=(ShortName="ded",GameClassName="FortniteGame.FortGameModeEmptyDedicated")
- L15 [/Script/Engine.GameMode] +GameModeClassAliases=(ShortName="zone",GameClassName="FortniteServer.FortGameModeZone")
- L16 [/Script/Engine.GameMode] +GameModeClassAliases=(ShortName="keep",GameClassName="FortniteServer.FortGameModeKeep")
- L17 [/Script/Engine.GameMode] +GameModeClassAliases=(ShortName="manor",GameClassName="FortniteServer.FortGameModeManor")
- L18 [/Script/Engine.GameMode] +GameModeClassAliases=(ShortName="outpost",GameClassName="FortniteServer.FortGameModeOutpost")
- L19 [/Script/Engine.GameMode] +GameModeClassAliases=(ShortName="pvp_old",GameClassName="/Game/PvP/Base/CombatBowlDummyGame.CombatBowlDummyGame_C")
- L20 [/Script/Engine.GameMode] +GameModeClassAliases=(ShortName="pvp",GameClassName="/Game/PvP/BaseDestructionGame/BaseDestruction_Game.BaseDestruction_Game_C")
- L21 [/Script/Engine.GameMode] +GameModeClassAliases=(ShortName="FrontEnd",GameClassName="FortniteGame.FortGameModeFrontEnd")
- L24 [/Script/FortniteGame.FortGameMode] bKickIdlers=true
- L25 [/Script/FortniteGame.FortGameMode] MaxIdleTime=600.0
- L28 [/Script/FortniteServer.FortGameModeZone] bCriticalMissionEligible=true
- L31 [/Script/FortniteServer.FortGamePvPBase] bCriticalMissionEligible=false
- L34 [/Script/FortniteServer.FortGameModeOutpost] bCriticalMissionEligible=false
- L40 [/Script/FortniteGame.FortLobbyBeaconState] WaitForPlayersTimeRemaining=20.0
- L43 [/Script/FortniteGame.FortMcpWorlds] EnumerateWorldsUrl="/api/matchmaking/session/search"
- L58 [/Script/FortniteGame.FortGameInstance] UIManagerClassPath=/game/UI/Global_Elements/UIManager.UIManager_C
- L90 [/Script/Engine.GameSession] MaxPlayers=4
- L91 [/Script/Engine.GameSession] MaxSpectators=0
- L92 [/Script/Engine.GameSession] bRequiresPushToTalk=true
- L111 [FortniteGame.TakeHomeSurvey] WebURL=www.surveymonkey.com/s/93YGFVZ
- L145 [/Script/FortniteGame.FortParty] DefaultMaxPartySize=5
- L151 [EpicPurchaseFlow] CI="https://launcher-ci.ol.epicgames.net/purchase"
- L152 [EpicPurchaseFlow] GameDev="https://launcher-gamedev.ol.epicgames.net/purchase"
- L153 [EpicPurchaseFlow] Stage="https://launcher-stage.ol.epicgames.net/purchase"
- L154 [EpicPurchaseFlow] Prod="https://launcher-website-prod07.ol.epicgames.com/purchase"
- L160 [CheatScript.MMDebug] +Cmd="displayall fortmatchmakingpolicy currentparams"
- L163 [CheatScript.MMDebug] +Cmd="displayall fortpartybeaconclient connectionstate"
- L164 [CheatScript.MMDebug] +Cmd="displayall netconnection lastreceivetime"
- L167 [CheatScript.PartyDebug] +Cmd="displayclear"
- L168 [CheatScript.PartyDebug] +Cmd="displayall fortparty bLeavingPersistentParty"
- L169 [CheatScript.PartyDebug] +Cmd="displayall fortparty bTutorialCompleted"
- L170 [CheatScript.PartyDebug] +Cmd="displayall fortpartygamestate OwningUserId"
- L171 [CheatScript.PartyDebug] +Cmd="displayall fortpartygamestate bDebugAcceptingMembers"
- L172 [CheatScript.PartyDebug] +Cmd="displayall fortpartygamestate PartyState"
- L173 [CheatScript.PartyDebug] +Cmd="displayall fortpartymemberstate UniqueId"
- L174 [CheatScript.PartyDebug] +Cmd="displayall fortpartymemberstate DisplayName"
- L175 [CheatScript.PartyDebug] +Cmd="displayall fortpartymemberstate MemberState"
- L176 [CheatScript.PartyDebug] +Cmd="displayall fortpartymemberstate HeroType"
- L177 [CheatScript.PartyDebug] +Cmd="displayall fortlobbybeaconplayerstate partyowneruniqueid"
- L178 [CheatScript.PartyDebug] +Cmd="displayall fortplayerstate partyowneruniqueid"
- L184 [CheatScript.QosDebug] +Cmd="displayall qosevaluator qosbeaconclient"
- L188 [CheatScript.LobbyDebug] +Cmd="displayall netconnection lastreceivetime"
- L189 [CheatScript.LobbyDebug] +Cmd="displayall netdriver initialconnecttimeout"
- L190 [CheatScript.LobbyDebug] +Cmd="displayall netdriver connectiontimeout"
- L191 [CheatScript.LobbyDebug] +Cmd="displayall fortlobbybeaconstate players"
- L192 [CheatScript.LobbyDebug] +Cmd="displayall fortlobbybeaconstate bLobbyStarted"
- L193 [CheatScript.LobbyDebug] +Cmd="displayall fortlobbybeaconstate WaitForPlayersTimeRemaining"
- L194 [CheatScript.LobbyDebug] +Cmd="displayall fortlobbybeaconstate matchmakinglevel"
- L195 [CheatScript.LobbyDebug] +Cmd="displayall fortlobbybeaconplayerstate heroid"
- L196 [CheatScript.LobbyDebug] +Cmd="displayall fortlobbybeaconplayerstate herotype"
- L197 [CheatScript.LobbyDebug] +Cmd="displayall fortlobbybeaconplayerstate charactergender"
- L198 [CheatScript.LobbyDebug] +Cmd="displayall fortlobbybeaconplayerstate matchmakinglevel"
- L199 [CheatScript.LobbyDebug] +Cmd="displayall fortlobbybeaconplayerstate LobbyTimeRemaining"
- L200 [CheatScript.LobbyDebug] +Cmd="displayall fortlobbybeaconplayerstate bInLobby"
- L201 [CheatScript.LobbyDebug] +Cmd="displayall fortlobbybeaconplayerstate owner"
- L202 [CheatScript.LobbyDebug] +Cmd="displayall fortlobbybeaconplayerstate partyowneruniqueid"
- L203 [CheatScript.LobbyDebug] +Cmd="displayall fortplayerstate partyowneruniqueid"
- L204 [CheatScript.LobbyDebug] +Cmd="displayall fortpartybeaconclient connectionstate"
- L205 [CheatScript.LobbyDebug] +Cmd="displayall fortlobbybeaconclient connectionstate"
- L267 [CheatScript.GiveNewGadgets] +Cmd="cheat givegadget \"Teleporter\" 1"
- L385 [CheatScript.TestPvP] +Cmd="McpSetAllHeroLevels 20"
- L664 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpSetAllHeroLevels 20"
- L665 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Assault_Auto_T03"
- L666 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Assault_Burst_T03"
- L667 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Assault_SemiAuto_T03"
- L668 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Assault_SingleShot_T03"
- L669 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Melee_Blunt_Hammer_T03"
- L670 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Melee_Edged_Axe_T03"
- L671 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Melee_Edged_Scythe_T03"
- L672 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Melee_Edged_Sword_T03"
- L673 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Melee_Impact_Pickaxe_T03"
- L674 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Pistol_Auto_T03"
- L675 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Pistol_Rapid_T03"
- L676 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Pistol_SemiAuto_T03"
- L677 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Pistol_SixShooter_T03"
- L678 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Rifle_Auto_T03"
- L679 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Rifle_BoltAction_T03"
- L680 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Rifle_Standard_T03"
- L681 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Shotgun_Break_T03"
- L682 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Shotgun_Standard_T03"
- L683 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Shotgun_Tactical_T03"
- L684 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Assault_Auto_T04"
- L685 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Assault_Burst_T04"
- L686 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Assault_SemiAuto_T04"
- L687 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Assault_SingleShot_T04"
- L688 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Melee_Blunt_Hammer_T04"
- L689 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Melee_Edged_Axe_T04"
- L690 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Melee_Edged_Scythe_T04"
- L691 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Melee_Edged_Sword_T04"
- L692 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Pistol_Auto_T04"
- L693 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Pistol_Handcannon_T04"
- L694 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Pistol_Rapid_T04"
- L695 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Pistol_SemiAuto_T04"
- L696 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Pistol_SixShooter_T04"
- L697 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Rifle_Auto_T04"
- L698 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Rifle_BoltAction_T04"
- L699 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Rifle_Standard_T04"
- L700 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Shotgun_Auto_T04"
- L701 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Shotgun_Break_T04"
- L702 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Shotgun_Standard_T04"
- L703 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem Schematic.Shotgun_Tactical_T04"
- L704 [CheatScript.TestActionTeamPlaytest] +Cmd="cheat McpGrantItem WorkerType.BasicWorker"
- L705 [CheatScript.TestActionTeamPlaytest] .Cmd="cheat McpGrantItem WorkerType.BasicWorker"
- L706 [CheatScript.TestActionTeamPlaytest] .Cmd="cheat McpGrantItem WorkerType.BasicWorker"
- L707 [CheatScript.TestActionTeamPlaytest] .Cmd="cheat McpGrantItem WorkerType.BasicWorker"
- L708 [CheatScript.TestActionTeamPlaytest] .Cmd="cheat McpGrantItem WorkerType.BasicWorker"
- L709 [CheatScript.TestActionTeamPlaytest] .Cmd="cheat McpGrantItem WorkerType.BasicWorker"
- L710 [CheatScript.TestActionTeamPlaytest] .Cmd="cheat McpGrantItem WorkerType.BasicWorker"
- L711 [CheatScript.TestActionTeamPlaytest] .Cmd="cheat McpGrantItem WorkerType.BasicWorker"
- L712 [CheatScript.TestActionTeamPlaytest] .Cmd="cheat McpGrantItem WorkerType.BasicWorker"
- L713 [CheatScript.TestActionTeamPlaytest] .Cmd="cheat McpGrantItem WorkerType.BasicWorker"
- L716 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerBasic_T01"
- L717 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerBasic_T02"
- L718 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerBasic_T03"
- L719 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerBasic_T04"
- L720 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerBasic_T05"
- L721 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerDoctor_T01"
- L722 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerDoctor_T02"
- L723 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerDoctor_T03"
- L724 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerDoctor_T04"
- L725 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerDoctor_T05"
- L726 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerEngineer_T01"
- L727 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerEngineer_T02"
- L728 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerEngineer_T03"
- L729 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerEngineer_T04"
- L730 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerEngineer_T05"
- L731 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerExplorer_T01"
- L732 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerExplorer_T02"
- L733 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerExplorer_T03"
- L734 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerExplorer_T04"
- L735 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerExplorer_T05"
- L736 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerGadgeteer_T01"
- L737 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerGadgeteer_T02"
- L738 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerGadgeteer_T03"
- L739 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerGadgeteer_T04"
- L740 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerGadgeteer_T05"
- L741 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerMartialArtist_T01"
- L742 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerMartialArtist_T02"
- L743 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerMartialArtist_T03"
- L744 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerMartialArtist_T04"
- L745 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerMartialArtist_T05"
- L746 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerSoldier_T01"
- L747 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerSoldier_T02"
- L748 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerSoldier_T03"
- L749 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerSoldier_T04"
- L750 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerSoldier_T05"
- L751 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerTrainer_T01"
- L752 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerTrainer_T02"
- L753 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerTrainer_T03"
- L754 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerTrainer_T04"
- L755 [CheatScript.TestAllWorkers] +Cmd="McpGrantItem WorkerType.WorkerTrainer_T05"
- L774 [CheatScript.PlaytestMed1] +Cmd="cheat McpGrantCurrency 200"
- L775 [CheatScript.PlaytestMed1] +Cmd="cheat MCpGrantItem Schematic.Melee_Edged_Sword_T03"
- L776 [CheatScript.PlaytestMed1] +Cmd="cheat MCpGrantItem Schematic.Melee_Edged_Axe_T03"
- L777 [CheatScript.PlaytestMed1] +Cmd="cheat MCpGrantItem Schematic.Melee_Blunt_Hammer_T03"
- L778 [CheatScript.PlaytestMed1] +Cmd="cheat MCpGrantItem Schematic.Shotgun_Break_T03"
- L779 [CheatScript.PlaytestMed1] +Cmd="cheat MCpGrantItem Schematic.Assault_Auto_T03"
- L780 [CheatScript.PlaytestMed1] +Cmd="cheat MCpGrantItem Schematic.Pistol_Rapid_T03"
- L781 [CheatScript.PlaytestMed1] +Cmd="cheat MCpGrantItem Schematic.Shotgun_Tactical_T03"
- L782 [CheatScript.PlaytestMed1] +Cmd="cheat MCpGrantItem Schematic.Rifle_Standard_T03"
- L783 [CheatScript.PlaytestMed1] +Cmd="cheat MCpGrantItem Schematic.Trap_Ceiling_Gas"
- L784 [CheatScript.PlaytestMed1] +Cmd="McpGrantItem WorkerType.WorkerBasic_T01"
- L785 [CheatScript.PlaytestMed1] +Cmd="McpGrantItem WorkerType.WorkerBasic_T02"
- L786 [CheatScript.PlaytestMed1] +Cmd="McpGrantItem WorkerType.WorkerBasic_T03"
- L794 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Assault_Auto_T02"
- L795 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Assault_Auto_T04"
- L796 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Assault_Auto_T06"
- L797 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Assault_Auto_T07"
- L798 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Shotgun_Standard_T02"
- L799 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Shotgun_Standard_T04"
- L800 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Shotgun_Standard_T06"
- L801 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Shotgun_Standard_T07"
- L802 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Rifle_Standard_T02"
- L803 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Rifle_Standard_T04"
- L804 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Rifle_Standard_T06"
- L805 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Rifle_Standard_T07"
- L806 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Pistol_SemiAuto_T02"
- L807 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Pistol_SemiAuto_T04"
- L808 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Pistol_SemiAuto_T06"
- L809 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Pistol_SemiAuto_T07"
- L810 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Melee_Edged_Sword_T02"
- L811 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Melee_Edged_Sword_T04"
- L812 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Melee_Edged_Sword_T06"
- L813 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Melee_Edged_Sword_T07"
- L814 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Melee_Blunt_Hammer_T02"
- L815 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Melee_Blunt_Hammer_T04"
- L816 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Melee_Blunt_Hammer_T06"
- L817 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Melee_Blunt_Hammer_T07"
- L818 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Melee_Edged_Axe_T02"
- L819 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Melee_Edged_Axe_T04"
- L820 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Melee_Edged_Axe_T06"
- L821 [CheatScript.TestPvPSchematics] +Cmd="cheat McpGrantItem Schematic.Melee_Edged_Axe_T07"
- L850 [CheatScript.PerfMemStop] +Cmd="memreport -full"
- L863 [CheatScript.PerfMemStopLeader] +Cmd="cheat memreport -full"
- L864 [CheatScript.PerfMemStopLeader] +Cmd="memreport -full"

## Match counts

- Engine/Config/BaseEngine.ini: 189 matching line(s)
- FortniteGame/Config/DefaultEngine.ini: 82 matching line(s)
- FortniteGame/Config/DefaultGame.ini: 198 matching line(s)

## Interpretation limits

- This is a keyword/section triage report, not a complete semantic interpretation of every setting.
- Absence of a matching line does not prove a feature or module is absent.
- URL values are retained where useful; common credential-like keys and URL query secrets are redacted. Review the report before uploading it.
- The binary dedicated map asset is intentionally excluded.

