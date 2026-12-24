# Quick API

> One-call config for scripts and CLIs: a `Spec` drives CLI parsing, defaults,
> validation and `--help`. Rationale is in [design §5](../design/README.md#5-capabilities);
> signatures follow `.mbti`. Package: `MuVirus/moonfig/quick`.

## build and build_with_env

| Function | Behaviour |
|---|---|
| `build(spec, args, program_name)` | Build a `Config` from `args`; `program_name=true` skips element 0; applies `spec.defaults()` then validates `spec.rules()`. No exit. |
| `build_with_env(spec, args, program_name, prefix)` | Same, plus `EnvSource::new(prefix)` as a layer below the CLI. |

## load and load_with_env

| Function | Behaviour |
|---|---|
| `load(spec)` | Read `@env.args()`, print help and exit 0 on `--help` / `-h`, then `build`. |
| `load_with_env(spec, prefix)` | Same, plus the environment prefix layer. |
| `load_versioned(spec, version)` | Same as `load`, and print `version` and exit 0 on `--version` / `-V`. |

## Driving the CLI from a Spec

| Item | Behaviour |
|---|---|
| `CliSource::from_spec(spec)` | Configure a `CliSource` from a `Spec`: array options are declared as arrays, `with_short` becomes a short option, and long options need no registration. |
| `CliSource::from_spec_args(spec, args, program_name)` | Same, with caller-supplied args (used in tests). |
| `Spec::to_cli_help()` | Render the `--help` lines from the same table. |
| `Spec::to_env_help(prefix)` | Render env-var names (`PREFIX_path`) and help from the same table. |

## In a moonx script

A standalone `moonx` script reads its own argv:

```moonbit
let spec = @config.Spec::new([@config.OptionSpec::int("db.port")])
let app = @quick.load(spec)
let port = app.get_int("db.port")
```

Run `moonx your_script.mbtx --db.port=6543`; `--help` prints the options from the `Spec`.