# Feature — errors and positions

> Error and source-position surface. Status: `full` / `partial` / `planned`.

## Surface

| Item | Status | Notes |
|---|---|---|
| `ConfigError` variants | full | nine variants |
| Key + expected + actual message | full | `Show` text |
| `origin_of_error` lookup | full | source behind an error |
| `position_of_error` lookup | partial | only position-recording formats |
| Parse-error position | partial | JSON records it |
| Unknown key / variant mapping | full | from serde and validation |
| Structured `Diagnostic` | full | error + severity |
