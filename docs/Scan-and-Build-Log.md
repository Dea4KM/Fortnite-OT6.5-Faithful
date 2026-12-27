# Scan and Build Log

This file defines the record format for meaningful project scans, inventories, builds, tests, and verification steps. Add dated entries as work is completed. Link related source files or commits when practical.

## Recording rules

- Record the actual date and time (including timezone), not an estimated date.
- State the goal and exact scope. Identify the client/build only when it has been verified.
- Record tool names and versions, commands or repeatable procedures, and relevant environment prerequisites.
- Summarize results, including negative results and errors. Do not convert an absence of evidence into proof that something cannot exist.
- Separate direct observations from interpretations, assumptions, and unresolved questions.
- Record output paths relative to the project or as generic placeholders. Do not commit personal absolute paths.
- Include SHA-256 hashes and file sizes for important generated outputs when appropriate.
- Never commit proprietary game files, executables, PAKs, DLLs, cooked assets, personal saves, credentials, or private account data.
- When a new scan or build supersedes an earlier result, preserve the earlier entry and add a correction/update explaining what changed.

## Entry template

Copy this section for each meaningful scan or build:

### YYYY-MM-DD — Short operation name

**Type:** Scan / Inventory / Build / Test / Verification  
**Status:** Successful / Partial / Failed  
**Goal:**  
**Client/build identity:** Pending / verified details  
**Scope:**  
**Tools and versions:**  

**Procedure**
```text
Exact commands or repeatable steps
```

**Results**
- Observed:
- Not found / failed:
- Output files and hashes:

**Interpretation:**  
**Unresolved questions / next step:**  
**Related commit or files:**  

---

## Entries

No scans or builds have been recorded for the fresh client baseline yet.
