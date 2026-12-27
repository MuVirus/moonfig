# 结构体提取

> 提取功能面。状态：`full` / `partial` / `planned`，标记为实验性的路径用
> `experimental`。验收：[extract-api](../extract-api.zh.md)。

## 提取路径

- **`FromConfig` + `Getter`（默认）**
  - 状态：full
  - 手写字段读取器。
- **serde_bridge**
  - 状态：full
  - 数值、序列、映射。
- **`derive(FromJson)`**
  - 状态：experimental
  - 带 `#alert(experimental)`。

## Getter 功能面

- **`Getter` `*_or` / `opt_*`**
  - 状态：full
  - 默认值与可选值。
- **集合（`strings` / `ints` / `floats` / `bools` / `structs`）**
  - 状态：full
  - 错误路径带下标。
- **嵌套结构体**
  - 状态：full
  - `nested` 与 `structs`。
- **错误路径携带键**
  - 状态：full
  - `ConfigError` 带完整键路径。
