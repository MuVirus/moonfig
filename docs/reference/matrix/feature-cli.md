# Feature — command line

> Command-line surface. Status: `full` / `partial` / `planned`.

## Surface

| Item | Status | Notes |
|---|---|---|
| Value style `Equals` | full | `--key=value` |
| Value style `Separate` | full | `--key value` |
| Short option with value | full | `-p=value`, registered |
| Short flag (combined) | full | `-vq` |
| Long flag | full | `--debug` / `--no-debug` |
| Arrays (repeated) | full | declared with `with_array` |
| Positionals | full | `with_positional(index, key)` |
| Negative-number values | full | `with_hyphen_values` |
| `--` terminator | full | everything after is positional |
| Scalar / level conflict | full | raises `ParseError` |
| Registered from `Spec` | full | `quick` + `CliSource::from_spec` |
