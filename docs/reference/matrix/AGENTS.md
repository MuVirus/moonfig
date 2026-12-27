# feature-surface pages guide

Second-level feature-surface pages, one file per coarse feature. Each lists
concrete items and their status. The page title is the feature name only (no
`Feature —` prefix).

## Files

- [`index.md`](index.md) — the index and status legend
- [`feature-formats.md`](feature-formats.md) — per-format read / write / positions / edge behavior
- [`feature-sources.md`](feature-sources.md) — file, env, cli, memory sources, detection
- [`feature-cli.md`](feature-cli.md) — value styles, short/long, arrays, positionals, hyphens
- [`feature-extraction.md`](feature-extraction.md) — FromConfig, serde, derive(FromJson)
- [`feature-validation.md`](feature-validation.md) — rule kinds, severity, diagnose, spec
- [`feature-remote.md`](feature-remote.md) — protocols, clients, backends, auth, cache, watch
- [`feature-secrets.md`](feature-secrets.md) — sensitive value encryption and redaction: algorithms, token format, key sources, redaction
- [`feature-interpolation.md`](feature-interpolation.md) — `${path}` / `${env:VAR}` interpolation
- [`feature-profiles.md`](feature-profiles.md) — profiles and file include
- [`feature-writeback.md`](feature-writeback.md) — serializing a value back to text
- [`feature-hot-reload.md`](feature-hot-reload.md) — polling reload surface
- [`feature-errors.md`](feature-errors.md) — error variants and source positions
- [`feature-quick.md`](feature-quick.md) — quick API and spec-driven CLI

## Rules

- Layout: group concrete items under section headings; no `Dimension` column, no forced table.
- Item: `- **Name**`, naming one specific thing (algorithm, format, constructor, option, backend), never a generic category; another item of the same kind is another entry under the same heading.
- Details: nested sub-list under the item; first line `Status: full|partial|planned` (or `experimental`), then one fact per line.
- Scope: a page expands one coarse roadmap item into concrete items; the roadmap item links it, and a page shared by related items must clearly cover each. `full` items link their acceptance source.
- Keep `index.md` in sync; anonymized practice only.
