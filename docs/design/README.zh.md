# moonfig 设计

> **结论**：主线是「多 Source → 统一表示 → 分层合并 → 取值 / 提取到结构体 / 校验」，先做能跑通的最小闭环。
> **权威边界**：导览——类型和函数签名以 `.mbti` 与代码为准，本文解释数据模型和取舍。
> **不覆盖**：操作步骤见 [../guides/](../guides/README.zh.md)，确切的形状与签名见 [../reference/](../reference/README.zh.md)，历史见 [../decisions/index.md](../decisions/index.zh.md)。

这是**当前**架构面向人类的概览。怎么加一页设计、页面模板见 [AGENTS.md](AGENTS.zh.md)。

主线一张图：

```mermaid
flowchart TD
  S["来源：内存 / 文件 / 环境变量 / 命令行"] --> L["Layer { value, origin }"]
  L --> V["Value 树"]
  V --> M["合并（MergeRule + 按键 MergeStrategy）"]
  M --> C["Config"]
  C --> G["get_* / get_struct"]
  C --> D["validate / diagnose"]
```

## 1. 核心类型

_确切的形状与签名见 [core-api](../reference/core-api.zh.md)。_

`origin` 只存一个指向 `OriginSite` 的引用，不存 label 字符串。`OriginSite` 是来源自己的对象，
提供 `kind`、`describe(KeyPath)` 和可选的 `locator`；label 在 `Origin::label()` 里按需生成。

`Source::collect` 返回 `Layer { value, origin }`，一层的值和它的 site 一起产出。`Config` 把 site
递归补到整棵树；已经有 site 的节点不覆盖，组合来源可以先用 `Value::with_origin` 给子树标不同的 site。

`KeyPath` 是结构化的键路径（`["db", "port"]`），点号串只在 `origin_of` / `get_path` 的 API
边界解析一次；`origin_of` / `origins()` 返回 `Origin`，用 `path()` 拿层级，用 `label()` 拿展示文本。

`Value::from_literal(StringView)` 把一段字面文本猜成配置值（`Bool` / `Int64` / `Float` /
字符串），环境变量和命令行共用这一套，规则见 [sources.md](sources.zh.md)。

## 2. 合并

三条规则：

- 都是 `Table` → 递归逐 key 合并
- 其它 → `over` 覆盖 `base`
- 数组**整体替换**，不拼接

### 列表合并策略

按键可以用 `Config::with_strategy(path, strategy)` 声明自己这份列表怎么合：

- 策略只在该路径「两侧都是数组」时生效；两侧都是表时照常逐 key 递归。
- `Append` / `Union` 下任一侧是 `null` 算缺席，另一侧保留；其它两侧非数组的情况抛 `MergeConflict(path, left, right)`。
- 拼接出的数组节点和合表一样取 `over` 的 origin；元素各自保留原来那层的 origin。
- 策略与 `MergeRule` 正交：`LastWins` 下配置文件先进、命令行后进，`Append` 的结果就是「配置文件在前、命令行在后」。`Custom(fn)` 完全接管合并，策略对它不生效。

## 3. 配置对象与取值

`Config` 持有 `sources`、`rule`、`value` 三个字段：`add` 只 append，`build` 按 `rule` 把 Source 逐个 merge 成一棵树，之后的 `get_*` 都从这棵树按路径取值。它不认识具体格式，只认识 `Source`。

`MergeRule` 默认 `LastWins`（后加覆盖先加），另有 `FirstWins`、`ByKind(Array[SourceKind])` 和 `Custom(fn)`。规则是整份 `Config` 的，不做单层特殊；要单层特殊就给 `Source` 包一层。`ByKind` 的数组按优先级从高到低写，没列出的 kind 排在最后，同一档内后加的赢；`Custom(fn)` 收到「已经合好的部分」和「下一层」，返回新的部分。列表键还可以用 `with_strategy` 按键声明 `MergeStrategy`（`Append` / `Union`），与规则相互独立，见第 2 节。

- 路径用点号展开：`"db.host"` → `Table{"db": Table{"host": ...}}`
- `get_*` 缺 key → **报错，不返回默认值**（默认值应该由 `MemorySource` 提供，那才是它的职责）；`get_opt_*` 一族对缺失或 `null` 的键返回 `None`，类型不符或越界仍然报错
- 只读几个键、不需要结构体时用扁平的 `get_*` / `get_opt_*`；要把整棵子树一次填进类型时用 `get_struct`，见 [from_config.md](from_config.zh.md)
- `get_float` 默认把 `Int` 加宽成 `Double`，超出 2^53 时按浮点精度近似；`get_float_strict` 只接受 `Float`。反方向（`Float` → 整数）始终报错，不截断
- `Config::snapshot()` 导出 `Array[Entry]`，每条是路径、值、来源；`origins()` 从同一套遍历里取来源。表节点递归，数组当叶子

需要配置文件变化后自动重读时，用 `build_live()` 保留来源清单，见 [hot-reload.md](hot-reload.zh.md)。

## 4. 错误

`ConfigError` 是唯一跨库边界的错误类型。变体字段、触发条件和 `Show` 原文见 [errors.md](../reference/errors.zh.md)；枚举和 `Show` 实现见 `core/error.mbt`。

唯一体验标准：用户看到错误，能立刻知道**哪个键、期望什么、实际什么**。

`IoError` 和 `ParseError` 分开：读不到和读到了但解析不了是两回事，混在一起会让用户去查格式。
`MergeConflict` 只在声明了列表合并策略（第 2 节）的键两侧出现非数组值时抛出；其余合并仍是覆盖，不做类型冲突判定。

## 5. 能力

今天支持什么（确切形状见 [reference](../reference/capabilities.zh.md)，计划项见
[路线图](../plan/roadmap.zh.md#后续方向)）。

```mermaid
flowchart LR
  src["来源：内存 / 文件 / 环境变量 / 命令行"] --> val["Value"]
  val --> read["读取：get_* / get_struct"]
  val --> check["校验：validate / diagnose"]
  val --> prov["来源 / 位置查询"]
  live["LiveConfig（轮询）"] --> val
```

- **来源**：内存、文件、环境变量、命令行；分层合并，带规则与按键列表策略。
- **格式**：JSON、INI、`.env`、TOML、YAML、XML、CBOR。
- **读取**：`get_*` 与 `get_struct`；提取走 `FromConfig`、serde、`derive(FromJson)`。
- **检查**：`Rule` / `Validate` / 级别 / `diagnose`；`Spec` 派生规则、默认值与文档。
- **来源证据**：`origin_of` / `origins` / `origin_of_error`，以及解析错误与逐节点位置。
- **运行时**：轮询热更新，失败保留旧配置。
- **脚本 / CLI**：`@quick.load(spec)` 读 argv、补默认值、校验，并由一张 `Spec` 生成 `--help`。

## 相关设计文档

- [sources.md](sources.zh.md) —— Source / Format 模型、package 划分与来源追踪
- [extract.md](extract.zh.md) —— 提取到结构体：`FromConfig`、serde 与实验性的 `derive(FromJson)`
- [from_config.md](from_config.zh.md) —— 默认提取路径：`FromConfig`、`Getter` 语义、原生 `Int64`
- [validate.md](validate.zh.md) —— 校验：按键规则表、结构体 `Validate`、未知键
- [spec.md](spec.zh.md) —— 声明式选项规格
- [cli-args.md](cli-args.zh.md) —— 命令行参数
- [format-detect.md](format-detect.zh.md) —— 自动发现格式
- [source-map.md](source-map.zh.md) —— 逐节点源码位置
- [hot-reload.md](hot-reload.zh.md) —— 热更新
- [../decisions/index.md](../decisions/index.zh.md) —— 决策记录
