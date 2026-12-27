# Fortnite Client Build-Layer and Content-Container Audit

- Scan timestamp (local, ISO 8601): 2026-12-27T23:35:18.3052470+02:00
- PowerShell version: 5.1.26100.10248
- Client root label: Fortnite (2252016-3240987)
- Scope: recursive discovery of Build.version descriptors, client/launcher executables, PAK/IoStore containers, and INI paths.
- Build.version files are read and SHA-256 hashed. Large game executables and content containers are not hashed or modified.
- No binaries are launched; no external services are contacted.

## 1. Top-level directories

- .lysEB
- Engine
- FortniteGame

## 2. Build.version descriptors

### .lysEB\Install\Engine\Build\Build.version

- Size: 197 bytes
- MajorVersion: 4
- MinorVersion: 14
- PatchVersion: 0
- Changelist: 3240987
- CompatibleChangelist: 0
- IsLicenseeVersion: 0
- BranchName: ++Fortnite+Release-Live
- SHA-256: 1DD23C8B628577012610C5E74E56FDA530C97379DB01D1B2A469597293DC2D1C

### Engine\Build\Build.version

- Size: 154 bytes
- MajorVersion: 4
- MinorVersion: 12
- PatchVersion: 0
- Changelist: 2870186
- IsLicenseeVersion: 0
- BranchName: ++Fortnite+Release-Live
- SHA-256: 3AB3B0FBED28F9E28587605B6DE43DBC8B9D7EE791AFA1A22C6EAB837AB88B3C

## 3. Fortnite client, launcher, server, and UnrealPak executables

| Relative path | Bytes | PE architecture | File version | Product version |
|---|---:|---|---|---|
| .lysEB\Install\FortniteGame\Binaries\Win64\FortniteClient-Win64-Shipping.exe | 70151104 | x64 (0x8664) |  |  |
| .lysEB\Install\FortniteGame\Binaries\Win64\FortniteLauncher.exe | 147968 | x86 (0x014C) | 1.0.0.0 | 1.0.0.0 |
| FortniteGame\Binaries\Win32\FortniteClient-Win64-Shipping.exe | 50140608 | x86 (0x014C) |  |  |
| FortniteGame\Binaries\Win32\FortniteLauncher.exe | 147968 | x86 (0x014C) | 1.0.0.0 | 1.0.0.0 |

## 4. PAK and IoStore containers

| Relative path | Type | Bytes | Last modified UTC |
|---|---|---:|---|
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\cef.pak | .pak | 2322906 | 2026-12-27T20:31:10.8378248Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\cef_100_percent.pak | .pak | 144747 | 2026-12-27T20:31:10.8408079Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\cef_200_percent.pak | .pak | 233072 | 2026-12-27T20:31:10.8471876Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\cef_extensions.pak | .pak | 4282175 | 2026-12-27T20:31:10.8700042Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\devtools_resources.pak | .pak | 4664978 | 2026-12-27T20:31:10.8906250Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\am.pak | .pak | 67979 | 2026-12-27T20:31:10.9009217Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\ar.pak | .pak | 67998 | 2026-12-27T20:31:10.9045568Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\bg.pak | .pak | 75625 | 2026-12-27T20:31:10.9087226Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\bn.pak | .pak | 100062 | 2026-12-27T20:31:10.9116510Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\ca.pak | .pak | 49278 | 2026-12-27T20:31:10.9158770Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\cs.pak | .pak | 49160 | 2026-12-27T20:31:10.9189893Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\da.pak | .pak | 44996 | 2026-12-27T20:31:10.9221427Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\de.pak | .pak | 48672 | 2026-12-27T20:31:10.9241461Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\el.pak | .pak | 84473 | 2026-12-27T20:31:10.9261345Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\en-GB.pak | .pak | 40510 | 2026-12-27T20:31:10.9308864Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\en-US.pak | .pak | 40614 | 2026-12-27T20:31:10.9308864Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\es.pak | .pak | 49520 | 2026-12-27T20:31:10.9411326Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\es-419.pak | .pak | 47850 | 2026-12-27T20:31:10.9388340Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\et.pak | .pak | 42620 | 2026-12-27T20:31:10.9450262Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\fa.pak | .pak | 66307 | 2026-12-27T20:31:10.9481365Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\fi.pak | .pak | 44516 | 2026-12-27T20:31:10.9509736Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\fil.pak | .pak | 49907 | 2026-12-27T20:31:10.9544686Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\fr.pak | .pak | 51933 | 2026-12-27T20:31:10.9574685Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\gu.pak | .pak | 94190 | 2026-12-27T20:31:10.9616827Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\he.pak | .pak | 56107 | 2026-12-27T20:31:10.9616827Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\hi.pak | .pak | 96483 | 2026-12-27T20:31:10.9672572Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\hr.pak | .pak | 46251 | 2026-12-27T20:31:10.9710075Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\hu.pak | .pak | 49509 | 2026-12-27T20:31:10.9740162Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\id.pak | .pak | 43040 | 2026-12-27T20:31:10.9771866Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\it.pak | .pak | 47456 | 2026-12-27T20:31:10.9781882Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\ja.pak | .pak | 57827 | 2026-12-27T20:31:10.9809359Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\kn.pak | .pak | 108050 | 2026-12-27T20:31:10.9809359Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\ko.pak | .pak | 48903 | 2026-12-27T20:31:10.9896169Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\lt.pak | .pak | 49505 | 2026-12-27T20:31:10.9935298Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\lv.pak | .pak | 50527 | 2026-12-27T20:31:10.9960243Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\ml.pak | .pak | 117720 | 2026-12-27T20:31:11.0002215Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\mr.pak | .pak | 96994 | 2026-12-27T20:31:11.0033458Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\ms.pak | .pak | 43817 | 2026-12-27T20:31:11.0063944Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\nb.pak | .pak | 44056 | 2026-12-27T20:31:11.0096533Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\nl.pak | .pak | 46022 | 2026-12-27T20:31:11.0116726Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\pl.pak | .pak | 48480 | 2026-12-27T20:31:11.0160364Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\pt-BR.pak | .pak | 47944 | 2026-12-27T20:31:11.0180554Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\pt-PT.pak | .pak | 47585 | 2026-12-27T20:31:11.0206162Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\ro.pak | .pak | 49212 | 2026-12-27T20:31:11.0206162Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\ru.pak | .pak | 74285 | 2026-12-27T20:31:11.0267941Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\sk.pak | .pak | 49566 | 2026-12-27T20:31:11.0309303Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\sl.pak | .pak | 46447 | 2026-12-27T20:31:11.0356330Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\sr.pak | .pak | 72828 | 2026-12-27T20:31:11.0388215Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\sv.pak | .pak | 43700 | 2026-12-27T20:31:11.0408200Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\sw.pak | .pak | 43959 | 2026-12-27T20:31:11.0450533Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\ta.pak | .pak | 111763 | 2026-12-27T20:31:11.0481940Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\te.pak | .pak | 102971 | 2026-12-27T20:31:11.0529336Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\th.pak | .pak | 91898 | 2026-12-27T20:31:11.0555005Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\tr.pak | .pak | 46294 | 2026-12-27T20:31:11.0586565Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\uk.pak | .pak | 77049 | 2026-12-27T20:31:11.0616867Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\vi.pak | .pak | 53252 | 2026-12-27T20:31:11.0616867Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\zh-CN.pak | .pak | 39499 | 2026-12-27T20:31:11.0747327Z |
| .lysEB\Install\Engine\Binaries\ThirdParty\CEF3\Win64\Resources\locales\zh-TW.pak | .pak | 40229 | 2026-12-27T20:31:11.0783838Z |
| .lysEB\Install\FortniteGame\Content\Paks\FortniteGame-WindowsClient.pak | .pak | 864813522 | 2026-12-27T20:31:19.6252176Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\cef.pak | .pak | 2184467 | 2026-12-27T20:31:20.1027794Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\cef_100_percent.pak | .pak | 468951 | 2026-12-27T20:31:20.1097976Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\cef_200_percent.pak | .pak | 622967 | 2026-12-27T20:31:20.1134312Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\devtools_resources.pak | .pak | 4487782 | 2026-12-27T20:31:20.1418882Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\am.pak | .pak | 22211 | 2026-12-27T20:31:20.1511153Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\ar.pak | .pak | 24328 | 2026-12-27T20:31:20.1586861Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\bg.pak | .pak | 26071 | 2026-12-27T20:31:20.1623271Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\bn.pak | .pak | 32003 | 2026-12-27T20:31:20.1634279Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\ca.pak | .pak | 17311 | 2026-12-27T20:31:20.1690917Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\cs.pak | .pak | 16390 | 2026-12-27T20:31:20.1732604Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\da.pak | .pak | 15125 | 2026-12-27T20:31:20.1752471Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\de.pak | .pak | 16564 | 2026-12-27T20:31:20.1806393Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\el.pak | .pak | 27975 | 2026-12-27T20:31:20.1806393Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\en-GB.pak | .pak | 14093 | 2026-12-27T20:31:20.1806393Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\en-US.pak | .pak | 14086 | 2026-12-27T20:31:20.1910134Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\es.pak | .pak | 17351 | 2026-12-27T20:31:20.1979289Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\es-419.pak | .pak | 16793 | 2026-12-27T20:31:20.1949287Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\et.pak | .pak | 15236 | 2026-12-27T20:31:20.2020425Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\fa.pak | .pak | 21763 | 2026-12-27T20:31:20.2064619Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\fi.pak | .pak | 16211 | 2026-12-27T20:31:20.2096513Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\fil.pak | .pak | 17123 | 2026-12-27T20:31:20.2135735Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\fr.pak | .pak | 17654 | 2026-12-27T20:31:20.2177211Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\gu.pak | .pak | 29834 | 2026-12-27T20:31:20.2207287Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\he.pak | .pak | 18664 | 2026-12-27T20:31:20.2240047Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\hi.pak | .pak | 30251 | 2026-12-27T20:31:20.2281892Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\hr.pak | .pak | 16293 | 2026-12-27T20:31:20.2318259Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\hu.pak | .pak | 17102 | 2026-12-27T20:31:20.2354541Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\id.pak | .pak | 15107 | 2026-12-27T20:31:20.2388708Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\it.pak | .pak | 16126 | 2026-12-27T20:31:20.2423817Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\ja.pak | .pak | 18811 | 2026-12-27T20:31:20.2456179Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\kn.pak | .pak | 34058 | 2026-12-27T20:31:20.2487593Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\ko.pak | .pak | 16362 | 2026-12-27T20:31:20.2528937Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\lt.pak | .pak | 16903 | 2026-12-27T20:31:20.2555119Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\lv.pak | .pak | 17278 | 2026-12-27T20:31:20.2591861Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\ml.pak | .pak | 38710 | 2026-12-27T20:31:20.2626282Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\mr.pak | .pak | 30227 | 2026-12-27T20:31:20.2662883Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\ms.pak | .pak | 15243 | 2026-12-27T20:31:20.2697521Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\nb.pak | .pak | 15402 | 2026-12-27T20:31:20.2731914Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\nl.pak | .pak | 15874 | 2026-12-27T20:31:20.2763021Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\pl.pak | .pak | 16509 | 2026-12-27T20:31:20.2794775Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\pt-BR.pak | .pak | 16228 | 2026-12-27T20:31:20.2818368Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\pt-PT.pak | .pak | 16364 | 2026-12-27T20:31:20.2850116Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\ro.pak | .pak | 17346 | 2026-12-27T20:31:20.2888287Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\ru.pak | .pak | 24342 | 2026-12-27T20:31:20.2922074Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\sk.pak | .pak | 17038 | 2026-12-27T20:31:20.2956240Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\sl.pak | .pak | 15744 | 2026-12-27T20:31:20.2982243Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\sr.pak | .pak | 23883 | 2026-12-27T20:31:20.3027305Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\sv.pak | .pak | 15069 | 2026-12-27T20:31:20.3052653Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\sw.pak | .pak | 15594 | 2026-12-27T20:31:20.3086515Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\ta.pak | .pak | 36744 | 2026-12-27T20:31:20.3111906Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\te.pak | .pak | 34427 | 2026-12-27T20:31:20.3135493Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\th.pak | .pak | 30390 | 2026-12-27T20:31:20.3178995Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\tr.pak | .pak | 15705 | 2026-12-27T20:31:20.3209695Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\uk.pak | .pak | 25627 | 2026-12-27T20:31:20.3242300Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\vi.pak | .pak | 18025 | 2026-12-27T20:31:20.3252309Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\zh-CN.pak | .pak | 13859 | 2026-12-27T20:31:20.3252309Z |
| Engine\Binaries\ThirdParty\CEF3\Win32\Resources\locales\zh-TW.pak | .pak | 14058 | 2026-12-27T20:31:20.3329609Z |
| FortniteGame\Content\Paks\FortniteGame-WindowsClient.pak | .pak | 13434345568 | 2026-12-27T20:32:34.5977115Z |

## 5. INI configuration paths

| Relative path | Bytes |
|---|---:|
| .lysEB\Install\Engine\Programs\CrashReportClient\Config\DefaultEngine.ini | 285 |
| .lysEB\Install\Engine\Programs\CrashReportClient\Config\NotForLicensees\DefaultEngine.ini | 403 |
| Engine\Programs\CrashReportClient\Config\DefaultEngine.ini | 264 |
| Engine\Programs\CrashReportClient\Config\NotForLicensees\DefaultEngine.ini | 478 |

## 6. Enumeration warnings

No enumeration warnings/errors were reported by PowerShell.

## 7. Limits

- The presence of a Build.version is evidence about that directory layer, not by itself proof that the corresponding client is launched.
- PAK/IoStore contents are not read and large containers are not hashed.
- This scan does not run binaries, inspect command lines, read the Windows registry, or monitor network activity.
- File paths are relative to the supplied client root; the absolute local path is not written to this report.
- No client files were modified.
