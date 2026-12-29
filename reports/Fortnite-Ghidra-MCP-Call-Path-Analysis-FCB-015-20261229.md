

## Follow-up — 2026-12-29: forwarding wrapper at vtable +0x34

`FUN_0120ca70` (vtable entry at offset `+0x34`) is a small forwarding wrapper. It copies its two incoming arguments into local variables and calls `FUN_006d6320(&param_1, &local_8, 0)`. The visible body does not directly write the HTTP request object's confirmed URL members at `+0x0C` / `+0x10`, nor does it provide enough evidence to name the property or interface operation.

The immediate next inspection is `FUN_006d6320`, because that helper performs the delegated work. Do not assign a semantic name to `FUN_0120ca70` until the helper's behavior and call context are understood. The raw URL setter, MCP base hostname, and direct MCP-dispatcher-to-WinINet linkage remain unresolved.
