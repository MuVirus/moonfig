# 命令行

> 命令行功能面。状态：`full` / `partial` / `planned`。验收：
> [cli-args](../../design/cli-args.zh.md)。

## 取值风格

- **`Equals`**
  - 状态：full
  - `--key=value`
- **`Separate`**
  - 状态：full
  - `--key value`

## 选项与开关

- **带值短选项**
  - 状态：full
  - `-p=value`，需要登记。
- **组合短开关**
  - 状态：full
  - `-vq`
- **长开关**
  - 状态：full
  - `--debug` / `--no-debug`

## 数组与位置参数

- **数组（重复出现）**
  - 状态：full
  - 用 `with_array` 声明。
- **位置参数**
  - 状态：full
  - `with_positional(index, key)`。
- **负数值**
  - 状态：full
  - `with_hyphen_values`。
- **`--` 终止符**
  - 状态：full
  - 其后全部按位置参数处理。

## 错误与规格

- **标量 / 层级冲突**
  - 状态：full
  - 抛 `ParseError`。
- **由 `Spec` 注册**
  - 状态：full
  - `quick` 与 `CliSource::from_spec`。
