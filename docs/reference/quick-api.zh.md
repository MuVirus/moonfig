# Quick API

> 脚本与 CLI 的一键配置：一张 `Spec` 驱动 CLI 解析、默认值、校验和 `--help`。取舍见
> [设计 §5](../design/README.zh.md#5-能力)；签名以 `.mbti` 为准。包：`MuVirus/moonfig/quick`。

## build 与 build_with_env

| 函数 | 行为 |
|---|---|
| `build(spec, args, program_name)` | 用 `args` 构建 `Config`；`program_name=true` 跳过第 0 个；先补 `spec.defaults()` 再按 `spec.rules()` 校验。不退出。 |
| `build_with_env(spec, args, program_name, prefix)` | 同上，并把 `EnvSource::new(prefix)` 作为 CLI 之下的一层。 |

## load 与 load_with_env

| 函数 | 行为 |
|---|---|
| `load(spec)` | 读 `@env.args()`，遇 `--help` / `-h` 打印帮助并退出 0，再 `build`。 |
| `load_with_env(spec, prefix)` | 同上，再加环境变量前缀层。 |
| `load_versioned(spec, version)` | 同 `load`，并在 `--version` / `-V` 时打印 `version` 并退出 0。 |

## 用 Spec 驱动 CLI

| 项 | 行为 |
|---|---|
| `CliSource::from_spec(spec)` | 按 `Spec` 配置 `CliSource`：数组选项声明成数组，`with_short` 变为短选项，长选项无需注册。 |
| `CliSource::from_spec_args(spec, args, program_name)` | 同上，参数由调用方给出（测试用）。 |
| `Spec::to_cli_help()` | 从同一张表渲染 `--help` 文本。 |
| `Spec::to_env_help(prefix)` | 从同一张表渲染环境变量名（`PREFIX_path`）与说明。 |

## 在 moonx 脚本里

独立 `moonx` 脚本直接读自己的 argv：

```moonbit
let spec = @config.Spec::new([@config.OptionSpec::int("db.port")])
let app = @quick.load(spec)
let port = app.get_int("db.port")
```

`moonx your_script.mbtx --db.port=6543` 即可；`--help` 会列出 `Spec` 里的选项。