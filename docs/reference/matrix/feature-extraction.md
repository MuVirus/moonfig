# Feature — struct extraction

> Extraction surface. Status: `full` / `partial` / `planned`, plus `experimental`
> where a path is marked experimental.

## Surface

| Item | Status | Notes |
|---|---|---|
| `FromConfig` + `Getter` (default) | full | hand-written readers |
| `Getter` `*_or` / `opt_*` | full | defaults and optionals |
| Collections (`strings` / `ints` / `floats` / `bools` / `structs`) | full | indexed error paths |
| Nested structs | full | `nested` / `structs` |
| serde_bridge | full | numeric, seq, map |
| `derive(FromJson)` | experimental | carries `#alert(experimental)` |
| Error paths carry the key | full | `ConfigError` with full key |
