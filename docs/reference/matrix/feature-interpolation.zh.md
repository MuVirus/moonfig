# 功能面 —— 值插值

> 值插值功能面（`Config::expand`）。状态：`full` / `partial` / `planned`。

## 功能面

| 项 | 状态 | 说明 |
|---|---|---|
| `${path}` 引用 | full | 对合并后的配置解析 |
| `${env:VAR}`（resolver） | full | core 不依赖环境 |
| `${env:VAR:-default}` | full | 未设置或无 resolver 时用默认 |
| 整串保留类型 | full | `${n}` 保留 Int/Bool |
| 子串拼接 | full | `"a-${x}-b"` → 字符串 |
| 成环检测 | full | 报 `Interpolation` |
| 引用缺失 | full | 报 `Interpolation` |
| 内嵌表/数组 | full | 子串里被拒绝 |
