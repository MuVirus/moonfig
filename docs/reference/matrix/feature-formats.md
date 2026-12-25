# Feature — formats

> Per-format read / write / positions / edge surface. Status: `full` / `partial` /
> `planned`.

## Surface

| Item | Status | Notes |
|---|---|---|
| JSON read | full | parse + positions |
| JSON write | full | `Value::to_json_text`; bytes → int array |
| TOML read | full | via the toml module |
| TOML write | partial | `to_toml_text`; bytes → int array; null → empty string |
| YAML read | full | via the yaml module |
| YAML write | partial | `to_yaml_text`; bytes → int array |
| XML read | full | attributes, CDATA, namespaces |
| XML write | planned | — |
| INI read | full | — |
| INI write | planned | — |
| `.env` read | full | — |
| `.env` write | planned | — |
| CBOR read | full | — |
| CBOR write | planned | — |
| Source positions | partial | JSON records positions; other formats not yet |
| Large integers | partial | JSON exact via `Int64Text` |
| Bytes values | partial | write as int array; not type-reversible |
