# Quick API and spec

> Script / CLI ergonomics surface. Status: `full` / `partial` / `planned`.
> Acceptance: [quick-api](../quick-api.md).

## Spec and CLI

- **`Spec` drives CLI parsing**
  - Status: full
  - `CliSource::from_spec`
- **`--help` from `Spec`**
  - Status: full
  - `Spec::to_cli_help`
- **`--version`**
  - Status: full
  - `quick::load_versioned`
- **Environment help**
  - Status: full
  - `Spec::to_env_help`
- **Short options from `Spec`**
  - Status: full
  - `OptionSpec::with_short`

## One-call loading

- **Args + env + defaults + validate in one call**
  - Status: full
  - `quick::load` / `load_with_env`

## Examples

- **Runnable moonx one-liner example**
  - Status: planned
  - Documented usage only.
