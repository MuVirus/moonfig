# profile 与 include

> 组合功能面：profile 与文件 include。状态：`full` / `partial` / `planned`。
> 验收：[core-api](../core-api.zh.md#config-与取值)、
> [source-api](../source-api.zh.md)。

## Profile

- **`profiles.<name>` 覆盖**
  - 状态：full
  - `with_profile`
- **应用后删除 `profiles`**
  - 状态：full
  - 从结果里移除。
- **从文件取 profile**
  - 状态：planned
  - 未实现。

## Include

- **字符串形式的 include**
  - 状态：full
  - `include_config`
- **数组形式的 include**
  - 状态：full
  - 合并到主文件之下。
- **同格式 include**
  - 状态：full
  - include 用同一个 `Format` 解析。
- **递归 include**
  - 状态：planned
  - 未实现。
- **混合格式 include**
  - 状态：planned
  - 未实现。
