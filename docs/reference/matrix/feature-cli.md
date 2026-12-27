# Command line

> Command-line surface. Status: `full` / `partial` / `planned`. Acceptance:
> [cli-args](../../design/cli-args.md).

## Value styles

- **`Equals`**
  - Status: full
  - `--key=value`
- **`Separate`**
  - Status: full
  - `--key value`

## Options and flags

- **Short option with value**
  - Status: full
  - `-p=value`, must be registered.
- **Short flag (combined)**
  - Status: full
  - `-vq`
- **Long flag**
  - Status: full
  - `--debug` / `--no-debug`

## Arrays and positionals

- **Arrays (repeated)**
  - Status: full
  - Declared with `with_array`.
- **Positionals**
  - Status: full
  - `with_positional(index, key)`.
- **Negative-number values**
  - Status: full
  - `with_hyphen_values`.
- **`--` terminator**
  - Status: full
  - Everything after it is positional.

## Errors and spec

- **Scalar / level conflict**
  - Status: full
  - Raises `ParseError`.
- **Registered from `Spec`**
  - Status: full
  - `quick` and `CliSource::from_spec`.
