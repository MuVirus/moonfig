# 功能面 —— profile 与 include

> 组合功能面：profile 与文件 include。状态：`full` / `partial` / `planned`。

## 功能面

| 项 | 状态 | 说明 |
|---|---|---|
| `profiles.<name>` 覆盖 | full | `with_profile` |
| 应用后删掉 `profiles` | full | 结果里移除 |
| include 为字符串 | full | `include_config` |
| include 为数组 | full | 合并到主文件之下 |
| 同格式 include | full | include 用同一个 `Format` 解析 |
| 递归 include | planned | — |
| 来自文件的 profile | planned | — |
| 混合格式 include | planned | — |
