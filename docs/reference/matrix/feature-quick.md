# Feature — quick API and spec

> Script/CLI ergonomics surface. Status: `full` / `partial` / `planned`.

## Surface

| Item | Status | Notes |
|---|---|---|
| `Spec` drives CLI parsing | full | `CliSource::from_spec` |
| `--help` from `Spec` | full | `Spec::to_cli_help` |
| `--version` | full | `quick::load_versioned` |
| Environment help | full | `Spec::to_env_help` |
| One call: args + env + defaults + validate | full | `quick::load` / `load_with_env` |
| Short options from `Spec` | full | `OptionSpec::with_short` |
| Runnable moonx one-liner example | planned | documented usage only |
