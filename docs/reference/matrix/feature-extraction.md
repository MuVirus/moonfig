# Struct extraction

> Extraction surface. Status: `full` / `partial` / `planned`, plus `experimental`
> where a path is marked experimental. Acceptance:
> [extract-api](../extract-api.md).

## Extraction paths

- **`FromConfig` + `Getter` (default)**
  - Status: full
  - Hand-written field readers.
- **serde_bridge**
  - Status: full
  - Numeric, sequence and map support.
- **`derive(FromJson)`**
  - Status: experimental
  - Carries `#alert(experimental)`.

## Getter surface

- **`Getter` `*_or` / `opt_*`**
  - Status: full
  - Defaults and optionals.
- **Collections (`strings` / `ints` / `floats` / `bools` / `structs`)**
  - Status: full
  - Indexed error paths.
- **Nested structs**
  - Status: full
  - `nested` and `structs`.
- **Error paths carry the key**
  - Status: full
  - `ConfigError` with the full key.
