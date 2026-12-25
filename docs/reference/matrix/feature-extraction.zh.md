# 功能面 —— 结构体提取

> 提取功能面。状态：`full` / `partial` / `planned`，标 `experimental` 的为实验性。

## 功能面

| 项 | 状态 | 说明 |
|---|---|---|
| `FromConfig` + `Getter`（默认） | full | 手写读取器 |
| `Getter` 的 `*_or` / `opt_*` | full | 默认值与可选 |
| 集合（`strings` / `ints` / `floats` / `bools` / `structs`） | full | 错误带下标路径 |
| 嵌套结构体 | full | `nested` / `structs` |
| serde_bridge | full | 数值、seq、map |
| `derive(FromJson)` | experimental | 带 `#alert(experimental)` |
| 错误带完整键 | full | `ConfigError` |
