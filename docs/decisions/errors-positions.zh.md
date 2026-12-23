# 错误与位置决策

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
