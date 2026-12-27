# quick API 与规格

> 脚本 / CLI 易用性功能面。状态：`full` / `partial` / `planned`。验收：
> [quick-api](../quick-api.zh.md)。

## 规格与 CLI

- **`Spec` 驱动 CLI 解析**
  - 状态：full
  - `CliSource::from_spec`
- **`--help` 来自 `Spec`**
  - 状态：full
  - `Spec::to_cli_help`
- **`--version`**
  - 状态：full
  - `quick::load_versioned`
- **环境变量帮助**
  - 状态：full
  - `Spec::to_env_help`
- **短选项来自 `Spec`**
  - 状态：full
  - `OptionSpec::with_short`

## 一次调用加载

- **args + env + 默认值 + 校验 一次完成**
  - 状态：full
  - `quick::load` / `load_with_env`

## 示例

- **可运行的 moonx 一行示例**
  - 状态：planned
  - 只有文档用法。
