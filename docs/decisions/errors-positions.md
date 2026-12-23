# Error and position decisions

## 19. Error origin is a lookup, not a field on the error

Status: active (supersedes #6's plan to put origins into value-error variants) | Affects: design/sources.md, reference/errors.md, plan/roadmap.md

> **2026-11: MoonFMI needs the file or variable behind a `ConfigError`, but the
> message only names the key.**
>
> - `ConfigError` stays a data-only type with eight variants. Adding an origin
>   field would break every pattern match and `Eq` / `Debug`, freeze the origin at
>   raise time, and turn `Show` into the only place that can render it.
> - `Config::origin_of` already answers "which layer", but callers would have to
>   know which variants carry a path. `origin_of_error(cfg, error)` owns that
>   table: `TypeMismatch`, `InvalidValue`, `UnknownKey` and `MergeConflict` query
>   their path; `MissingKey`, `ParseError`, `IoError` and `UnknownFormat` return
>   `None`, as does an untracked layer.
> - `MissingKey` cannot name a file: no source provides the key. Parse errors
>   happen before a `Config` exists, so the lookup cannot help there; `FileSource`
>   prefixes the path into `ParseError` instead, which `reference/errors.md`
>   already allows.
> - Stage and exit-code mapping stay in the application. The library returns an
>   `Origin` (data), not a sentence.
>
> Cost: the default message still has no origin; callers must make one lookup
> call. Structured positions for parse errors (line / column / byte offset) and
> per-node positions for value errors are not part of this decision; they remain
> on the roadmap.

## 21. Parse error positions are a field, the file label stays in the message

Status: active | Affects: reference/errors.md, design/sources.md, plan/roadmap.md

> **2026-11: The structured-parse-errors item on the roadmap. `catch` had to
> parse the message text to find a line number, and each format embedded its
> own shape (`line N:` in INI / `.env`, `at line L, column C` in JSON).**
>
> - `ParseError(String)` becomes `ParseError(String, SourcePosition?)` — a
>   breaking change to `ConfigError` taken once before 1.0. `SourcePosition` is
>   `Text(line, column?)` (both 1-based) or `Bytes(offset)` (0-based). The
>   column is optional because INI / `.env` are line-granular; inventing a
>   column would send editors to the wrong character.
> - `Show` renders the position between `parse error` and the message: four
>   shapes, and a `None` position keeps the old `parse error: ...` text.
> - Coverage follows the parsers. XML (`SourceSpan` start) and YAML (`Marker`)
>   lift the structured position their parsers already return. INI and `.env`
>   report the line only. JSON extracts line/column from `@json`'s stable `Show`
>   text — the stdlib `ParseError` is abstract outside its package, so its
>   variants cannot be destructured — and degrades to `None` when the text does
>   not match. TOML and CBOR stay position-less until their upstreams expose
>   locations.
> - The `At(label, error)` wrapper the sketch left open is not added:
>   `FileSource` keeps prefixing `file '<path>': ` into the message and passes
>   the position field through untouched. One wrapping convention beats two,
>   and decision #19 already fixed where labels live.
> - Positions exist only where the format's parser saw the text; errors found
>   after parsing (integer range, literal inference, extraction) have no span.
>
> Cost: every `ParseError` constructor and pattern gained a field, breaking
> pattern matches across the module boundary (0.3.0); INI / `.env` messages
> lost their `line N: ` prefix, so callers matching on message text will
> notice.

## 22. Positions live on the site, formats fill what they can

Status: active | Affects: design/source-map.md, design/sources.md, reference/errors.md, plan/roadmap.md

> **2026-11: The last core follow-up — value errors (`TypeMismatch`,
> `InvalidValue`, `UnknownKey`) name the key but not the spot in the text.
> The position must be recorded per node at parse time and survive the merge.**
>
> - The position table rides on the layer's `OriginSite`, not on `Value` or
>   `Layer`: after a merge the winner's site is the only surviving per-layer
>   object, so a lookup through it answers for the winning layer with zero
>   merge logic. `EnvSite` / `CliSite` already held per-layer `path → name`
>   tables keyed by `KeyPath::to_string()`; this is the same pattern.
> - `OriginSite` gains a defaulted `position(KeyPath) -> SourcePosition?`
>   (`None` by default) and `Format` gains defaulted `positions(bytes)` /
>   `positions_path(path, bytes)` returning a map (empty by default). No
>   existing implementor breaks; TOML / YAML / CBOR stay empty until their
>   upstreams expose per-node locations, the same contract as parse-error
>   positions in #21.
> - Queries mirror the origin API: `Config::position_of` / `position_at`
>   resolve through `origin_at`, `position_of_error(cfg, error)` reuses the
>   origin variant table, and `ParseError` gives `None` here — its position
>   already travels inside the error. `Show` text is unchanged; positions are
>   a lookup, per #19.
> - Keys are dot-joined `KeyPath::to_string()` strings with numeric segments
>   for array elements (`servers.0.host`), matching the paths `Getter::list`
>   synthesizes; `get_at` cannot traverse arrays but the map is a plain string
>   match. Sources parse twice (decode, then positions) — the price for not
>   changing `decode`'s signature.
> - The JSON side scan re-walks the (already valid) text tracking structure
>   only, decoding key escapes so map keys match the tree; duplicate keys
>   last-win like the tree.
>
> Cost: implementing formats parse twice per collect; a raw key containing a
> dot stays ambiguous in dotted form (same as environment variable names);
> losing layers' positions vanish on merge, like origins.
