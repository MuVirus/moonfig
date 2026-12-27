# Validation

> Validation surface. Status: `full` / `partial` / `planned`. Acceptance:
> [validate-api](../validate-api.md).

## Rules

- **`Rule::int_range`**
  - Status: full
  - Integer range check.
- **`Rule::string_len`**
  - Status: full
  - String length check.
- **`Rule::one_of`**
  - Status: full
  - Value must be one of a set.
- **`Rule::allowed_keys`**
  - Status: full
  - Rejects unknown keys under a path.
- **`Rule::custom`**
  - Status: full
  - Caller-supplied predicate.

## Severity and diagnostics

- **Severity error / warning**
  - Status: full
  - `with_severity`
- **`diagnose` listing**
  - Status: full
  - Warnings surface only here.

## Struct and spec

- **Struct `Validate`**
  - Status: full
  - `get_struct_validated`
- **Option spec → rules / defaults / docs**
  - Status: full
  - `Spec`
- **Unknown-key check**
  - Status: full
  - `Spec::unknown_keys`
