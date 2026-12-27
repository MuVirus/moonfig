# reference guide

Reference pages are lookup tables, not narrative. They give one authoritative place for concrete shapes that many documents would otherwise copy.

## Files

- [`README.md`](README.md) — what this directory is for and the table template
- [`errors.md`](errors.md) — every `ConfigError` variant: fields, trigger conditions, exact message text
- [`capabilities.md`](capabilities.md) — what moonfig supports today, with status and where it lives
- [`capability-matrix-core.md`](capability-matrix-core.md) — alignment matrix: data model and read path
- [`capability-matrix-sources.md`](capability-matrix-sources.md) — alignment matrix: sources, formats, remote access
- [`capability-matrix-runtime.md`](capability-matrix-runtime.md) — alignment matrix: runtime, quality, platform
- [`matrix/`](matrix/index.md) — per-feature surface matrices (formats, sources, cli, extraction, validation, remote, ...)
- [`quick-api.md`](quick-api.md) — one-call `load` / `build` driven by a `Spec`, plus `CliSource::from_spec`
- [`core-api.md`](core-api.md) — `Value`, merge, `Config` and getters, origin and position queries
- [`source-api.md`](source-api.md) — Source / Format / Locator / OriginSite, the six sources, detection
- [`secrets-api.md`](secrets-api.md) — `SecretKey`, sealing / unsealing, `SecretSource`, redaction
- [`extract-api.md`](extract-api.md) — `FromConfig` + `Getter`, serde, experimental `derive(FromJson)`
- [`validate-api.md`](validate-api.md) — `Rule`, `Validate`, diagnostics, `OptionSpec` / `Spec`
- [`runtime-api.md`](runtime-api.md) — `build_live`, `LiveConfig`, `Watcher`

## Rules

- Keep one concrete object per page: an error type, an API signature table, an environment variable list.
- A reference page is normative for the object it describes; the implementation in code is the other half of the pair. Link to the code instead of repeating implementation details.
- Every row must be usable without reading the surrounding prose: name the case, the fields, the trigger and the output.
- Capability views (`capabilities.md`, `capability-matrix-*.md`) follow the feature-surface layout: section headings, `- **Name**`, nested sub-list with status first, no forced table.
- When the code changes, update the reference page in the same change; other documents link here instead of copying the table.
- Register new files in this file.
