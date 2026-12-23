# 结构体提取决策

## 4. JSON 数值的边界

状态：生效｜影响：design/extract.md

| 实测 | 结果 | 影响 |
|---|---|---|
| `@json.parse("9007199254740993")` | `Number(9007199254740992, repr=Some(9007199254740993))` | 超出精确整数范围时 `repr` 留着原文，靠它还原大整数 |
| `@json.parse("30")` / `@json.parse("1.5")`（默认） | `repr` 都是 `None` | 默认不保留原文，无法按写法区分整数和浮点 |
| `@json.parse("1.0", preserve_number_repr=true)` | `Number(1.0, repr=Some("1.0"))` | 打开选项后每个数字都有原文，按写法分流才成立 |
| `@json.from_json(@json.parse("\"1.5\""))` 到 `Double` | 失败 `Double::from_json: expected number` | 字符串自动转数字在 Json 层做不到 |
| `@json.from_json(@json.parse("\"true\""))` 到 `Bool` | 失败 `Bool::from_json: expected boolean` | 同上 |
| `@json.from_json(@json.parse("5432.7"))` 到 `Int` | 标准库成功，得 `5432` | **标准库会静默截断**；`extract` 用 `"NaN"` 探针把它改成 `TypeMismatch` |

> **2026-10 更正：用 `preserve_number_repr=true` 保住每个数字的写法**
>
> 核心库原来只在超出 `Double` 精确范围时才填 `repr`，所以 `1.0`、`1e2`
> 这种「值是整数、写法是浮点」的数字拿不到原文，只能按数值反推成 `Int`。
> 现在 `@json.parse` 支持 `preserve_number_repr=true`，`JsonFormat::decode`
> 直接打开它，所有数字的原文都在 `repr` 里：
>
> - `repr` 是整数形状（没有小数点、没有 `e` / `E`）→ 按 `Int64` 精确解析
> - 其余形状 → `Float`，包括 `1.0`、`1e2`、`-0.0`
> - `repr` 缺失（只可能来自手工构造的 `Json`）→ 按 `Float` 处理
>
> 这样浮点来源不会再混进 `Int` / `Int64Text` 字段，代价是解析时多存
> 每个数字的原文。`5432` 仍然是 `Int`，`get_int` 不受影响。

## 11. 手写 `FromConfig` 而不是 derive 标签

状态：部分被取代（#13 改了默认提取顺序）｜影响：design/from_config.md、design/extract.md、guides/choose-extraction.md

> **2026-11 定稿：第二条结构体提取路径是手写 trait + `Getter`，不做 derive 也不做外部生成。**
>
> - derive(FromJson) 没有字段级定制：键名跟字段名锁死、没有默认值、64 位要包 `Int64Text`。
>   MoonBit 不支持自定义 derive 和宏（`#derive` 限定内置 trait；用户属性 `#tool.attr(...)`
>   会被编译器忽略，只能喂给解析源码的外部代码生成器），内置 derive 的
>   `fields(x(rename="..."))` 官方标注 unstable 且无默认值——都不是可依赖的地基。
> - 所以采用仓库已有的 `Validate` 模式：`pub(open) trait FromConfig`（`from_config(Getter)`），
>   标签是调用点里的普通字符串参数。手写 impl 换 per-field 控制力， MoonBit 没有反射，
>   字段和标签的对应关系只能在调用点建立，标签等于字段名时也要写一遍。
> - `Getter` 与 `get_*` 同口径（严格类型、错误带完整前缀、`MissingKey`/`TypeMismatch`/
>   范围 `ParseError`）。默认值只在**键缺失**时生效，键存在但类型不符照常报错——
>   静默落默认会把配置错误藏起来。`opt_*` 把缺失和 `null` 都当 `None`。
> - `Getter` 直接读 `Value`，不走 Json 往返、没有探针，性能比 derive 路径好；64 位
>   字段原生可读，`Int64Text` 只属于 derive 路径。
> - 两条路径用 `json_format.json_field` 在字段级混搭：手写结构体的某个字段可以一行
>   委托给 derive(FromJson) 的子结构体，严格探针照常生效。按当时的计划，默认
>   derive(FromJson)，需要控制力才手写；这一默认顺序已由 #13 调整。

## 12. serde 结合走独立包，不进 core

状态：部分被取代（#15 把 `serde_bridge` 移进独立模块）｜影响：design/extract.md

> **2026-11 定稿：`serde_bridge` 是根包，moonfig core 不依赖 serde。**
>
> - serde（`moonbit-community/serde.mbt@0.3.1`）的 `Deserializer` 是格式后端 trait，
>   moonfig 的 `Value` 树天然就是一个自描述格式——给 `Value` 写一个后端，任何
>   serde 类型即可从配置提取，类型侧零改动（手写或 serde 生成器生成的
>   `Deserialize` 都能消费）。
> - 放根包而不是 `core/format/serde`：它不是文本格式（不产出 `Value`），是提取
>   后端；也避免给 core 增加第三方依赖——core 保持零依赖，不用 serde 的用户
>   不被牵连。moon.mod 引入 serde 后所有 moonfig 消费者的依赖树会多 serde
>   及其 derive 生成器的依赖（parser/async），是引入该功能的固有代价。
> - 语义对齐 serde 自带 `Value` 后端 + moonfig 严格性：无任何字符串→数字转换，
>   bytes 只收 `Bytes` 节点，double 加宽整数。未知字段跳过（与 serde 及
>   derive 路径一致，严格未知键请用 `Rule::allowed_keys`）。
> - `DeError` → `ConfigError` 在入口翻译：`MissingField`→`MissingKey`、
>   `InvalidType`→`TypeMismatch`、`InvalidValue`→`InvalidValue`，键名接前缀；
>   不引入新的错误变体。
> - serde 的字段协议按游标快照 Table：`skip_value` 只推游标不解析，未知键
>   零成本跳过。

## 13. 提取路径的默认顺序

状态：生效（取代 #11 的默认顺序）｜影响：design/from_config.md、design/extract.md、guides/choose-extraction.md

> **2026-11 修订：`FromConfig` 是默认提取路径，`derive(FromJson)` 降为可选适配器。**
>
> - 综合配置库的核心是多来源、合并、校验和来源追踪；提取只是输出侧的一个出口，
>   不该让三条并列路径定义库的身份。
> - `FromConfig` 在 core、零依赖，直接读 `Value`，和 `get_*` 同一套语义；
>   derive 路径经过 `Value → Json` 和标准库的 `FromJson`，严格性靠探针模拟，
>   与其余路径不是同一套口径，因此不再作为默认推荐。
> - derive 路径保留：它对已经实现 `FromJson` 的类型是零样板入口，成本被
>   `json_format` 包边界隔离。文档不再把它与 `FromConfig` 并列。

## 14. `derive(FromJson)` 提取标记为实验性

状态：生效｜影响：design/extract.md、design/from_config.md、guides/choose-extraction.md

> **2026-11：保留 `derive(FromJson)` 提取，但标记为实验性。**
>
> - 这条路径走 `Value → Json → FromJson`，严格性只能靠探针重建：浮点换成 `"NaN"`
>   拦住截断，字符串换成标记拦住隐式数字解析，`Bytes` 还要反向探测；64 位字段
>   额外需要 `Int64Text` 包装。
> - 探针和类型映射的实测见 `core/format/json_format/extract.mbt` 与
>   `benchmarks/README.md`；规则稳定前可能变化。入口带 `#alert(experimental, ...)`，
>   用户会看到 `alert_experimental`，可用 `moon.pkg` 里的
>   `warnings = "-alert_experimental"` 关掉。
> - 默认路径仍是 `FromConfig`（#13）；实验性标记不移除这条路径。
