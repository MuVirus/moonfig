# Errors and positions

> Error and source-position surface. Status: `full` / `partial` / `planned`.
> Acceptance: [errors](../errors.md).

## Error model

- **`ConfigError` variants**
  - Status: full
  - Nine variants.
- **Key + expected + actual message**
  - Status: full
  - `Show` text.
- **Parse-error position**
  - Status: partial
  - JSON records it.
- **Unknown key / variant mapping**
  - Status: full
  - From serde and validation.

## Lookups and diagnostics

- **`origin_of_error` lookup**
  - Status: full
  - Source behind an error.
- **`position_of_error` lookup**
  - Status: partial
  - Only position-recording formats.
- **Structured `Diagnostic`**
  - Status: full
  - Error + severity.
