# Feature — interpolation

> Value interpolation surface (`Config::expand`). Status: `full` / `partial` / `planned`.

## Surface

| Item | Status | Notes |
|---|---|---|
| `${path}` reference | full | resolved against the merged config |
| `${env:VAR}` via resolver | full | core stays environment-free |
| `${env:VAR:-default}` | full | default when unset or no resolver |
| Whole-string type preservation | full | `${n}` keeps Int/Bool |
| Substring join | full | `"a-${x}-b"` → string |
| Cycle detection | full | raises `Interpolation` |
| Missing reference | full | raises `Interpolation` |
| Embedding table/array | full | rejected in a substring |
