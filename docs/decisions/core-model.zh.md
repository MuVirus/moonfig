# 核心模型与合并决策

## 3. `Value` 加 `Bytes` 分支

状态：生效｜影响：design/design.md、design/sources.md

> **2026-10 决定：`Value` 加 `Bytes` 分支。**
> CBOR 是第一个会产出字节串的格式，而 `Value` 原来没有放字节串的地方。
> 加分支的机械成本很低：全库只有两处对 `ValueKind` 做穷尽匹配
> （`ValueKind::name` 和 `to_json`），`merge` / `get_path` / 各个 `get_*`
> 都只匹配自己关心的形状，不用改。加了之后 `Value` 才真的覆盖了所有格式的取值，
> 「提取到结构体」这条主线也不断——结构体里的 `Bytes` 字段能原样提取出来。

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

## 8. `String::compare` 先比长度

状态：生效｜影响：无（仅实现）

> **2026-10 实测：MoonBit 的 `String::compare` 不是字典序，长度不同的字符串先比长度。**
> `String::compare("z", "aa") < 0` 为真；`["db.host", "log.level", "feature.debug"].sort()` 得到
> 按长度递增的顺序，不是字母序。影响：任何「按名字排序」的展示都不能直接依赖 `sort()`，
> 需要字典序时得自己逐字符比较。环境变量的处理顺序只用它保证「确定」，不当作展示顺序。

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
