# 功能面 —— 错误与位置

> 错误与源码位置功能面。状态：`full` / `partial` / `planned`。

## 功能面

| 项 | 状态 | 说明 |
|---|---|---|
| `ConfigError` 变体 | full | 九个变体 |
| 键 + 期望 + 实际 | full | `Show` 文案 |
| `origin_of_error` 查询 | full | 错误背后的来源 |
| `position_of_error` 查询 | partial | 仅记录位置的格式 |
| 解析错误位置 | partial | JSON 记录 |
| 未知键 / 变体映射 | full | 来自 serde 与校验 |
| 结构化 `Diagnostic` | full | 错误 + 级别 |
