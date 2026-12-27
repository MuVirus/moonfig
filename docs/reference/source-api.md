# Source and format API

> Lookup for the Source / Format interfaces, the six sources, origin tracking and
> format detection. Rationale is in [sources.md](../design/sources.md) and
> [format-detect.md](../design/format-detect.md); signatures follow `.mbti`.

## Source and Layer

| Item | Shape |
|---|---|
| `Source` | `fn collect(Self) -> Layer raise ConfigError`; `fn kind(Self) -> SourceKind = _` (default `Custom`); `fn raw_locator(Self) -> &Locator? = _` (default `None`) |
| `Layer` | `value : Value`, `origin : &OriginSite?` |
| `Config::add` | accepts any `Source`; merges in insertion order by default |

## Format

| Item | Shape |
|---|---|
| `Format` | `decode(bytes) -> Value`; `decode_path(path, bytes) -> Value` |
| Self-description | `suffixes() -> Array[String]`, `sniff(bytes) -> Bool`, both with defaults |
| Positions | `positions(bytes)` / `positions_path(path, bytes) -> Map[String, SourcePosition]`, empty by default |

## Origin tracking

| Item | Shape |
|---|---|
| `SourceKind` | `Memory`, `File`, `Env`, `Cli`, `Custom` |
| `OriginSite` | `kind(Self) -> SourceKind`; `describe(Self, KeyPath) -> String`; `locator(Self) -> &Locator?` (default `None`); `position(Self, KeyPath) -> SourcePosition?` (default `None`) |
| `Locator` | `read(Self) -> Bytes raise ConfigError` |
| `Origin` | `kind()`, `label()`, `path()`, `locator()`, `site()`, `position()` |

## The six sources

| Source | Constructor |
|---|---|
| `MemorySource` | `MemorySource::new(value)` — defaults and merge-rule tests |
| `StringSource` | `StringSource::new(text, format)` |
| `BytesSource` | `BytesSource::new(bytes, format)` |
| `FileSource` | `FileSource::new(path, format)`, `FileSource::auto(path)` (detect) |
| `EnvSource` | read a prefix; `.with_separator("_")` opts into nesting |
| `CliSource` | `new()` / `from_args`; `with_value_style`, `with_short_option`, `with_short_flag`, `with_long_flag`, `with_array`, `with_positional`, `with_hyphen_values` |

In `file_source`, `include_config(path, format)` composes a file with its `include` list: includes merge as a lower layer, the main file overrides, same format, non-recursive.

`remote_source` provides `RemoteSource(url, format, fetcher)` with an ETag condition cache and retries: a `Fetcher` returns a `FetchResponse` (bytes + etag + not_modified), the `Format` parses it, and the origin reports `url:<url>@<etag>` when the response carried a revision (`url:<url>` otherwise). A sync transport that reads a local mirror is `file_source::FileFetcher`. The optional native module `moonfig-http` provides `fetch_http` / `load_http_value` on `moonbitlang/async/http` (GET / If-None-Match / 304 / ETag, auth headers via `headers`, optional `timeout_ms`); `classify` is the pure response-mapping function. `http_source` also carries the injected-transport `HttpFetcher` and the HTTP/1.1 wire `SocketTransport` over an injected `Connector`. Auth is headers on the fetcher.

## Format detection

| Item | Shape |
|---|---|
| `Detector::new(candidates)` | normalizes suffixes, rejects duplicate suffixes, detects by content in candidate order |
| Used as a `Format` | `StringSource` / `BytesSource` hand it bytes; `FileSource::auto` hands it path + bytes |
