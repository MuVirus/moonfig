# Capabilities

> What moonfig supports today, and where each part lives. Signatures are in
> `reference/*-api.md`; the reasoning is in `design/`; planned items and their
> acceptance are in [plan/roadmap.md](../plan/roadmap.md#future-directions).
> For every `full` item the `Where` link is also its acceptance reference; the
> tests live next to those packages.

## Status

- **full** — implemented, tested, documented.
- **partial** — implemented with a stated boundary.
- **planned** — not implemented yet; tracked on the roadmap.

## Core model and merge

- **Layered multi-source merge**
  - Status: full
  - Where: [source-api](source-api.md), [design §2](../design/README.md#2-merge)
- **Merge rules and per-key list strategy**
  - Status: full
  - Where: [core-api](core-api.md), [design §2](../design/README.md#2-merge)
- **Origin tracking (`origin_of` / `origins` / `origin_of_error`)**
  - Status: full
  - Where: [core-api](core-api.md)
- **Parse-error positions and per-node positions**
  - Status: full
  - Where: [core-api](core-api.md), [source-map](../design/source-map.md)
- **Zero-dependency core; native / wasm / js**
  - Status: full
  - Where: [design §1](../design/README.md#1-core-types)

## Formats and sources

- **Formats: JSON / INI / `.env` / TOML / YAML / XML / CBOR**
  - Status: full
  - Where: [source-api](source-api.md)
- **Environment-variable source**
  - Status: full
  - Where: [source-api](source-api.md)
- **Command-line source (styles, short/long, arrays, positionals, hyphens)**
  - Status: full
  - Where: [source-api](source-api.md), [cli-args](../design/cli-args.md)
- **Remote sources (HTTP, KV, cloud)**
  - Status: partial
  - Where: [source-api](source-api.md) — Tier 1 HTTP file source: `RemoteSource` + `FileFetcher` + `moonfig-http` (`async/http`, end-to-end tested); KV/cloud, watch pending

## Extraction, validation and specs

- **Typed extraction: `FromConfig`, serde, `derive(FromJson)`**
  - Status: full
  - Where: [extract-api](extract-api.md)
- **Validation, severity and diagnostics**
  - Status: full
  - Where: [validate-api](validate-api.md)
- **Option spec and Markdown generation**
  - Status: full
  - Where: [validate-api](validate-api.md), [spec](../design/spec.md)
- **Script / quick API and spec-driven CLI help**
  - Status: full
  - Where: [quick-api](quick-api.md), [cli-args](../design/cli-args.md)

## Runtime and composition

- **Hot reload (polling)**
  - Status: partial
  - Where: [runtime-api](runtime-api.md) — polls any re-readable source (file, remote); no OS file events
- **Encryption / secret storage**
  - Status: full
  - Where: [secrets-api](secrets-api.md) — `moonfig-secrets`: seal / unseal, `SecretSource`, redaction
- **Value interpolation (`${path}` / `${env:VAR}`)**
  - Status: full
  - Where: [core-api](core-api.md#interpolation)
- **Include / composition and profiles**
  - Status: partial
  - Where: [source-api](source-api.md) `include_config` (file, same format, non-recursive); profiles via [core-api](core-api.md#config-and-getters)
- **Write-back (Config → JSON/TOML/YAML)**
  - Status: partial
  - Where: [core-api](core-api.md#value) — JSON / TOML / YAML text; Bytes as an integer array (data kept, not type-reversible)
- **Async / concurrent read access**
  - Status: planned
  - Where: [roadmap](../plan/roadmap.md#future-directions)
