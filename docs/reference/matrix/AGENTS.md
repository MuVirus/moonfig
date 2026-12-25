# feature-surface matrices guide

Second-level matrices, one file per feature. Each lists concrete items and their
status. Keep a row per concrete item (a format, an option style, a backend).

## Files

- [`index.md`](index.md) — the matrix index and status legend
- [`feature-formats.md`](feature-formats.md) — per-format read/write/positions/bytes
- [`feature-sources.md`](feature-sources.md) — file, env, cli, memory sources, detection
- [`feature-cli.md`](feature-cli.md) — value styles, short/long, arrays, positionals, hyphens
- [`feature-extraction.md`](feature-extraction.md) — FromConfig, serde, derive(FromJson)
- [`feature-validation.md`](feature-validation.md) — rule kinds, severity, diagnose, spec
- [`feature-remote.md`](feature-remote.md) — protocols, clients, backends, auth, cache, watch
- [`feature-interpolation.md`](feature-interpolation.md) — `${path}` / `${env:VAR}` interpolation
- [`feature-profiles.md`](feature-profiles.md) — profiles and file include
- [`feature-writeback.md`](feature-writeback.md) — serializing a value back to text
- [`feature-hot-reload.md`](feature-hot-reload.md) — polling reload surface
- [`feature-errors.md`](feature-errors.md) — error variants and source positions
- [`feature-quick.md`](feature-quick.md) — quick API and spec-driven CLI

## Rules

- One row per concrete item; status is `full` / `partial` / `planned`.
- Link the acceptance source (test or doc) when the row is `full`.
- Keep the index in `index.md` in sync when a matrix is added or split.
- Anonymized practice only: do not name other projects or compare them by name.
