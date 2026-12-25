# 功能面 —— 格式

> 各格式的读 / 写 / 位置 / 边角。状态：`full` / `partial` / `planned`。

## 功能面

| 项 | 状态 | 说明 |
|---|---|---|
| JSON 读 | full | 解析 + 位置 |
| JSON 写 | full | `Value::to_json_text`；字节 → 整数数组 |
| TOML 读 | full | 走 toml 模块 |
| TOML 写 | partial | `to_toml_text`；字节 → 整数数组；null → 空串 |
| YAML 读 | full | 走 yaml 模块 |
| YAML 写 | partial | `to_yaml_text`；字节 → 整数数组 |
| XML 读 | full | 属性、CDATA、命名空间 |
| XML 写 | planned | — |
| INI 读 | full | — |
| INI 写 | planned | — |
| `.env` 读 | full | — |
| `.env` 写 | planned | — |
| CBOR 读 | full | — |
| CBOR 写 | planned | — |
| 源码位置 | partial | JSON 记录位置；其它格式暂未 |
| 大整数 | partial | JSON 通过 `Int64Text` 精确 |
| 字节串 | partial | 写成整数数组；非类型还原 |
