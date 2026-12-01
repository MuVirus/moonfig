# 决策记录

记录已经踩过并定了结论的事。实测数据写清出处，结论写清代价。

## 索引

状态只有四种：**生效**、**部分被取代**、**已取代**、**作废**。取代关系写在状态括号里，
例如 `生效（取代 #11）`；正文只记当时的理由和代价。`影响文档` 列出仍引用这条结论的文档，
路径相对于 `docs/`；纯实现约定写 `无（仅实现）`。

| ID | 结论 | 状态 | 影响文档 |
|---|---|---|---|
| #1 | 包名不能和 MoonBit 标准库的包重名 | 生效 | design/sources.md |
| #2 | 方法不能跨包 | 生效 | design/sources.md、design/extract.md |
| #3 | `Value` 加 `Bytes` 分支 | 生效 | design/design.md、design/sources.md |
| #4 | JSON 数值的边界 | 生效 | design/extract.md |
| #5 | CBOR 库的选择 | 生效 | design/sources.md |
| #6 | 来源追踪与合并规则 | 部分被取代（#19 用查询解决来源问题；#20 给 MergeConflict 一个抛出点） | design/design.md、design/sources.md、guides/layer-sources.md |
| #7 | 文件、环境变量、命令行三个 source | 部分被取代（#18 改了环境变量的默认分隔符） | design/sources.md、design/cli-args.md、guides/layer-sources.md |
| #8 | `String::compare` 先比长度 | 生效 | 无（仅实现） |
| #9 | 校验 | 生效 | design/validate.md |
| #10 | 浮点加宽与带来源快照 | 生效 | design/design.md、design/sources.md |
| #11 | 手写 `FromConfig` 而不是 derive 标签 | 部分被取代（#13 改了默认提取顺序） | design/from_config.md、design/extract.md、guides/choose-extraction.md |
| #12 | serde 结合走独立包，不进 core | 部分被取代（#15 把它移进独立模块） | design/extract.md |
| #13 | 提取路径的默认顺序 | 生效（取代 #11 的默认顺序） | design/from_config.md、design/extract.md、guides/choose-extraction.md |
| #14 | `derive(FromJson)` 提取标记为实验性 | 生效 | design/extract.md、design/from_config.md、guides/choose-extraction.md |
| #15 | 第三方解析器放进独立模块，不只是独立包 | 生效（取代 #12 的包放置） | design/sources.md、design/extract.md、plan/roadmap.md |
| #16 | 长选项布尔开关可以登记 | 部分被取代（#17 改了取值边界） | design/cli-args.md、guides/layer-sources.md |
| #17 | `Separate` 下负数当值 | 生效（取代 #16 的取值边界） | design/cli-args.md、guides/layer-sources.md |
| #18 | 环境变量分隔符改为显式开启 | 生效（取代 #7 的环境变量分隔符） | design/sources.md、guides/layer-sources.md |
| #19 | 错误的来源是查询，不进错误变体 | 生效（取代 #6 把来源写进取值错误变体的计划） | design/sources.md、reference/errors.md、plan/roadmap.md |
| #20 | 列表合并策略是按键的独立维度，不进 MergeRule | 生效（取代 #6「没有代码路径抛 MergeConflict」的结论） | design/design.md、reference/errors.md、guides/layer-sources.md、plan/roadmap.md |
| #21 | 解析错误的位置是字段，文件标签留在消息里 | 生效 | reference/errors.md、design/sources.md、plan/roadmap.md |
| #22 | 位置表挂在 site 上，格式能填多少填多少 | 生效 | design/source-map.md、design/sources.md、reference/errors.md、plan/roadmap.md |
| #23 | 级别是规则的维度，完整清单靠查询 | 生效 | design/validate.md、plan/roadmap.md |
| #24 | 选项规格是键的单一事实来源 | 生效 | design/spec.md、design/validate.md、plan/roadmap.md |

## 1. 包名不能和 MoonBit 标准库的包重名

状态：生效｜影响：design/sources.md

> **2026-09 实测：包名不能和 MoonBit 标准库的包重名，换别名也救不回来。**
> 格式 package 原本叫 `json/`，后来挪进 `core/source/` 时又试过叫 `json/`，两次都失败。
> 包名本身占一个全局名字：自己的包叫 `json`，`moonbitlang/core/json` 就根本加载不进来
> （`Package "json" not found in the loaded packages`），它的 `.mbti` 里 `@json.JsonPath`
> 这类自引用随之失效。把标准库那边的 import 写成 `@corejson` 也没用——冲突发生在包名，
> 不在别名上。结论：包名一律带后缀，避免撞名（`env` 会和 `moonbitlang/core/env` 撞，
> `file` 迟早也会撞上什么）。后缀写清包里提供什么：格式包 `_format`，Source 包 `_source`。
> 2026-10 格式包改成只提供 `Format` 后，后缀从 `_source` 改成 `_format`，撞名这个结论不变。

## 2. 方法不能跨包

状态：生效｜影响：design/sources.md、design/extract.md

> **2026-09 实测：方法不能跨包。**
> 跨包给别的包的类型加方法会报 `4059: Cannot define method for foreign type`。
> 所以 `Value::to_json` → `to_json(v)`，`Config::extract` → `extract_from(cfg, path)`。
> 自由函数不受影响（`extract(v)` 本来就是自由函数）。设计新 API 时要提前想清楚
> 哪些函数将来可能需要跨包——**能用自由函数就别用方法**。

## 3. `Value` 加 `Bytes` 分支

状态：生效｜影响：design/design.md、design/sources.md

> **2026-10 决定：`Value` 加 `Bytes` 分支。**
> CBOR 是第一个会产出字节串的格式，而 `Value` 原来没有放字节串的地方。
> 加分支的机械成本很低：全库只有两处对 `ValueKind` 做穷尽匹配
> （`ValueKind::name` 和 `to_json`），`merge` / `get_path` / 各个 `get_*`
> 都只匹配自己关心的形状，不用改。加了之后 `Value` 才真的覆盖了所有格式的取值，
> 「提取到结构体」这条主线也不断——结构体里的 `Bytes` 字段能原样提取出来。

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

## 5. CBOR 库的选择

状态：生效｜影响：design/sources.md

| 实测 | 结果 | 影响 |
|---|---|---|
| registry 上的 CBOR 库 | `mizchi/cbor`（下载量最高）用的是旧的 `moon.mod.json`，当前工具链拒绝安装 | 只能从 `2515050242/cbor`（纯 MoonBit、零传递依赖、完整 RFC 8949）和 `f4ah6o/simple-webauthn/cbor`（同样零依赖，但是子集：不支持半精度/单精度浮点、不支持不定长容器、而且**静默忽略尾随字节**）里选 |

## 6. 来源追踪与合并规则

状态：部分被取代（#19 用查询解决来源问题；#20 给 MergeConflict 一个抛出点）｜影响：design/design.md、design/sources.md、guides/layer-sources.md

> **2026-10 定稿：存来源对象，不存 label 字符串**
>
> - `Value.origin` 的类型是 `&OriginSite?`：每个节点只多一个引用，不存 label。`Value` 的 `Eq` / `Debug` 都只看 `kind`，否则内容相同、来源不同的值不相等。
> - `OriginSite` 是 core 的 `pub(open) trait`：`kind`、`describe(KeyPath)`、`locator`（默认 None）。`label` 只在 `Origin::label()` 里按需生成，不反解析。
> - `KeyPath` 是结构化的段数组（`["db", "port"]`），点号串只在 `origin_of` / `get_path` 的 API 边界解析一次；`origins()` 遍历时直接拼路径。
> - `Source::collect` 返回 `Layer { value, origin }`，一层的值和它的 site 一起产出；`Source::kind` 给 `ByKind` 排序用，不用先 `collect`。
> - 环境变量、命令行整层共用一个 site，site 里存「路径 → 原始变量名/参数名」的索引；`describe(path)` 查表。`Value` 不再按叶子存字符串。
> - `MemorySource` 返回独立的 `MemorySite`，不返回自己：native 默认的引用计数（`MOONBIT_TRIAL_DELETION=0`）不回收环，`MemorySource → Value → &MemorySource` 会漏。JS / wasm-gc 的 tracing GC 不受影响。
> - `Value::with_origin(&OriginSite)` 留给组合来源（一个来源里读多个文件），按子树标不同的 site；`attach_origin` 只补 `None`，不覆盖已有的。
> - `&T` 在 MoonBit 里是 trait object，只能用于 trait，不是 Rust 的借用：没有生命周期检查，trait object 会被 GC/RC 保活。`&Path` 不成立，`Path` 是 struct。
> - `SourceId` 枚举方案没有采用：每个分支仍要存 String，Env/Cli 仍要按路径查名字；trait object 的 site 同时解决这两件事。
> - `ConfigError::MergeConflict` 目前没有代码路径会抛：三种合并规则都是覆盖，不做类型冲突判定。变体先保留，给以后加校验时用。（#20 后来给声明的列表键一个抛出点。）
> - `StringSource` / `BytesSource` 归到 `SourceKind::Custom`，标签分别是 `string` / `bytes`。它们既不是文件，也不是环境变量；给 `ByKind` 一个明确的档位比硬塞进 `Memory` 更清楚。
> - `ByKind(order)` 的数组按优先级从高到低写；没列出的 kind 排在最后。实现上按优先级**从低到高**处理来源，再用 `LastWins` 合并——同一档内后加的仍然赢。
> - `Custom(fn)` 收到的是「已经合好的部分」和「下一层」，返回新的部分。来源已经挂在值上，自定义函数要自己负责保留。
> - `Config::origin_of` / `origins` 保留 `raise ConfigError`：没 `build()` 时它们会现场合并，来源解析失败必须报出来，不能吞掉。路径不存在返回 `None`。
> - 取值错误暂时还没带上来源（`TypeMismatch` 仍是三个字段）；#19 改为用查询解决，不扩展变体。

## 7. 文件、环境变量、命令行三个 source

状态：部分被取代（#18 改了环境变量的默认分隔符）｜影响：design/sources.md、design/cli-args.md、guides/layer-sources.md

> **2026-10 实现时定的细节**
>
> - 新增 `ConfigError::IoError(String)`：读不到外部数据（文件、环境变量）和「读到了但解析失败」是两回事，混进 `ParseError` 会让用户去查格式。消息以 `read error:` 开头，带路径或变量名。
> - `FileSource` 的路径就是 `String`，和 `moonbitlang/x/fs` 的接口一致；`FileSource` 同时实现 `OriginSite` 和 `Locator`：`describe` 给文件路径，`locator` 就是它自己，`origin_of` 拿到的 `locator` 调 `read()` 就能重新读出同一份字节。没有另外拍一个平台 `Path` 类型——那会把平台类型带进 core。
> - `@path` 技术上能进 core（试过 `moon test` 和 `js` / `wasm-gc` 都能过），但 `x/path` 自带 native stub 和 platform cfg，会把平台分派拖进 core；`Path` 也只是 `String` 的包装，`@fs` 只收 `String`。所以 core 里保持 `String`；`FileSource` 以后真要做 `join` / `normalize` 再在包内用 `Path`。
> - 环境变量和命令行都不是「字节 + 格式」，类型推断没法交给 `Format`。推断规则放进 core 的 `Value::from_literal`，两个包共用一份：`true` / `false` → `Bool`，整数 → `Int64`（超出范围报错），带小数点或指数 → `Float`，其余 → 字符串。dotenv 的推断没并过来，因为它要按行号报错，合并会丢掉行号。
> - `Config::attach_origin` 只补没有 site 的节点。`EnvSite` / `CliSite` 在 `collect()` 里建好「路径 → 原始名字」索引，整层共用一个 site；表节点也落在这个 site 上，`describe` 查不到时退回 `env:前缀*` / `cli:args`。
> - `EnvSource` 只读指定前缀；`_` 和 `.` 都算层级，名字转小写。标量占了层级名、或两个变量落到同一个路径时报 `ParseError` 并点名两个变量——按 Map 遍历顺序猜赢家会让结果随平台变。变量名排序后才处理，保证同一份环境每次结果一致。
> - 环境变量的大小写冲突在 Windows 上测不出来：系统本身不区分大小写，`set_env_var` 会直接覆盖同名变量。碰撞检测仍在代码里，用白盒测试直接喂 `assign` 验证。
> - `CliSource` 的取值风格必须二选一：`Equals` 只认 `--key=value`，`Separate` 只认 `--key value`，不在一个来源里混用——混着支持会让 `--flag positional` 这种写法没法解释。短选项必须先登记，重复参数用 `with_array` 显式声明，位置参数用 `with_positional` 按「非选项参数」的顺序映射；解析规则和错误边界见 [cli-args.zh.md](../design/cli-args.zh.md)。
> - 命令行标签只写参数名（`cli:--db-password`），不写值：密码不该因为来源追踪漏进日志。
> - 新增的依赖 `moonbitlang/x` 手写进 `moon.mod`，没用 `moon add`（本仓库的约定）。
>
> 2026-11 #18 改了环境变量的默认行为：只有 `.` 分层，其它分隔符要 `with_separator`
> 显式开启。

## 8. `String::compare` 先比长度

状态：生效｜影响：无（仅实现）

> **2026-10 实测：MoonBit 的 `String::compare` 不是字典序，长度不同的字符串先比长度。**
> `String::compare("z", "aa") < 0` 为真；`["db.host", "log.level", "feature.debug"].sort()` 得到
> 按长度递增的顺序，不是字母序。影响：任何「按名字排序」的展示都不能直接依赖 `sort()`，
> 需要字典序时得自己逐字符比较。环境变量的处理顺序只用它保证「确定」，不当作展示顺序。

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

## 10. 浮点加宽与带来源快照

状态：生效｜影响：design/design.md、design/sources.md

> **2026-10 定稿：默认加宽整数，严格模式单独提供；快照和 `origins()` 共用叶子口径。**
>
> - `get_float` 接受 `Int` 并 `to_double()`：整数可以作为浮点字段的数值加宽，
>   超出 2^53 时按浮点精度近似。反方向（`Float` → 整数）仍报 `TypeMismatch`，不截断。
> - 需要「只收 `Float`」的调用方用 `get_float_strict`。不把严格做成默认，因为 JSON 里的
>   `1` 本来就是合法整数，默认拒绝会很意外；加宽只在 `Int → Float` 一个方向发生。
> - `Config::snapshot()` 返回 `Array[Entry]`，每条带 `path` / `value` / `origin`。表节点递归、
>   数组当叶子，和 `origins()` 用同一套遍历，避免两套「什么算叶子」的口径。
> - `origin` 是 `Origin?`：`Layer::untracked` 的来源没有可报告的对象，导出时保留 `None`，
>   不伪造 label。`origins()` 仍只返回有来源的叶子。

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

## 15. 第三方解析器放进独立模块，不只是独立包

状态：生效（取代 #12 的包放置）｜影响：design/sources.md、design/extract.md、plan/roadmap.md

> **2026-11：TOML、YAML、XML、CBOR 和 serde 移进 `MuVirus/moonfig-*` 模块，
> 根模块只剩 `moonbitlang/x`。**
>
> - MoonBit 的模块依赖是这个模块所有 package 依赖的并集，没有可选依赖或特性
>   开关。适配器只作为 `MuVirus/moonfig` 下的包时，所有用户都会下载所有解析器，
>   无论用不用。拆分后 `moon tree` 实测：根模块只解析到 `moonbitlang/x`，
>   `MuVirus/moonfig-toml` 才拉 `moonbit-community/toml` 和 `bobzhang/lexer`
>   ——隔离是真的，不是改个包名。
> - 目录形状照 `Milky2018/wasmoon`：仓库根是纯 `moon.work` workspace，本身不是
>   模块，所有模块都在 `modules/` 下——`modules/moonfig`（`MuVirus/moonfig`），
>   每个适配器一个 `modules/moonfig-<name>/`（`-toml`、`-yaml`、`-xml`、
>   `-cbor`、`-serde`），`examples/`、`benchmarks/` 作为放可运行代码的 workspace
>   成员。根目录没有模块，成员源码不会混进主模块的发布包，也不需要
>   `.moonignore`；package 路径相对模块根，把模块挪进 `modules/` 不改变任何 import。
> - serde 不是格式——它消费 `Value` 而不产出 `Value`——所以 `serde_bridge` 在
>   `modules/moonfig-serde/`，和四个格式模块平级，不放在它们里面。根 README 仍
>   留在仓库根做 GitHub 首页；主模块另外带自己的 `README.mbt.md` 供 mooncakes
>   页面使用。
> - 代价：import 路径变了。`MuVirus/moonfig/core/format/toml_format` 变成
>   `MuVirus/moonfig-toml/toml_format`（yaml、xml、cbor 同理），
>   `MuVirus/moonfig/serde_bridge` 变成 `MuVirus/moonfig-serde/serde_bridge`，
>   用户需要 `moon add` 对应模块。CI 对 `examples/serde_extract` 跑 serde
>   生成器的路径不变。

## 16. 长选项布尔开关可以登记

状态：部分被取代（#17 改了取值边界）｜影响：design/cli-args.md、guides/layer-sources.md

> **2026-11 实测：`Separate` 下 `--debug simulate` 得到 `debug = "simulate"`，
> `simulate` 根本进不了位置参数表。**
> 风格决定长选项怎么切分，`Separate` 永远拿下一个参数当值，所以「布尔后面跟着
> 位置参数」必须在解析前就能区分。`with_long_flag` 记录某个长选项是开关：两种
> 风格下都不取值，还可以落到别的路径（`--verbose` → `log.verbose`）。登记过的
> 开关写 `--key=value` 报错，和 `with_short_flag` 拒绝 `-v=false` 同理，false 只有
> `--no-key` 一种写法。
>
> 代价：布尔从此有两种写法——没登记的 `--key` 在 `Separate` 下仍会吃掉下一个
> 参数，登记过的不会。只有开关可以登记；收值的长选项仍然不用登记，因为每种风格
> 本来就说清了值在哪。匹配时整名优先于 `no-` 前缀，所以叫 `no-cache` 的开关会
> 盖住 `cache` 的取反写法。
>
> 2026-11 #17 收窄了边界：`Separate` 下以 `-` 开头的参数，只有像负数时才算值。

## 17. `Separate` 下负数当值

状态：生效（取代 #16 的取值边界）｜影响：design/cli-args.md、guides/layer-sources.md

> **2026-11 实测：`Separate` 下 `--port -1` 曾经得到 `port = true`，`-1` 被
> 无声丢掉。** 下一个参数只有不以 `-` 开头才算值，负数看起来都像另一个选项；
> `-1` 随后走进短选项解析，因为没登记过 `1` 而被忽略。静默丢值比报
> `ParseError` 更糟。
>
> 其他解析器也碰到同样的歧义。clap 把它做成 per-argument 的
> `allow_negative_numbers` / `allow_hyphen_values`；Python `argparse` 在参数
> 像负数时把它当位置参数；Go `flag` 无条件取下一个 token。共同的安全默认是
> 「负数是值，其它 `-` 开头的是选项」。
>
> 结论：`CliHyphenValues::{Never, NegativeNumbers, Always}`，默认
> `NegativeNumbers`，用 `with_hyphen_values` 切换。单独一个 `-` 始终是值，
> `--` 始终是终止符，任何策略下都不变。`Always` 恢复「下一个 token 就是值」，
> 支持 `--pattern -x`，代价是文档里写明的吞掉下一个选项；`Never` 恢复旧边界。
>
> 代价：判断只看形状「`-` 后面紧跟数字」，不完整解析数字，所以 `-1abc` 也会
> 被当成值。登记成开关后，后面的 `-1` 仍会落到短选项解析，未登记的名字继续
> 忽略；这次不把未知短选项改成报错。

## 18. 环境变量分隔符改为显式开启

状态：生效（取代 #7 的环境变量分隔符）｜影响：design/sources.md、guides/layer-sources.md

> **2026-11：`EnvSource` 原来默认把 `_` 和 `.` 都当层级。** 这让
> `APP_DB_PORT` → `db.port`，但也让键名里没法出现字面 `_`，并且把
> `APP_LOG_LEVEL` 这类平铺名字都变成了嵌套路径。config-rs 和 figment 默认都不
> 拆（config-rs 的 `separator` 默认不做替换；figment 不调 `.split(...)` 就不
> 拆），下划线嵌套在两边都是显式开启。
>
> 结论：`.` 始终分层；`with_separator` 再加一个字面分隔符，默认 `""`。
> `with_separator("_")` 得到旧的 `APP_DB_PORT` → `db.port`；
> `with_separator("__")` 按双下划线分层、单个 `_` 留在键名里
> （`APP_DB__HOST_NAME` → `db.host_name`）。多字符分隔符按字面从左到右、
> 不重叠地匹配。冲突检测、`EnvSite` 来源标签和严格的 `from_literal` 解析都不变。
>
> 代价：不开 `with_separator` 时，`APP_DB_PORT` 是平铺的 `db_port`。依赖 `_`
> 嵌套的代码要补 `.with_separator("_")`。这是破坏性的默认改动，需要写进发布
> 说明；键名本身含下划线时，推荐用 `with_separator("__")`。

## 19. 错误的来源是查询，不进错误变体

状态：生效（取代 #6 把来源写进取值错误变体的计划）｜影响：design/sources.md、reference/errors.md、plan/roadmap.md

> **2026-11：MoonFMI 需要知道 `ConfigError` 背后的文件或变量，但消息里只有键。**
>
> - `ConfigError` 保持只有数据的八个变体。加来源字段会破坏所有模式匹配和 `Eq` / `Debug`，把来源冻结在抛出时，也让 `Show` 变成唯一能渲染它的地方。
> - `Config::origin_of` 已经能回答「哪一层」，但调用方得自己知道哪些变体带路径。`origin_of_error(cfg, error)` 接这张表：`TypeMismatch`、`InvalidValue`、`UnknownKey`、`MergeConflict` 用路径查；`MissingKey`、`ParseError`、`IoError`、`UnknownFormat` 给 `None`，没做来源追踪的层也给 `None`。
> - `MissingKey` 报不出文件：没有任何来源提供这个键。解析错误发生在 `Config` 存在之前，查询也帮不上；改由 `FileSource` 把路径拼进 `ParseError`，`reference/errors.md` 本来就允许来源这么做。
> - 阶段和退出码映射留在应用层。库返回 `Origin`（数据），不是一句话。
>
> 代价：默认消息仍然没有来源，调用方要多查一次。解析错误的结构化位置（行列 / 字节偏移）和取值错误的逐节点位置不在本次决定里，仍留在路线图。

## 20. 列表合并策略是按键的独立维度，不进 MergeRule

状态：生效（取代 #6「没有代码路径抛 MergeConflict」的结论）｜影响：design/design.md、reference/errors.md、guides/layer-sources.md、plan/roadmap.md

> **2026-11：MoonFMI 需要列表键跨层累加（配置文件默认值加命令行追加）；整体替换迫使每个下游自己绕过合并引擎。**
>
> - 策略放在规则旁边，不塞进规则里：`Config::with_strategy(path, MergeStrategy)`，取值 `Replace` / `Append` / `Union`。`MergeRule` 只管来源排序；做成 `MergeRule::WithStrategies(...)` 变体得嵌套兜底规则，把两个正交的轴搅进一个枚举。
> - 策略按完整点号路径匹配，暂不支持通配符（`path.mbt` 已预留）。只有该路径两侧都是数组时策略才生效；两侧都是表时照常逐 key 递归。
> - `Append` / `Union` 下任一侧是 `null` 算缺席，另一侧保留；其它两侧非数组的情况抛 `MergeConflict(path, left, right)`——#6 保留至今的变体终于有了抛出点，形状就是错误参考里预留的那个。
> - `Union` 用 `Value` 的 `Eq`（只比结构、不看来源）去重，保留首次出现，结果顺序确定：先合上的层在前，正在合的层的新元素在后。
> - 拼接出的数组节点和合表一样取 `over` 的 origin；元素各自保留原来那层的 origin。
> - `Custom(fn)` 完全接管合并，忽略策略；`LiveConfig` 像捕获规则一样捕获策略表，热重载后策略继续生效。
>
> 代价：`Config` / `LiveConfig` 各多一张 `Map[String, MergeStrategy]`；声明路径两侧类型不符时 build 会失败，原来是静默覆盖。

## 21. 解析错误的位置是字段，文件标签留在消息里

状态：生效 | 影响文档：reference/errors.md、design/sources.md、plan/roadmap.md

> **2026-11：roadmap 的结构化解析错误项。`catch` 想拿行号只能解析消息文本，
> 而且每种格式自己嵌一套写法（INI / `.env` 是 `line N:`，JSON 是
> `at line L, column C`）。**
>
> - `ParseError(String)` 改成 `ParseError(String, SourcePosition?)`——对
>   `ConfigError` 的破坏性变更，1.0 前做一次。`SourcePosition` 是
>   `Text(line, column?)`（都从 1 起）或 `Bytes(offset)`（从 0 起）。列号可选，
>   因为 INI / `.env` 是行粒度；编造列号会把编辑器带到错误的字符上。
> - `Show` 把位置渲染在 `parse error` 和消息之间：四种形态；位置是 `None`
>   时保持原来的 `parse error: ...`。
> - 覆盖范围跟着解析器走。XML（`SourceSpan` 起点）和 YAML（`Marker`）直接
>   提取解析器已经返回的结构化位置。INI 和 `.env` 只报行号。JSON 从 `@json`
>   稳定的 `Show` 文本里提取——标准库的 `ParseError` 对包外是抽象的，变体
>   解构不了——文本对不上时降级成 `None`。TOML 和 CBOR 等上游暴露位置。
> - 草案里悬而未决的 `At(label, error)` 包装不加：`FileSource` 仍然把
>   `file '<path>': ` 拼进消息，位置字段原样透传。一种包装约定胜过两种，标签放在哪 #19 已经定了。
> - 位置只存在于「格式的解析器看到文本」的错误上；解析之后才发现的错误
>   （整数范围、字面量推断、提取）没有 span。
>
> 代价：每处 `ParseError` 构造和模式匹配都多了一个字段，跨模块边界破坏性
> 变更（0.3.0）；INI / `.env` 的消息丢了 `line N: ` 前缀，按消息文本做匹配
> 的调用方会感知到。

## 22. 位置表挂在 site 上，格式能填多少填多少

状态：生效 | 影响文档：design/source-map.md、design/sources.md、reference/errors.md、plan/roadmap.md

> **2026-11：core 最后一项 follow-up——取值错误（`TypeMismatch`、
> `InvalidValue`、`UnknownKey`）报得出键名，报不出值在原文的哪里。位置必须
> 在解析时逐节点记下来，并且活过合并。**
>
> - 位置表挂在层的 `OriginSite` 上，不进 `Value` 也不进 `Layer`：合并后
>   赢家的 site 是唯一活下来的按层对象，顺着它查表自动回答「赢的那层」，
>   合并逻辑一行不用动。环境变量、命令行的 site 本来就持有按
>   `KeyPath::to_string()` 索引的「路径 → 变量名」表；这是同一个模式。
> - `OriginSite` 加带默认实现的 `position(KeyPath) -> SourcePosition?`
>   （默认 `None`），`Format` 加带默认实现的 `positions(bytes)` /
>   `positions_path(path, bytes)` 返回位置表（默认空）。现有实现一个不用改；
>   TOML / YAML / CBOR 等上游暴露逐节点位置，和 #21 里解析错误位置的契约
>   同构。
> - 查询镜像 origin 的 API：`Config::position_of` / `position_at` 经
>   `origin_at` 解析，`position_of_error(cfg, error)` 复用 origin 的变体表，
>   `ParseError` 在这里给 `None`——它的位置本来就在错误字段里。`Show` 文本
>   不变；位置是查询，口径同 #19。
> - 键是点号拼接的 `KeyPath::to_string()`，数组元素用数字段
>   （`servers.0.host`），和 `Getter::list` 合成的路径一致；`get_at` 穿不了
>   数组，但查表是纯字符串匹配。来源会解析两次（decode 一次、positions
>   一次）——这是不改 `decode` 签名的代价。
> - JSON 旁路扫描对（已验证合法的）文本只跟踪结构重走一遍，键的转义解码成
>   和树一致的键；重复键和树一样后写者赢。
>
> 代价：实现 positions 的格式每次 collect 解析两次；原始键里带点的在点号
> 形态下有歧义（同环境变量名）；输层的位置合并后消失，同 origin。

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
