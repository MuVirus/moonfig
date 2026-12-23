# Source map: where each value sits in its text

> **Conclusion**: Every layer can answer "where does the value at this path sit
> in the original text". The position table lives on the layer's `OriginSite`,
> formats fill it at parse time, and `position_of_error(cfg, error)` /
> `Config::position_of(path)` look it up through the same path table as
> `origin_of_error`.
> **Authority**: Normative — the query API, the key form and per-format coverage
> follow this document; signatures follow `.mbti`.
> **Out of scope**: Parse-error positions travel inside `ConfigError::ParseError`
> itself, see [errors.md](../reference/errors.md#parseerror); the decision record
> is [#22](../decisions/errors-positions.md#22-positions-live-on-the-site-formats-fill-what-they-can).

## Why the table lives on the site

- After a merge the winner's origin is the surviving site, so a map consulted
  through the site automatically answers for the winning layer — no merge logic
  touches the map.
- It follows an existing precedent: the environment and command-line sites
  already hold per-layer `path → name` tables keyed by `KeyPath::to_string()`
  (see [sources.md](sources.md#origin-tracking)).
- `Layer` is transient — `Config::merged()` consumes its value and drops it. The
  site is the only per-layer object that survives into the built `Config`, and
  `LiveConfig::rebuild` re-runs every `collect()`, so the map is rebuilt on
  reload for free.

The lookup reuses the origin chain instead of duplicating it:
`Config::position_of(path)` resolves the owning layer through `origin_at(path)`,
then asks that layer's site. `position_of_error(cfg, error)` reads the path out
of the error with the same variant table as `origin_of_error` — `TypeMismatch`,
`InvalidValue`, `UnknownKey` and `MergeConflict` query; `MissingKey`, `IoError`
and `UnknownFormat` give `None`; `ParseError` gives `None` here because its
position already travels inside the error. `Origin::position()` answers for an
`Origin` in hand.

## How a position is produced

`Format` gained two defaulted methods, mirroring `decode` / `decode_path`:
`positions(bytes)` and `positions_path(path, bytes)` return
`Map[String, SourcePosition]`, empty when the format cannot say. A source calls
it once per `collect()` next to `decode` and hands the map to its site; the
file source builds a fresh per-collect site (like the env and cli sites do)
instead of mutating itself. The detector resolves the candidate and delegates.
Because `decode` already parsed the same bytes, implementing formats parse
twice — acceptable at startup and reload scale, and the price for keeping
`decode`'s signature untouched.

## Key form

Keys are `KeyPath::to_string()` — dot-joined segments, array elements as numeric
segments (`servers.0.host`), matching the paths `Getter::list` synthesizes in
errors (`tags.0`). `Value::get_at` cannot traverse arrays, but the map lookup is
a plain string match, so element positions stay reachable. A raw key containing
`.` keeps its dot inside one segment and is ambiguous in dotted form — the same
standing limitation as environment variable names.

## Coverage

| Format | Positions | Notes |
|---|---|---|
| JSON | line + column | A side scan over the (already valid) text, since the stdlib `Json` tree carries no positions; keys' escapes are decoded to match the tree, duplicates last-win |
| INI / `.env` | line only | The parsers are line-granular; no column is invented |
| XML | line + column | Upstream spans: element at its tag start, scalar at its first non-blank character, attribute at its value start; repeated siblings get index segments |
| TOML / YAML / CBOR | none | Their upstreams expose no per-node locations; they stay empty until that changes |
| env / cli / memory | none | No text, no positions |

## Boundaries

- Positions exist where the format's parser saw the text. Errors found after
  parsing — integer range, literal inference — have no span of their own, and
  when the error carries no path (a `ParseError`) the lookup gives `None`.
- Only winning-layer positions survive a merge; covered keys from losing layers
  are gone, exactly like origins.
- The lookup needs the path to resolve: a path crossing a scalar gives `None`,
  the same boundary as `origin_of_error`.
- `Show` text is unchanged — positions are a lookup, not a field on value
  errors (see decision [#19](../decisions/errors-positions.md#19-error-origin-is-a-lookup-not-a-field-on-the-error)).
