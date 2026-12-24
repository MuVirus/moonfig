# Core API

> Lookup for the core data model — the `Value` tree, merge, and the `Config`
> object. Rationale is in [README.md](../design/README.md); signatures follow
> `.mbti`. Full runnable code is in [`examples/`](../../examples/README.md).

## Value

| Item | Shape |
|---|---|
| `ValueKind` | `Null`, `Bool`, `Int(Int64)`, `Float(Double)`, `Str`, `Bytes`, `Array`, `Table(Map[String, Value])` |
| `Value` | `kind : ValueKind` plus a private `origin : &OriginSite?` |
| Constructors | `Value::null()`, `Value::bool`, `Value::int` (Int64), `Value::float`, `Value::string`, `Value::bytes`, `Value::array`, `Value::table` |
| `Value::from_literal` | `fn from_literal(StringView) -> Value raise ConfigError` — guesses Bool / Int64 / Float / string |
| `to_json_text()` | Render a `Value` as JSON text (Bytes → `null`; key order not guaranteed) |

## Merge

| Item | Behaviour |
|---|---|
| `merge` | `fn merge(base : Value, over : Value) -> Value` |
| Rules | both `Table` → recurse by key; otherwise `over` wins; arrays are replaced as a whole unless a strategy is set |
| `MergeStrategy` | `Replace` (default), `Append`, `Union`; set per key with `Config::with_strategy(path, strategy)` |
| `MergeRule` | `LastWins` (default), `FirstWins`, `ByKind(Array[SourceKind])`, `Custom(fn)` |

## Config and getters

| Item | Behaviour |
|---|---|
| Builder | `Config::new()`, `.add(source)`, `.build()`, `.build_live()` |
| `with_profile(name)` | Merge `profiles.<name>` over the root, then drop `profiles` (composition = adding sources) |
| `get_*` | `get_string`, `get_bool`, `get_int`, `get_int32`, `get_uint64`, `get_float`, `get_float_strict`, `get_bytes` — required; missing raises `MissingKey` |
| `get_opt_*` | same family with an `opt` prefix; missing or `null` → `None`, wrong type still errors |
| Struct reads | `get_struct(path)`, `get_struct_validated(path)`; `get_at(KeyPath)` |
| Widening | `get_float` accepts integers; `get_float_strict` accepts only `Float` |

## Interpolation

| Item | Behaviour |
|---|---|
| `Config::expand()` | Resolve `${path}` inside every string; a whole-string reference keeps its type, substrings join; a cycle or missing reference raises `Interpolation`. |
| `Config::expand_with(resolver)` | Same, and resolve `${env:NAME}` through `resolver`; `${env:NAME:-default}` falls back to the default when unset or `resolver` is absent. |

## Origin, snapshot and position queries

| Item | Behaviour |
|---|---|
| `origin_of(path)` / `origin_at(KeyPath)` | the `Origin` (site + path) of the winning layer, `None` if absent |
| `origins()` / `snapshot()` | `Array[Origin]` / `Array[Entry]`; tables recurse, arrays are leaves |
| `origin_of_error(cfg, error)` | the source behind a `ConfigError`; `None` for path-less variants |
| `position_of(path)` / `position_of_error(cfg, error)` | where the value sits in its text, when the format records it |
