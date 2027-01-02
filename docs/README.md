# Documentation Index

This directory contains the interpreted technical dossiers and the chronological project log. **Nothing here is disposable scratch material.** Older records remain useful for provenance, limitations, and the sequence of decisions.

For the project overview and current phase status, start at the [root README](../README.md).

## Research dossiers by workstream

### 1. Client identity and build structure

| Record | Dossier | Purpose |
|---|---|---|
| FCB-001 | [Client Baseline](Client-Baseline-2026-12-27.md) | Initial client-root inventory and evidence provenance |
| FCB-002 | [Client Module Audit](Client-Module-Audit-FCB-002.md) | Recursive executable/module audit and early server candidates |
| FCB-003 | [Client Build-Layer Audit](Client-Build-Layer-Audit-FCB-003.md) | Separates main UE 4.12.0/CL2870186 x86 layer from nested UE 4.14.0/CL3240987 x64 layer |
| FCB-012 | [Complete Main-Root PE Inventory](Complete-MainRoot-Binary-Inventory-FCB-012.md) | Full bounded EXE/DLL inventory and identifier scan for the active main root |

### 2. UnrealPak, PAK inspection, and extraction

| Record | Dossier | Purpose |
|---|---|---|
| FCB-004 | [UnrealPak Discovery](UnrealPak-Discovery-FCB-004.md) | Candidate UnrealPak installations and compatibility discovery |
| FCB-005 | [PAK Listing](PAK-Listing-FCB-005.md) | Main game PAK index listing and packaged configuration discovery |
| FCB-006 | [UnrealPak Usage](UnrealPak-Usage-FCB-006.md) | Exact CLI usage captured; no selective filter documented by the tested tool |
| FCB-007 | [PAK Reader Evaluation](PAK-Reader-Evaluation-FCB-007.md) | repak compatibility test and footer/index verification correction history |
| FCB-008 | [Selective PAK Extraction](PAK-Selective-Extraction-FCB-008.md) | Verified one-file extraction and subsequent seven-file extraction linkage |
| FCB-009 | [Configuration and Dependency Inspection](Configuration-and-Dependency-Inspection-FCB-009.md) | Exact allow-listed extraction of config, project/plugin descriptors, and dedicated map |

### 3. Configuration, server feasibility, and client service contract

| Record | Dossier | Purpose |
|---|---|---|
| FCB-010 | [Configuration and Module Triage](Configuration-and-Module-Triage-FCB-010.md) | Packaged INI settings, route templates, declared modules, and plugins |
| FCB-011 | [FortniteServer Binary Investigation](FortniteServer-Binary-Investigation-FCB-011.md) | Bounded search for server runtime artifacts and embedded identifiers |
| FCB-013 | [MCP Client Service Contract](MCP-Client-Service-Contract-FCB-013.md) | 346-string scan review, service domains, identity/profile/XMPP clues; MCP hostname unresolved |

### 4. Static analysis and MCP call-path research

| Record | Dossier | Purpose |
|---|---|---|
| FCB-014 | [Static-Analysis Tool Inventory](Static-Analysis-Tool-Inventory-FCB-014.md) | Tool inventory and later owner-confirmed Ghidra/JDK setup |
| FCB-015 | [Ghidra MCP Call-Path Analysis](Ghidra-MCP-Call-Path-Analysis-FCB-015.md) | Reflected operation path, native binding, generic WinINet transport, bulk dataset review, and unresolved MCP-to-HTTP edge |
| FCB-016 | [External OT6.5 Research and Local MCP Redirect](External-OT65-Research-FCB-016.md) | Public SDK cross-check, related-build redirect research, and exact-build test boundary |
| FCB-017 | [Phase 1 Identity and Profile Bootstrap Deep-Dive](Phase1-Identity-Profile-Deep-Dive-FCB-017.md) | Uploaded and verified Ghidra deep-dive with selected semantic findings on identity grant payloads, backend-version negotiation, full/delta profile updates, and conditional MCP URL selection; startup order and transport remain unresolved |
| FCB-018 | [Phase 1 Profile Query Triggers](Phase1-Profile-Query-Triggers-FCB-018.md) | Bulk call-edge review identifying profile-world binding and outdated-inventory query triggers, URL-key selection, query gating, and remaining virtual/delegate-to-HTTP gap |

## Chronology and evidence artifacts

- [Scan and Build Log](Scan-and-Build-Log.md) — dated, append-only record of scans, procedures, results, errors, hashes, corrections, and next steps.
- [Reports Catalogue](../reports/README.md) — generated reports and archived raw output files.
- [Tools Catalogue](../tools/README.md) — repository PowerShell scripts and their intended purpose.
- [Pre-cleanup README snapshot](archive/README-before-cleanup-2027-01-01.md) — verbatim copy of the README that preceded the navigation cleanup.

## How to read the records

1. Start with the dossier for the question being investigated.
2. Follow its “Related records” links to the generated report and supporting dossier.
3. Use the scan/build log to see when evidence was collected and whether later entries corrected or superseded it.
4. Treat an old “next step” inside a historical dossier as a note from that point in time. The root README is the current project pointer.

Dossiers, reports, and scripts are intentionally retained at their original paths. The index adds a logical hierarchy without moving files or breaking historical links.
