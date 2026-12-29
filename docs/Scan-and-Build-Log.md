

**FCB-015 continuation (2026-12-29):** `FUN_0120ca70` (vtable +0x34) is a thin forwarding wrapper: it copies its two inputs into local variables and delegates to `FUN_006d6320(&param_1, &local_8, 0)`. Its visible body does not directly write URL members `+0x0C` / `+0x10`, and the operation/property is not yet identified. Inspect `FUN_006d6320` next before assigning a semantic name. URL setter, MCP host, and direct MCP-to-WinINet linkage remain unresolved.
