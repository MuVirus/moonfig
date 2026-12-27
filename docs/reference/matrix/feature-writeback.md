# Write-back

> Serializing a `Value` back to text. Status: `full` / `partial` / `planned`.
> Acceptance: [core-api](../core-api.md#value).

## Text formats

- **JSON text**
  - Status: full
  - `Value::to_json_text`
- **TOML text**
  - Status: partial
  - `to_toml_text`
- **YAML text**
  - Status: partial
  - `to_yaml_text`
- **XML / INI / `.env` / CBOR write**
  - Status: planned
  - Not implemented.

## Value handling

- **`Bytes` encoding**
  - Status: partial
  - Written as an integer array; not type-reversible.
- **Round-trip equality**
  - Status: partial
  - Scalars / arrays / tables; not bytes.
- **Stable key order**
  - Status: partial
  - Map order; key order is not guaranteed.
