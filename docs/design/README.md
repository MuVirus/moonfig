# moonfig design

> **Conclusion**: The main line is "many Sources → one representation → layered merge → getters / extraction into structs / validation"; build the smallest end-to-end loop that works first.
> **Authority**: Overview — types and function signatures follow `.mbti` and the code; this document explains the data model and the trade-offs.
> **Out of scope**: Steps are in [../guides/](../guides/README.md); exact shapes and signatures are in [../reference/](../reference/README.md); history is in [../decisions/index.md](../decisions/index.md).

This is the human-facing overview of the **current** architecture. How to add a
design page and the page template are in [AGENTS.md](AGENTS.md).

The main line in one picture:

```mermaid
flowchart TD
  S["Sources: memory / file / env / cli"] --> L["Layer { value, origin }"]
  L --> V["Value tree"]
  V --> M["merge (MergeRule + per-key MergeStrategy)"]
  M --> C["Config"]
  C --> G["get_* / get_struct"]
  C --> D["validate / diagnose"]
```

## 1. Core types

_Exact shapes and signatures: [core-api](../reference/core-api.md)._

`origin` stores only a reference to an `OriginSite`, not a label string. `OriginSite` is the source's own object,
providing `kind`, `describe(KeyPath)` and an optional `locator`; the label is generated on demand in `Origin::label()`.

`Source::collect` returns `Layer { value, origin }`, so a layer's value and its site are produced together. `Config`
fills the site into the whole tree recursively; nodes that already have a site are not overwritten, so composite
sources can use `Value::with_origin` to tag subtrees with different sites first.

`KeyPath` is a structured key path (`["db", "port"]`); the dotted string is parsed only once at the `origin_of` /
`get_path` API boundary; `origin_of` / `origins()` return `Origin`, with `path()` for the hierarchy and `label()` for
display text.

`Value::from_literal(StringView)` guesses a config value from a piece of literal text (`Bool` / `Int64` / `Float` /
string); environment variables and the command line share this, with rules in [sources.md](sources.md).

## 2. Merge

Three rules:

- both are `Table` → merge recursively key by key
- otherwise → `over` overwrites `base`
- arrays are replaced **as a whole**, not concatenated

### Merge strategies

A key can declare how its list merges with `Config::with_strategy(path, strategy)`:

- The strategy applies only when both sides at that path are arrays; when both sides are tables the merge recurses key by key as usual.
- Under `Append` / `Union`, a `null` on either side counts as absent and the other side stands; any other non-array pair raises `MergeConflict(path, left, right)`.
- The merged array node takes `over`'s origin like merged tables do; elements keep their own layer's origin.
- Strategies are orthogonal to `MergeRule`: with `LastWins` and the file added before the CLI, `Append` yields "file entries first, CLI entries after". `Custom(fn)` takes over merging entirely, so strategies do not apply to it.

## 3. Config object and getters

`Config` holds three fields, `sources`, `rule` and `value`: `add` only appends, `build` merges the Sources one by one into a tree according to `rule`, and later `get_*` calls read values from that tree by path. It knows nothing about concrete formats, only `Source`.

`MergeRule` defaults to `LastWins` (later additions overwrite earlier ones), and also offers `FirstWins`, `ByKind(Array[SourceKind])` and `Custom(fn)`. The rule belongs to the whole `Config`; there is no per-layer special case — if you need one, wrap the `Source`. For `ByKind` the array is written from highest to lowest priority; unlisted kinds come last, and within the same tier the later addition wins. `Custom(fn)` receives "the part merged so far" and "the next layer" and returns the new part. A list key can also declare a per-key strategy with `with_strategy` (`MergeStrategy::Append` / `Union`), independent of the rule; see section 2.

- Paths expand with dots: `"db.host"` → `Table{"db": Table{"host": ...}}`
- missing key → **error, no default value** (defaults should come from `MemorySource`; that is its job); the `get_opt_*` family returns `None` for a missing or `null` key, and still errors when the type is wrong or the value is out of range
- read a few keys without a struct with the flat `get_*` / `get_opt_*`; to fill a whole subtree into a type at once, use `get_struct` (see [from_config.md](from_config.md))
- `get_float` widens `Int` to `Double` by default, approximating by floating-point precision beyond 2^53; `get_float_strict` accepts only `Float`. The reverse (`Float` → integer) always errors, never truncates
- `Config::snapshot()` exports `Array[Entry]`, each entry a path, value and origin; `origins()` takes origins from the same traversal. Table nodes recurse, arrays are leaves

To reread automatically when the config file changes, use `build_live()` to keep the source list; see [hot-reload.md](hot-reload.md).

## 4. Errors

`ConfigError` is the only error type crossing the library boundary. Variant fields, trigger conditions and the exact `Show` text live in [errors.md](../reference/errors.md); the enum and its `Show` implementation are in `core/error.mbt`.

The single UX standard: when users see an error, they immediately know **which key, what was expected, what was actual**.

`IoError` and `ParseError` are separate: unreadable and read-but-unparsable are two different things, and mixing them sends users looking at the format.
`MergeConflict` is raised only where a key declared a list merge strategy (section 2) meets non-array values on both sides; the rest of the merge keeps overwriting without type checks.

## 5. Capabilities

What the library supports today (exact shapes: [reference](../reference/capabilities.md);
planned items: [roadmap](../plan/roadmap.md#future-directions)).

```mermaid
flowchart LR
  src["Sources: memory / file / env / cli"] --> val["Value"]
  val --> read["read: get_* / get_struct"]
  val --> check["validate / diagnose"]
  val --> prov["origin / position lookup"]
  live["LiveConfig (polling)"] --> val
```

- **Sources**: memory, file, environment, command line; layered merge with rules and a per-key list strategy.
- **Formats**: JSON, INI, `.env`, TOML, YAML, XML, CBOR.
- **Read**: `get_*` and `get_struct`; extraction via `FromConfig`, serde, `derive(FromJson)`.
- **Check**: `Rule` / `Validate` / severity / `diagnose`; `Spec` derives rules, defaults and docs.
- **Provenance**: `origin_of` / `origins` / `origin_of_error`, plus parse-error and per-node positions.
- **Runtime**: polling hot reload that keeps the old config on failure.
- **Scripts / CLI**: `@quick.load(spec)` reads argv, applies defaults, validates, and builds `--help` from one `Spec`.

## Related design docs

- [sources.md](sources.md) — Source / Format model, package layout and origin tracking
- [extract.md](extract.md) — extraction into a struct: `FromConfig`, serde and the experimental `derive(FromJson)`
- [from_config.md](from_config.md) — the default extraction path: `FromConfig`, `Getter` semantics, native `Int64`
- [validate.md](validate.md) — validation: per-key rule table, struct `Validate`, unknown keys
- [spec.md](spec.md) — the declarative option spec
- [cli-args.md](cli-args.md) — command-line arguments
- [format-detect.md](format-detect.md) — automatic format detection
- [source-map.md](source-map.md) — per-node source positions
- [hot-reload.md](hot-reload.md) — hot reload
- [../decisions/index.md](../decisions/index.md) — decision records
