# 核心 API

> 核心数据模型的查找表——`Value` 树、合并、以及 `Config` 对象。取舍见 [README.md](../design/README.zh.md)；
> 签名以 `.mbti` 为准。完整可运行代码见 [`examples/`](../../examples/README.md)。

## Value

| 项 | 形状 |
|---|---|
| `ValueKind` | `Null`、`Bool`、`Int(Int64)`、`Float(Double)`、`Str`、`Bytes`、`Array`、`Table(Map[String, Value])` |
| `Value` | `kind : ValueKind`，外加私有的 `origin : &OriginSite?` |
| 构造器 | `Value::null()`、`Value::bool`、`Value::int`（Int64）、`Value::float`、`Value::string`、`Value::bytes`、`Value::array`、`Value::table` |
| `Value::from_literal` | `fn from_literal(StringView) -> Value raise ConfigError`——把字面文本猜成 Bool / Int64 / Float / 字符串 |
| `to_json_text()` | 把 `Value` 渲染成 JSON 文本（Bytes → `null`；键顺序不保证） |

## 合并

| 项 | 行为 |
|---|---|
| `merge` | `fn merge(base : Value, over : Value) -> Value` |
| 规则 | 两侧都是 `Table` → 逐 key 递归；否则 `over` 覆盖；数组整体替换，除非声明了策略 |
| `MergeStrategy` | `Replace`（默认）、`Append`、`Union`；用 `Config::with_strategy(path, strategy)` 按键声明 |
| `MergeRule` | `LastWins`（默认）、`FirstWins`、`ByKind(Array[SourceKind])`、`Custom(fn)` |

## Config 与取值

| 项 | 行为 |
|---|---|
| 构造 | `Config::new()`、`.add(source)`、`.build()`、`.build_live()` |
| `with_profile(name)` | 把 `profiles.<name>` 盖在根上，再删掉 `profiles`（组合 = 叠加来源） |
| `get_*` | `get_string`、`get_bool`、`get_int`、`get_int32`、`get_uint64`、`get_float`、`get_float_strict`、`get_bytes`——必填；缺失报 `MissingKey` |
| `get_opt_*` | 同一族加 `opt` 前缀；缺失或 `null` → `None`，类型不符仍报错 |
| 结构体读取 | `get_struct(path)`、`get_struct_validated(path)`；`get_at(KeyPath)` |
| 加宽 | `get_float` 接受整数；`get_float_strict` 只接受 `Float` |

## 插值

| 项 | 行为 |
|---|---|
| `Config::expand()` | 解析每个字符串里的 `${path}`；整串引用保留类型，子串拼接；成环或缺失报 `Interpolation`。 |
| `Config::expand_with(resolver)` | 同上，并通过 `resolver` 解析 `${env:NAME}`；`${env:NAME:-default}` 在未设置或没有 resolver 时用默认值。 |

## 来源、快照与位置查询

| 项 | 行为 |
|---|---|
| `origin_of(path)` / `origin_at(KeyPath)` | 赢家的 `Origin`（site + 路径），不存在给 `None` |
| `origins()` / `snapshot()` | `Array[Origin]` / `Array[Entry]`；表节点递归、数组当叶子 |
| `origin_of_error(cfg, error)` | `ConfigError` 背后的来源；无路径的变体给 `None` |
| `position_of(path)` / `position_of_error(cfg, error)` | 值在文本里的位置，前提是格式记录了它 |
