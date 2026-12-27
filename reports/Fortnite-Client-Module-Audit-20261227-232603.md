# Fortnite Client Module and Server-Candidate Audit

- Scan timestamp (local, ISO 8601): 2026-12-27T23:26:03.4241265+02:00
- PowerShell version: 5.1.26100.10248
- Client root label: Fortnite (2252016-3240987)
- Scope: recursive file metadata inventory of the supplied client root; original files are opened read-only.
- No file contents are extracted except small Unreal module/target/project/plugin descriptor text listed below.
- No files are hashed, patched, deleted, launched, or sent over the network.

## 1. Scan totals

- Files enumerated: **1484**
- Enumeration errors/warnings: **0**

## 2. File counts by relevant extension

| Extension | Count |
|---|---:|
| .dll | 166 |
| .exe | 9 |
| .modules | 0 |
| .target | 0 |
| .uproject | 0 |
| .uplugin | 0 |
| .ini | 4 |

## 3. Native binaries (.exe and .dll)

| Relative path | Type | Bytes | PE architecture | File version | Product version |
|---|---|---:|---|---|---|
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\d3dcompiler_43.dll | .DLL | 2106216 | x86 (0x014C) | 9.29.952.3111 | 9.29.952.3111 |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\d3dcompiler_47.dll | .DLL | 4470976 | x64 (0x8664) | 10.0.10586.15 (th2_release.151119-1817) | 10.0.10586.15 |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\libcef.dll | .DLL | 73048064 | x64 (0x8664) | 3.2623.1395.g3034273 | 3.2623.1395.g3034273 |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\libEGL.dll | .DLL | 87552 | x64 (0x8664) | 2.1.0.83aec70b3d94 | 2.1.0.83aec70b3d94 |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\libGLESv2.dll | .DLL | 2653696 | x64 (0x8664) | 2.1.0.83aec70b3d94 | 2.1.0.83aec70b3d94 |
| .lysEB\Install\Engine\Binaries\ThirdParty\Ogg\Win64\VS2015\libogg_64.dll | .DLL | 49152 | x64 (0x8664) |  |  |
| .lysEB\Install\Engine\Binaries\ThirdParty\PhysX\APEX-1.3\Win64\VS2015\APEX_ClothingPROFILE_x64.dll | .DLL | 1442304 | x64 (0x8664) |  |  |
| .lysEB\Install\Engine\Binaries\ThirdParty\PhysX\APEX-1.3\Win64\VS2015\APEX_DestructiblePROFILE_x64.dll | .DLL | 1838080 | x64 (0x8664) |  |  |
| .lysEB\Install\Engine\Binaries\ThirdParty\PhysX\APEX-1.3\Win64\VS2015\APEX_LegacyPROFILE_x64.dll | .DLL | 2973696 | x64 (0x8664) |  |  |
| .lysEB\Install\Engine\Binaries\ThirdParty\PhysX\APEX-1.3\Win64\VS2015\ApexFrameworkPROFILE_x64.dll | .DLL | 1219584 | x64 (0x8664) |  |  |
| .lysEB\Install\Engine\Binaries\ThirdParty\PhysX\PhysX-3.3\Win64\VS2015\glut32.dll | .DLL | 273920 | x64 (0x8664) |  |  |
| .lysEB\Install\Engine\Binaries\ThirdParty\PhysX\PhysX-3.3\Win64\VS2015\nvToolsExt64_1.dll | .DLL | 42496 | x64 (0x8664) |  |  |
| .lysEB\Install\Engine\Binaries\ThirdParty\PhysX\PhysX-3.3\Win64\VS2015\PhysX3CommonPROFILE_x64.dll | .DLL | 1540096 | x64 (0x8664) |  |  |
| .lysEB\Install\Engine\Binaries\ThirdParty\PhysX\PhysX-3.3\Win64\VS2015\PhysX3CookingPROFILE_x64.dll | .DLL | 170496 | x64 (0x8664) |  |  |
| .lysEB\Install\Engine\Binaries\ThirdParty\PhysX\PhysX-3.3\Win64\VS2015\PhysX3PROFILE_x64.dll | .DLL | 2765312 | x64 (0x8664) |  |  |
| .lysEB\Install\Engine\Binaries\ThirdParty\Vorbis\Win64\VS2015\libvorbis_64.dll | .DLL | 1714176 | x64 (0x8664) |  |  |
| .lysEB\Install\Engine\Binaries\ThirdParty\Vorbis\Win64\VS2015\libvorbisfile_64.dll | .DLL | 37888 | x64 (0x8664) |  |  |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-core-console-l1-1-0.dll | .DLL | 19136 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-core-datetime-l1-1-0.dll | .DLL | 18624 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-core-debug-l1-1-0.dll | .DLL | 18624 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-core-errorhandling-l1-1-0.dll | .DLL | 18624 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-core-file-l1-1-0.dll | .DLL | 22208 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-core-file-l1-2-0.dll | .DLL | 18624 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-core-file-l2-1-0.dll | .DLL | 18624 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-core-handle-l1-1-0.dll | .DLL | 18624 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-core-heap-l1-1-0.dll | .DLL | 19136 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-core-interlocked-l1-1-0.dll | .DLL | 18624 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-core-libraryloader-l1-1-0.dll | .DLL | 19136 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-core-localization-l1-2-0.dll | .DLL | 21184 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-core-memory-l1-1-0.dll | .DLL | 19136 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-core-namedpipe-l1-1-0.dll | .DLL | 18624 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-core-processenvironment-l1-1-0.dll | .DLL | 19648 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-core-processthreads-l1-1-0.dll | .DLL | 20672 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-core-processthreads-l1-1-1.dll | .DLL | 19136 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-core-profile-l1-1-0.dll | .DLL | 18112 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-core-rtlsupport-l1-1-0.dll | .DLL | 19136 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-core-string-l1-1-0.dll | .DLL | 18624 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-core-synch-l1-1-0.dll | .DLL | 20672 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-core-synch-l1-2-0.dll | .DLL | 19136 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-core-sysinfo-l1-1-0.dll | .DLL | 19648 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-core-timezone-l1-1-0.dll | .DLL | 18624 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-core-util-l1-1-0.dll | .DLL | 18624 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-crt-conio-l1-1-0.dll | .DLL | 19648 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-crt-convert-l1-1-0.dll | .DLL | 22720 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-crt-environment-l1-1-0.dll | .DLL | 19136 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-crt-filesystem-l1-1-0.dll | .DLL | 20672 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-crt-heap-l1-1-0.dll | .DLL | 19648 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-crt-locale-l1-1-0.dll | .DLL | 19136 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-crt-math-l1-1-0.dll | .DLL | 27840 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-crt-multibyte-l1-1-0.dll | .DLL | 26816 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-crt-private-l1-1-0.dll | .DLL | 70848 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-crt-process-l1-1-0.dll | .DLL | 19648 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-crt-runtime-l1-1-0.dll | .DLL | 23232 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-crt-stdio-l1-1-0.dll | .DLL | 24768 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-crt-string-l1-1-0.dll | .DLL | 24768 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-crt-time-l1-1-0.dll | .DLL | 21184 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-crt-utility-l1-1-0.dll | .DLL | 19136 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\concrt140.dll | .DLL | 334656 | x64 (0x8664) | 14.00.23918.0 built by: VCTOOLSREL | 14.00.23918.0 |
| .lysEB\Install\Engine\Binaries\Win64\CrashReportClient.exe | .EXE | 15962624 | x64 (0x8664) |  |  |
| .lysEB\Install\Engine\Binaries\Win64\msvcp140.dll | .DLL | 639808 | x64 (0x8664) | 14.00.23918.0 built by: VCTOOLSREL | 14.00.23918.0 |
| .lysEB\Install\Engine\Binaries\Win64\ucrtbase.dll | .DLL | 982720 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\Engine\Binaries\Win64\UnrealCEFSubProcess.exe | .EXE | 9852928 | x64 (0x8664) |  |  |
| .lysEB\Install\Engine\Binaries\Win64\vccorlib140.dll | .DLL | 394568 | x64 (0x8664) | 14.00.23918.0 built by: VCTOOLSREL | 14.00.23918.0 |
| .lysEB\Install\Engine\Binaries\Win64\vcruntime140.dll | .DLL | 89416 | x64 (0x8664) | 14.00.23918.0 built by: VCTOOLSREL | 14.00.23918.0 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-core-console-l1-1-0.dll | .DLL | 19136 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-core-datetime-l1-1-0.dll | .DLL | 18624 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-core-debug-l1-1-0.dll | .DLL | 18624 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-core-errorhandling-l1-1-0.dll | .DLL | 18624 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-core-file-l1-1-0.dll | .DLL | 22208 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-core-file-l1-2-0.dll | .DLL | 18624 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-core-file-l2-1-0.dll | .DLL | 18624 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-core-handle-l1-1-0.dll | .DLL | 18624 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-core-heap-l1-1-0.dll | .DLL | 19136 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-core-interlocked-l1-1-0.dll | .DLL | 18624 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-core-libraryloader-l1-1-0.dll | .DLL | 19136 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-core-localization-l1-2-0.dll | .DLL | 21184 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-core-memory-l1-1-0.dll | .DLL | 19136 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-core-namedpipe-l1-1-0.dll | .DLL | 18624 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-core-processenvironment-l1-1-0.dll | .DLL | 19648 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-core-processthreads-l1-1-0.dll | .DLL | 20672 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-core-processthreads-l1-1-1.dll | .DLL | 19136 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-core-profile-l1-1-0.dll | .DLL | 18112 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-core-rtlsupport-l1-1-0.dll | .DLL | 19136 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-core-string-l1-1-0.dll | .DLL | 18624 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-core-synch-l1-1-0.dll | .DLL | 20672 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-core-synch-l1-2-0.dll | .DLL | 19136 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-core-sysinfo-l1-1-0.dll | .DLL | 19648 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-core-timezone-l1-1-0.dll | .DLL | 18624 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-core-util-l1-1-0.dll | .DLL | 18624 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-crt-conio-l1-1-0.dll | .DLL | 19648 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-crt-convert-l1-1-0.dll | .DLL | 22720 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-crt-environment-l1-1-0.dll | .DLL | 19136 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-crt-filesystem-l1-1-0.dll | .DLL | 20672 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-crt-heap-l1-1-0.dll | .DLL | 19648 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-crt-locale-l1-1-0.dll | .DLL | 19136 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-crt-math-l1-1-0.dll | .DLL | 27840 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-crt-multibyte-l1-1-0.dll | .DLL | 26816 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-crt-private-l1-1-0.dll | .DLL | 70848 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-crt-process-l1-1-0.dll | .DLL | 19648 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-crt-runtime-l1-1-0.dll | .DLL | 23232 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-crt-stdio-l1-1-0.dll | .DLL | 24768 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-crt-string-l1-1-0.dll | .DLL | 24768 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-crt-time-l1-1-0.dll | .DLL | 21184 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-crt-utility-l1-1-0.dll | .DLL | 19136 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\concrt140.dll | .DLL | 334656 | x64 (0x8664) | 14.00.23918.0 built by: VCTOOLSREL | 14.00.23918.0 |
| .lysEB\Install\FortniteGame\Binaries\Win64\FortniteClient-Win64-Shipping.exe | .EXE | 70151104 | x64 (0x8664) |  |  |
| .lysEB\Install\FortniteGame\Binaries\Win64\FortniteLauncher.exe | .EXE | 147968 | x86 (0x014C) | 1.0.0.0 | 1.0.0.0 |
| .lysEB\Install\FortniteGame\Binaries\Win64\msvcp140.dll | .DLL | 639808 | x64 (0x8664) | 14.00.23918.0 built by: VCTOOLSREL | 14.00.23918.0 |
| .lysEB\Install\FortniteGame\Binaries\Win64\ucrtbase.dll | .DLL | 982720 | x64 (0x8664) | 10.0.10240.16384 (th1.150709-1700) | 10.0.10240.16384 |
| .lysEB\Install\FortniteGame\Binaries\Win64\vccorlib140.dll | .DLL | 394568 | x64 (0x8664) | 14.00.23918.0 built by: VCTOOLSREL | 14.00.23918.0 |
| .lysEB\Install\FortniteGame\Binaries\Win64\vcruntime140.dll | .DLL | 89416 | x64 (0x8664) | 14.00.23918.0 built by: VCTOOLSREL | 14.00.23918.0 |
| Engine\Binaries\ThirdParty\CEF3\Win32\d3dcompiler_43.dll | .DLL | 2106216 | x86 (0x014C) | 9.29.952.3111 | 9.29.952.3111 |
| Engine\Binaries\ThirdParty\CEF3\Win32\d3dcompiler_47.dll | .DLL | 3466856 | x86 (0x014C) | 6.3.9600.16384 (winblue_rtm.130821-1623) | 6.3.9600.16384 |
| Engine\Binaries\ThirdParty\CEF3\Win32\ffmpegsumo.dll | .DLL | 961536 | x86 (0x014C) | 43.0.2357.130 | 43.0.2357.130 |
| Engine\Binaries\ThirdParty\CEF3\Win32\libcef.dll | .DLL | 45054976 | x86 (0x014C) | 3.2357.1291.g47e6d4b | 3.2357.1291.g47e6d4b |
| Engine\Binaries\ThirdParty\CEF3\Win32\libEGL.dll | .DLL | 74752 | x86 (0x014C) | 2.1.99f075dade7c | 2.1.99f075dade7c |
| Engine\Binaries\ThirdParty\CEF3\Win32\libGLESv2.dll | .DLL | 1643008 | x86 (0x014C) | 2.1.99f075dade7c | 2.1.99f075dade7c |
| Engine\Binaries\ThirdParty\CEF3\Win32\wow_helper.exe | .EXE | 67072 | x64 (0x8664) |  |  |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2012\icudt53.dll | .DLL | 1024 | x86 (0x014C) |  |  |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2012\icudtd53.dll | .DLL | 3072 | x86 (0x014C) |  |  |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2012\icuin53.dll | .DLL | 1839616 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2012\icuind53.dll | .DLL | 2580480 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2012\icuio53.dll | .DLL | 53248 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2012\icuiod53.dll | .DLL | 95232 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2012\icule53.dll | .DLL | 260608 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2012\iculed53.dll | .DLL | 397312 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2012\iculx53.dll | .DLL | 49664 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2012\iculxd53.dll | .DLL | 95232 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2012\icutu53.dll | .DLL | 209408 | x86 (0x014C) |  |  |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2012\icutud53.dll | .DLL | 358912 | x86 (0x014C) |  |  |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2012\icuuc53.dll | .DLL | 1359360 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2012\icuucd53.dll | .DLL | 1836544 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2013\icudt53.dll | .DLL | 1024 | x86 (0x014C) |  |  |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2013\icudtd53.dll | .DLL | 2560 | x86 (0x014C) |  |  |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2013\icuin53.dll | .DLL | 1830912 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2013\icuind53.dll | .DLL | 2587136 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2013\icuio53.dll | .DLL | 53248 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2013\icuiod53.dll | .DLL | 95744 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2013\icule53.dll | .DLL | 258560 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2013\iculed53.dll | .DLL | 397312 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2013\iculx53.dll | .DLL | 49664 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2013\iculxd53.dll | .DLL | 95232 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2013\icutu53.dll | .DLL | 207360 | x86 (0x014C) |  |  |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2013\icutud53.dll | .DLL | 355840 | x86 (0x014C) |  |  |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2013\icuuc53.dll | .DLL | 1355264 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2013\icuucd53.dll | .DLL | 1840640 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2015\icudt53.dll | .DLL | 1024 | x86 (0x014C) |  |  |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2015\icudtd53.dll | .DLL | 3072 | x86 (0x014C) |  |  |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2015\icuin53.dll | .DLL | 1833472 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2015\icuind53.dll | .DLL | 2539008 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2015\icuio53.dll | .DLL | 48640 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2015\icuiod53.dll | .DLL | 79360 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2015\icule53.dll | .DLL | 259072 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2015\iculed53.dll | .DLL | 399872 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2015\iculx53.dll | .DLL | 46592 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2015\iculxd53.dll | .DLL | 80896 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2015\icutu53.dll | .DLL | 205312 | x86 (0x014C) |  |  |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2015\icutud53.dll | .DLL | 358400 | x86 (0x014C) |  |  |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2015\icuuc53.dll | .DLL | 1352704 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\ICU\icu4c-53_1\Win32\VS2015\icuucd53.dll | .DLL | 1804800 | x86 (0x014C) | 53, 1, 0, 0 | 53, 1, 0, 0 |
| Engine\Binaries\ThirdParty\Ogg\Win32\VS2013\libogg.dll | .DLL | 18432 | x86 (0x014C) |  |  |
| Engine\Binaries\ThirdParty\PhysX\APEX-1.3\Win32\VS2013\APEX_ClothingPROFILE_x86.dll | .DLL | 1294848 | x86 (0x014C) |  |  |
| Engine\Binaries\ThirdParty\PhysX\APEX-1.3\Win32\VS2013\APEX_DestructiblePROFILE_x86.dll | .DLL | 1728000 | x86 (0x014C) |  |  |
| Engine\Binaries\ThirdParty\PhysX\APEX-1.3\Win32\VS2013\APEX_LegacyPROFILE_x86.dll | .DLL | 2282496 | x86 (0x014C) |  |  |
| Engine\Binaries\ThirdParty\PhysX\APEX-1.3\Win32\VS2013\ApexFrameworkPROFILE_x86.dll | .DLL | 1126912 | x86 (0x014C) |  |  |
| Engine\Binaries\ThirdParty\PhysX\PhysX-3.3\Win32\VS2013\nvToolsExt32_1.dll | .DLL | 43520 | x86 (0x014C) |  |  |
| Engine\Binaries\ThirdParty\PhysX\PhysX-3.3\Win32\VS2013\PhysX3CommonPROFILE_x86.dll | .DLL | 1850880 | x86 (0x014C) |  |  |
| Engine\Binaries\ThirdParty\PhysX\PhysX-3.3\Win32\VS2013\PhysX3CookingPROFILE_x86.dll | .DLL | 155136 | x86 (0x014C) |  |  |
| Engine\Binaries\ThirdParty\PhysX\PhysX-3.3\Win32\VS2013\PhysX3PROFILE_x86.dll | .DLL | 3073024 | x86 (0x014C) |  |  |
| Engine\Binaries\ThirdParty\Vorbis\Win32\VS2013\libvorbis.dll | .DLL | 1631744 | x86 (0x014C) |  |  |
| Engine\Binaries\ThirdParty\Vorbis\Win32\VS2013\libvorbisfile.dll | .DLL | 31744 | x86 (0x014C) |  |  |
| Engine\Binaries\Win32\CrashReportClient.exe | .EXE | 11168768 | x86 (0x014C) |  |  |
| Engine\Binaries\Win32\UnrealCEFSubProcess.exe | .EXE | 7363584 | x86 (0x014C) |  |  |
| FortniteGame\Binaries\Win32\FortniteClient-Win64-Shipping.exe | .EXE | 50140608 | x86 (0x014C) |  |  |
| FortniteGame\Binaries\Win32\FortniteLauncher.exe | .EXE | 147968 | x86 (0x014C) | 1.0.0.0 | 1.0.0.0 |

## 4. Unreal module and target manifests

No .modules or .target files found anywhere under the supplied client root.
## 5. Unreal project and plugin descriptors

No .uproject or .uplugin files found anywhere under the supplied client root.
## 6. Server/dedicated/zone filename candidates

| Relative path | Bytes | Extension |
|---|---:|---|
| .lysEB\Install\Engine\Binaries\Win64\api-ms-win-core-timezone-l1-1-0.dll | 18624 | .dll |
| .lysEB\Install\Engine\Content\Internationalization\icudt53l\metaZones.res | 40048 | .res |
| .lysEB\Install\Engine\Content\Internationalization\icudt53l\timezoneTypes.res | 19504 | .res |
| .lysEB\Install\Engine\Content\Internationalization\icudt53l\windowsZones.res | 20128 | .res |
| .lysEB\Install\FortniteGame\Binaries\Win64\api-ms-win-core-timezone-l1-1-0.dll | 18624 | .dll |
| Engine\Content\Internationalization\icudt53l\zoneinfo64.res | 149844 | .res |
| Engine\Content\Slate\Common\DropZoneIndicator_Above.png | 15666 | .png |
| Engine\Content\Slate\Common\DropZoneIndicator_Below.png | 15470 | .png |
| Engine\Content\Slate\Common\DropZoneIndicator_Onto.png | 15599 | .png |

## 7. Enumeration warnings

No enumeration warnings or errors were reported by PowerShell.

## 8. Limits and interpretation

- A filename match is only a candidate, not proof that the file implements a server.
- Absence of a server-named executable or manifest does not prove that server functionality is impossible or absent under another name.
- This audit inventories native binaries and selected Unreal descriptors; it does not inspect PE imports/exports, embedded strings, PAK contents, runtime logs, or network activity.
- Any files inside a nested install/archive directory are included in this recursive inventory and must be classified by their own metadata before being treated as part of the active client.
- No game files were modified.
