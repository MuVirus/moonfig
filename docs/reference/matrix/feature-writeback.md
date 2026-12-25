# Feature — write-back

> Serializing a `Value` back to text. Status: `full` / `partial` / `planned`.

## Surface

| Item | Status | Notes |
|---|---|---|
| JSON text | full | `Value::to_json_text` |
| TOML text | partial | `to_toml_text` |
| YAML text | partial | `to_yaml_text` |
| `Bytes` encoding | partial | written as an integer array (not type-reversible) |
| Round-trip equality | partial | scalars / arrays / tables; not bytes |
| Key order | not guaranteed | map order |
| XML / INI / `.env` / CBOR write | planned | — |
