# Profiles and include

> Composition surface: profiles and file includes. Status: `full` / `partial` /
> `planned`. Acceptance: [core-api](../core-api.md#config-and-getters),
> [source-api](../source-api.md).

## Profiles

- **`profiles.<name>` overlay**
  - Status: full
  - `with_profile`
- **Drop `profiles` after applying**
  - Status: full
  - Removed from the result.
- **Profile from a file**
  - Status: planned
  - Not implemented.

## Include

- **Include as a string**
  - Status: full
  - `include_config`
- **Include as an array**
  - Status: full
  - Merged below the main file.
- **Same-format include**
  - Status: full
  - Includes parse with the same `Format`.
- **Recursive include**
  - Status: planned
  - Not implemented.
- **Mixed-format include**
  - Status: planned
  - Not implemented.
