# 错误与位置

> 错误与源码位置功能面。状态：`full` / `partial` / `planned`。验收：
> [errors](../errors.zh.md)。

## 错误模型

- **`ConfigError` 变体**
  - 状态：full
  - 九个变体。
- **带键 + 期望 + 实际的消息**
  - 状态：full
  - `Show` 文本。
- **解析错误位置**
  - 状态：partial
  - JSON 记录位置。
- **未知键 / 变体映射**
  - 状态：full
  - 来自 serde 与校验。

## 查询与诊断

- **`origin_of_error` 查询**
  - 状态：full
  - 错误背后的来源。
- **`position_of_error` 查询**
  - 状态：partial
  - 只有记录位置的格式。
- **结构化 `Diagnostic`**
  - 状态：full
  - 错误 + 级别。
