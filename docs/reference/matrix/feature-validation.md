# Feature — validation

> Validation surface. Status: `full` / `partial` / `planned`.

## Surface

| Item | Status | Notes |
|---|---|---|
| `Rule::int_range` | full | — |
| `Rule::string_len` | full | — |
| `Rule::one_of` | full | — |
| `Rule::allowed_keys` | full | — |
| `Rule::custom` | full | — |
| Severity error / warning | full | `with_severity` |
| `diagnose` listing | full | warnings surface only here |
| Struct `Validate` | full | `get_struct_validated` |
| Option spec → rules / defaults / docs | full | `Spec` |
| Unknown-key check | full | `Spec::unknown_keys` |
