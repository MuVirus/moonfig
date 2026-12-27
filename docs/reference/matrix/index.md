# Feature-surface matrices

> Second-level matrices: one file per feature, listing the concrete items it
> covers (formats, options, protocols, backends, edge cases) and their status.
> First-level domain matrices live one level up:
> [core](../capability-matrix-core.md), [sources](../capability-matrix-sources.md),
> [runtime](../capability-matrix-runtime.md).

## Matrices

| Feature | Matrix |
|---|---|
| Formats | [formats](feature-formats.md) |
| Sources | [sources](feature-sources.md) |
| Command line | [cli](feature-cli.md) |
| Struct extraction | [extraction](feature-extraction.md) |
| Validation | [validation](feature-validation.md) |
| Remote access | [remote](feature-remote.md) |
| Sensitive value encryption and redaction | [secrets](feature-secrets.md) |
| Interpolation | [interpolation](feature-interpolation.md) |
| Profiles and include | [profiles](feature-profiles.md) |
| Write-back | [writeback](feature-writeback.md) |
| Hot reload | [hot-reload](feature-hot-reload.md) |
| Errors and positions | [errors](feature-errors.md) |
| Quick API and spec | [quick](feature-quick.md) |

## Status

- `full` — implemented, tested.
- `partial` — implemented with a stated boundary.
- `planned` — not implemented yet; tracked on the roadmap.
