# 提取 API

> 把 `Value` 子树读进结构体的查找表：`FromConfig` + `Getter`、serde 桥接，以及实验性的
> `derive(FromJson)` 适配器。取舍见 [from_config.md](../design/from_config.zh.md) 和
> [extract.md](../design/extract.zh.md)；签名以 `.mbti` 为准。

## FromConfig

| 项 | 形状 |
|---|---|
| Trait | `pub(open) trait FromConfig { fn from_config(get : Getter) -> Self raise ConfigError }` |
| 入口 | `Config::get_struct(path)`、`Config::get_struct_validated(path)`、`Value::to_struct` |
| 标签 | 在调用点写；没有反射，即使标签等于字段名也要显式写一遍 |

## Getter 家族

| 方法 | 行为 |
|---|---|
| `string` / `bool` / `int` / `int32` / `uint64` / `float` / `float_strict` / `bytes` | 必填；缺失 → `MissingKey`，类型不符 → `TypeMismatch` |
| `*_or` | 缺失用默认值；键存在但类型不符仍报错 |
| `opt_*` | 缺失或 `null` → `None`；类型不符仍报错 |
| `strings` / `ints` / `floats` / `bools` / `structs` | 元素错误带下标路径（`server.tags.1`） |
| `nested` | 子 Getter 补标签前缀；嵌套结构体递归 |
| `value` / `opt_value` | 直接取原始 `Value` 的逃生口 |
| `field_path` | 标签的完整点号路径；不读值 |

## serde 桥接

| 项 | 形状 |
|---|---|
| 整棵树 | `@serde_bridge.extract_serde(value)` |
| 按键 | `@serde_bridge.extract_serde_from(cfg, path)` |
| 字段级 | `@serde_bridge.serde_field(get, label)`——在 `FromConfig` 里委托单个字段 |

## derive(FromJson)（实验性）

| 项 | 形状 |
|---|---|
| 入口 | `extract(v)`、`extract_from(cfg, path)`、`extract_validated_from(cfg, path)` |
| 约束 | `T : FromJson`（带校验的入口再加 `Validate`） |
| 字段级 | `@jsonfmt.json_field(get, label)` |
| 说明 | 带 `#alert(experimental, ...)`；用 `warnings = "-alert_experimental"` 关掉 |
