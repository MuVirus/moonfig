# 功能面 —— 命令行

> 命令行功能面。状态：`full` / `partial` / `planned`。

## 功能面

| 项 | 状态 | 说明 |
|---|---|---|
| 取值风格 `Equals` | full | `--key=value` |
| 取值风格 `Separate` | full | `--key value` |
| 短选项取值 | full | `-p=value`，需登记 |
| 短开关连写 | full | `-vq` |
| 长开关 | full | `--debug` / `--no-debug` |
| 数组（重复） | full | `with_array` 声明 |
| 位置参数 | full | `with_positional(index, key)` |
| 负数值 | full | `with_hyphen_values` |
| `--` 终止符 | full | 之后全算位置参数 |
| 标量 / 层级冲突 | full | 抛 `ParseError` |
| 由 `Spec` 登记 | full | `quick` + `CliSource::from_spec` |
