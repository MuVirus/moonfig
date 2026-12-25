# Capabilities

> What moonfig supports today, and where each part lives. Signatures are in
> `reference/*-api.md`; the reasoning is in `design/`; planned items and their
> acceptance are in [plan/roadmap.md](../plan/roadmap.md#future-directions).
> For every `full` row the `Where` link is also its acceptance reference; the tests live next to those packages.

## Status

- **full** — implemented, tested, documented.
- **partial** — implemented with a stated boundary.
- **planned** — not implemented yet; tracked on the roadmap.

## Matrix

| Capability | Status | Where |
|---|---|---|
| Layered multi-source merge | full | [source-api](source-api.md), [design §2](../design/README.md#2-merge) |
| Merge rules and per-key list strategy | full | [core-api](core-api.md), [design §2](../design/README.md#2-merge) |
| Formats: JSON / INI / `.env` / TOML / YAML / XML / CBOR | full | [source-api](source-api.md) |
| Environment-variable source | full | [source-api](source-api.md) |
| Command-line source (styles, short/long, arrays, positionals, hyphens) | full | [source-api](source-api.md), [cli-args](../design/cli-args.md) |
| Typed extraction: `FromConfig`, serde, `derive(FromJson)` | full | [extract-api](extract-api.md) |
| Validation, severity and diagnostics | full | [validate-api](validate-api.md) |
| Option spec and Markdown generation | full | [validate-api](validate-api.md), [spec](../design/spec.md) |
| Origin tracking (`origin_of` / `origins` / `origin_of_error`) | full | [core-api](core-api.md) |
| Parse-error positions and per-node positions | full | [core-api](core-api.md), [source-map](../design/source-map.md) |
| Zero-dependency core; native / wasm / js | full | [design §1](../design/README.md#1-core-types) |
| Hot reload (polling) | partial | [runtime-api](runtime-api.md) — polls any re-readable source (file, remote); no OS file events |
| Remote sources (HTTP, KV, cloud) | partial | [source-api](source-api.md) — `RemoteSource` + `FileFetcher` + HTTP-semantics `HttpFetcher`; raw transport, KV/cloud, watch pending |
| Encryption / secret storage | planned | [roadmap](../plan/roadmap.md#future-directions) |
| Value interpolation (`${path}` / `${env:VAR}`) | full | [core-api](core-api.md#interpolation) |
| Include / composition and profiles | partial | [source-api](source-api.md) `include_config` (file, same format, non-recursive); profiles via [core-api](core-api.md#config-and-getters) |
| Write-back (Config → JSON/TOML/YAML) | partial | [core-api](core-api.md#value) — JSON / TOML / YAML text; Bytes as an integer array (data kept, not type-reversible) |
| Script / quick API and spec-driven CLI help | full | [quick-api](quick-api.md), [cli-args](../design/cli-args.md) |
| Async / concurrent read access | planned | [roadmap](../plan/roadmap.md#future-directions) |
