# 选项规格

> **结论**：`Spec` 是一张描述全部选项的表——键路径、期望类型、默认值、取值域、帮助文本——校验规则、未知键规则、默认值层和 Markdown 表格全部从它派生。其他版式（CLI 用法、帮助文本）通过 `Spec::options` 读同一张表。
> **权威边界**：规范——规格派生什么、刻意跳过什么，以本文为准；签名以 `.mbti` 为准。
> **不覆盖**：级别与诊断见 [validate.zh.md](validate.zh.md)；可运行示例见 [examples/option_spec](../../examples/option_spec/README.md)。

选项一多，同一批事实就会出现在四处：校验的规则表、查未知键的 `allowed_keys`、装默认值的 `MemorySource`，还有打印帮助文本的地方。它们会漂移——新选项进了规则表却没进帮助，文档里的默认值和代码里的对不上。`Spec` 把四处收成一张表。

## 一张表，五个派生

`OptionSpec` 描述一个选项：类型决定入口（`OptionSpec::int("db.port")`），其余用 `with_*` 挂。`Spec` 按顺序收下它们：

```moonbit
let spec = Spec::new([
  OptionSpec::int("db.port")
    .with_int_range(1L, 65535L)
    .with_default(Value::int(5432L))
    .with_help("listen port"),
  OptionSpec::str("log.level").with_one_of(["debug", "info", "warn", "error"]),
  OptionSpec::array("tags", OptionKind::Str).with_help("extra labels"),
])
```

其余一切都从这张表现算，没有任何东西存两遍：

- **规则**——`spec.rules()` 每条选项派一个规则：先查类型，再查取值域。消息与规则一字不差，因为判定就是规则判定。
- **未知键**——`spec.unknown_keys(severity)` 对规格覆盖的每一层派一个规则；每层的允许集就是规格在这层下列出的键，根层自动含中间表名。`Severity::Warning` 是常见姿势，`Severity::Error` 让它变严。
- **诊断**——`spec.diagnose(cfg)` 一起跑：规则出错误，未知键出警告，一条有序清单。这是启动时的一站式检查。
- **默认值**——`spec.defaults()` 把所有 `with_default` 折成一棵值树，给 `MemorySource::new(spec.defaults())` 当最低优先级层；后面的来源只补空缺，不用复述默认值。默认值和普通值一样被校验，坏默认值启动时就暴露。
- **文档**——`spec.to_markdown()` 渲染成表格（键、类型、默认值、说明）；`spec.options()` 给出数据，别的版式自己拼。

## 规格不做什么

- **缺失的键不是错误。** 路径不存在——或显式 `null`——规格规则安静跳过。必填性仍归「读值不等于检查」管：真正去读的时候 `get_int("db.host")` 才报 `MissingKey`。可选选项也要进表，未知键规则才认得它们。
- **不做结构体映射。** MoonBit 没有反射，moonfig 也没有 derive；规格描述的是键，不是字段。提取仍走 `FromConfig`（[from_config.zh.md](from_config.zh.md)）——规格和 `FromConfig` 实现写在一起，让共用的键名互相监督。
- **不做元素级取值域。** 约束落在选项本身的值上；数组元素查类型（消息里是 `tags.1`），不查范围。元素约束写进 `Validate` 或自定义规则。
- **重复路径后一个生效。** 同一路径写两次：后一个 `OptionSpec` 生效，位置按首次出现排——与 `with_strategy` 同一惯例。

`Float` 是唯一的放宽：整数值满足 `Float` 选项，与 `get_float` 一致；其余类型一一对应。

代价：键改名要改两处——规格和 getter——因为规格不做提取；换来的是规则、未知键、默认值和文档零改动。不划算的场合，直接手写规则（[validate.zh.md](validate.zh.md)）。
