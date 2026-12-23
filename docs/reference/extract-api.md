# Extraction API

> Lookup for reading a `Value` subtree into a struct: `FromConfig` + `Getter`, the
> serde bridge, and the experimental `derive(FromJson)` adapter. Rationale is in
> [from_config.md](../design/from_config.md) and [extract.md](../design/extract.md);
> signatures follow `.mbti`.

## FromConfig

| Item | Shape |
|---|---|
| Trait | `pub(open) trait FromConfig { fn from_config(get : Getter) -> Self raise ConfigError }` |
| Entry points | `Config::get_struct(path)`, `Config::get_struct_validated(path)`, `Value::to_struct` |
| Labels | written at the call site; no reflection, so the label is explicit even when it equals the field name |

## Getter family

| Method | Behaviour |
|---|---|
| `string` / `bool` / `int` / `int32` / `uint64` / `float` / `float_strict` / `bytes` | required; missing → `MissingKey`, wrong type → `TypeMismatch` |
| `*_or` | missing uses the default; a present-but-wrong key still errors |
| `opt_*` | missing or `null` → `None`; wrong type still errors |
| `strings` / `ints` / `floats` / `bools` / `structs` | element errors carry the indexed path (`server.tags.1`) |
| `nested` | child Getter prefixes the label; nested structs recurse |
| `value` / `opt_value` | raw `Value` escape hatch |
| `field_path` | full dotted path of a label; reads nothing |

## serde bridge

| Item | Shape |
|---|---|
| Whole tree | `@serde_bridge.extract_serde(value)` |
| By key | `@serde_bridge.extract_serde_from(cfg, path)` |
| Field-level | `@serde_bridge.serde_field(get, label)` — delegate one field inside `FromConfig` |

## derive(FromJson) — experimental

| Item | Shape |
|---|---|
| Entry points | `extract(v)`, `extract_from(cfg, path)`, `extract_validated_from(cfg, path)` |
| Constraint | `T : FromJson` (plus `Validate` for the validated entry) |
| Field-level | `@jsonfmt.json_field(get, label)` |
| Note | carries `#alert(experimental, ...)`; disable with `warnings = "-alert_experimental"` |
