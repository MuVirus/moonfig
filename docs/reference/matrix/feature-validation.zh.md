# 功能面 —— 校验

> 校验功能面。状态：`full` / `partial` / `planned`。

## 功能面

| 项 | 状态 | 说明 |
|---|---|---|
| `Rule::int_range` | full | — |
| `Rule::string_len` | full | — |
| `Rule::one_of` | full | — |
| `Rule::allowed_keys` | full | — |
| `Rule::custom` | full | — |
| 级别 error / warning | full | `with_severity` |
| `diagnose` 列表 | full | 警告只在这里出现 |
| 结构体 `Validate` | full | `get_struct_validated` |
| 选项规格 → 规则 / 默认 / 文档 | full | `Spec` |
| 未知键检查 | full | `Spec::unknown_keys` |
