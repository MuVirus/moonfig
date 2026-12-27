# 写回

> 把 `Value` 写回文本。状态：`full` / `partial` / `planned`。验收：
> [core-api](../core-api.zh.md#value)。

## 文本格式

- **JSON 文本**
  - 状态：full
  - `Value::to_json_text`
- **TOML 文本**
  - 状态：partial
  - `to_toml_text`
- **YAML 文本**
  - 状态：partial
  - `to_yaml_text`
- **XML / INI / `.env` / CBOR 写回**
  - 状态：planned
  - 未实现。

## 值处理

- **`Bytes` 编码**
  - 状态：partial
  - 写成整数数组；不能还原类型。
- **往返相等**
  - 状态：partial
  - 标量 / 数组 / 表；不含字节。
- **稳定的键顺序**
  - 状态：partial
  - 按键映射顺序；不保证键顺序。
