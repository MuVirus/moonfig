# 功能面 —— 写回

> 把 `Value` 序列化回文本。状态：`full` / `partial` / `planned`。

## 功能面

| 项 | 状态 | 说明 |
|---|---|---|
| JSON 文本 | full | `Value::to_json_text` |
| TOML 文本 | partial | `to_toml_text` |
| YAML 文本 | partial | `to_yaml_text` |
| `Bytes` 编码 | partial | 写成整数数组（非类型还原） |
| 往返相等 | partial | 标量/数组/表；字节不行 |
| 键顺序 | 不保证 | Map 顺序 |
| XML / INI / `.env` / CBOR 写 | planned | — |
