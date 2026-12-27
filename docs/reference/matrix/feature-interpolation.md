# Interpolation

> Value interpolation surface (`Config::expand`). Status: `full` / `partial` /
> `planned`. Acceptance: [core-api](../core-api.md#interpolation).

## References

- **`${path}` reference**
  - Status: full
  - Resolved against the merged config.
- **`${env:VAR}` via resolver**
  - Status: full
  - Core stays environment-free.
- **`${env:VAR:-default}`**
  - Status: full
  - Default when unset or no resolver.

## Expansion rules

- **Whole-string type preservation**
  - Status: full
  - `${n}` keeps Int / Bool.
- **Substring join**
  - Status: full
  - `"a-${x}-b"` → string.
- **Cycle detection**
  - Status: full
  - Raises `Interpolation`.
- **Missing reference**
  - Status: full
  - Raises `Interpolation`.
- **Embedding table / array**
  - Status: full
  - Rejected in a substring.
