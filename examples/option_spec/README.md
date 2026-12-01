# 选项规格示例

一张规格表描述全部选项：键路径、类型、默认值、取值域、帮助文本。校验规则、未知键、默认值层和文档表格都从它派生，键名只写一遍。

运行：

```sh
moon run examples/option_spec
```

## 关键片段

```moonbit
let spec = Spec::new([
  OptionSpec::int("db.port")
    .with_int_range(1L, 65535L)
    .with_default(Value::int(5432L))
    .with_help("listen port"),
  OptionSpec::array("tags", OptionKind::Str).with_help("extra labels"),
])

// 默认值当最低优先级层，后面的来源只补空缺
let cfg = Config::new()
  .add(MemorySource::new(spec.defaults()))
  .add(MemorySource::new(user_config))
  .build()

for diag in spec.diagnose(cfg) { ... }  // 取值域错误 + 未知键警告，一次列全
spec.to_markdown()                       // 同一张表渲染文档
```

设计取舍见 [docs/design/spec.md](../../docs/design/spec.zh.md)；级别与诊断见 [validate.zh.md](../../docs/design/validate.zh.md)。

<!-- example-output -->
```text
== 1. One table drives diagnosis ==
[error] invalid value for key 'db.port': expected 1..65535, got 70000
[warning] key 'mystery' is not allowed
[warning] key 'db.extra' is not allowed

== 2. Defaults fill what the config misses ==
db.host = localhost
debug = false

== 3. The same table renders docs ==
| Key | Type | Default | Description |
| --- | --- | --- | --- |
| db.port | Int | `5432` | listen port |
| db.host | Str | `"localhost"` | database host |
| log.level | Str |  | log verbosity |
| debug | Bool | `false` |  |
| tags | array of Str |  | extra labels |
```
