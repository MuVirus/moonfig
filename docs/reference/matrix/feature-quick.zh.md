# 功能面 —— quick API 与规格

> 脚本 / CLI 易用性功能面。状态：`full` / `partial` / `planned`。

## 功能面

| 项 | 状态 | 说明 |
|---|---|---|
| `Spec` 驱动 CLI | full | `CliSource::from_spec` |
| `--help` | full | `Spec::to_cli_help` |
| `--version` | full | `quick::load_versioned` |
| 环境变量帮助 | full | `Spec::to_env_help` |
| 一次搞定 args + env + 默认 + 校验 | full | `quick::load` / `load_with_env` |
| 来自 `Spec` 的短选项 | full | `OptionSpec::with_short` |
| 可运行 moonx 一行示例 | planned | 仅文档用法 |
