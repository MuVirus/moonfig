# Feature — profiles and include

> Composition surface: profiles and file includes. Status: `full` / `partial` / `planned`.

## Surface

| Item | Status | Notes |
|---|---|---|
| `profiles.<name>` overlay | full | `with_profile` |
| Drop `profiles` after applying | full | removed from the result |
| Include as a string | full | `include_config` |
| Include as an array | full | merged below the main file |
| Same-format include | full | includes parse with the same `Format` |
| Recursive include | planned | — |
| Profile from a file | planned | — |
| Mixed-format include | planned | — |
