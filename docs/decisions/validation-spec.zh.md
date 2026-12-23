# 校验与选项规格决策

## 9. 校验

状态：生效｜影响：design/validate.md

> **2026-10 实现时定的细节**
>
> - 两条路：按键用 `Rule` 规则表，结构体用 `Validate` trait。两者共用 `ConfigError` 和
>   `check_int_range` / `check_string_len`，不各写一套。
> - `validate` 遇错即停，和 `get_*` 一致；`validate_all` 返回 `Array[ConfigError]`，顺序和规则表一致。
> - 必填项不单独做规则：任何规则取不到路径都会报 `MissingKey`，`get_*` / `extract_from` 本身也会报。
> - 未知键只能按键查。`derive(FromJson)` 忽略结构体里没有的字段，也不提供钩子，结构体不知道外面多了什么；
>   `Rule::allowed_keys` 不写就不查，等于开关默认关。递归 strict schema 暂不做。
> - 新增 `InvalidValue(path, 期望约束, 实际)` 和 `UnknownKey(path)`。`actual` 由规则给：类型不符写形状名，
>   长度不符写长度，自定义规则自己决定。密码类字段由规则负责脱敏，错误类型不打印原值。
> - 不给 `get_*` 加范围变体，也不靠 `derive(FromJson)` 自动校验：前者让 API 膨胀，后者拿不到字段名、
>   约束和未知键。校验是显式的一步，调用方自己决定什么时候跑、失败后怎么处理。
> - `Rule` 内部存 `(KeyPath, Value) -> ConfigError?`：组合规则（`allowed_keys`）需要在路径下面再拼一段，
>   只返回一个字符串不够定位到具体的键。`Rule::custom` 仍然只让用户返回 `String?`。

## 23. 级别是规则的维度，完整清单靠查询

状态：生效 | 影响文档：design/validate.md、plan/roadmap.md

> **2026-11：MoonFMI 集成需要未知键只警告不失败，也需要一个通用的
> 「报出来，但继续跑」。错误文本不是合适的位置：口径同 #19，库返回的是
> 数据不是句子；把级别放进错误里，则每个 `ConfigError` 变体都要裂成
> 错误/警告两份。**
>
> - 级别长在 `Rule` 上：`Rule::with_severity(Warning)` 把任何规则降级，
>   判定不动。检查照旧产出同一个 `ConfigError`；`Diagnostic` 在清单这一层
>   把错误和级别配对，不进错误本身。
> - `validate` / `validate_all` 维持只看错误的语义：警告按定义就是不拦
>   它们的东西；热更新走的也是 `validate`，同样不受阻。`Config::diagnose`
>   是警告唯一出现的地方，顺序与规则表一致。
> - 不加变体、不改消息，errors.md 无需动。下游按 `Diagnostic::severity`
>   映射退出码，绝不解析消息文本。
>
> 代价：要解释两个列全的入口（`validate_all` 与 `diagnose`）；想要全部
> 失败的调用方是换 API，不是过滤同一份清单。

## 24. 选项规格是键的单一事实来源

状态：生效 | 影响文档：design/spec.md、design/validate.md、plan/roadmap.md

> **2026-11：MoonFMI 集成自己维护了一张选项表来驱动帮助文本、未知键警告
> 和默认值，moonfig 这边没有对应物——规则、`allowed_keys`、默认值是三份
> 手工维护、各自漂移的清单。G-06 的诉求：一张声明式规格表，同时驱动校验
> 和文档。**
>
> - `OptionSpec` 描述一个选项（路径、类型、默认值、取值域、帮助文本）；
>   `Spec::new` 按路径去重，后一个生效、位置按首次出现排——与
>   `with_strategy` 同一惯例。取值域复用规则构造器的判定，消息一字不差，
>   errors.md 无需加条目。
> - 派生而非存储：`rules()`、`unknown_keys(severity)`、`diagnose(cfg)`、
>   `defaults()`、`to_markdown()` 全部从这张表现算。未知键从路径本身逐层
>   派生；根层的允许集自动含中间表名。
> - 缺失路径与显式 `null` 跳过，是刻意取舍：必填性归提取（`get_*` 时报
>   `MissingKey`，口径同「读值不等于检查」），可选的整节不能让未知键规则
>   失败。挂上默认值层后，默认值本身也会被校验。
> - 不做结构体映射、不做 derive：MoonBit 没有反射，规格描述键，不描述
>   字段。`Float` 接受整数值，与 `get_float` 的放宽一致——类型比对唯一的
>   分歧点。
>
> 代价：键改名从改一处变成改两处（规格与 getter）；规格不做提取，管不住
> getter 诚实。元素级取值域表达不了——用 `Validate` 或自定义规则约束。
