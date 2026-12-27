# 校验

> 校验功能面。状态：`full` / `partial` / `planned`。验收：
> [validate-api](../validate-api.zh.md)。

## 规则

- **`Rule::int_range`**
  - 状态：full
  - 整数范围检查。
- **`Rule::string_len`**
  - 状态：full
  - 字符串长度检查。
- **`Rule::one_of`**
  - 状态：full
  - 值必须属于给定集合。
- **`Rule::allowed_keys`**
  - 状态：full
  - 拒绝路径下的未知键。
- **`Rule::custom`**
  - 状态：full
  - 调用方提供的判定函数。

## 级别与诊断

- **级别 error / warning**
  - 状态：full
  - `with_severity`
- **`diagnose` 列表**
  - 状态：full
  - 警告只在这里出现。

## 结构体与规格

- **结构体 `Validate`**
  - 状态：full
  - `get_struct_validated`
- **选项规格 → 规则 / 默认值 / 文档**
  - 状态：full
  - `Spec`
- **未知键检查**
  - 状态：full
  - `Spec::unknown_keys`
