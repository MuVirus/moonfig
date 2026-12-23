# decisions 指南

决策记录说明「当时为什么这样定」。它记录已经踩过并定了结论的事；长期的设计叙述放进 `design/`。

## 文件

按主题分组；全局编号 `#N` 贯穿所有文件。

- [`README.zh.md`](README.zh.md) —— 本目录的分工与条目模板
- [`index.md`](index.zh.md) —— 状态索引（ID / 结论 / 状态 / 影响文档）和编号总览，唯一入口。
- [`core-model.md`](core-model.zh.md) —— `Value`、合并规则、浮点加宽、来源追踪。
- [`sources-formats.md`](sources-formats.zh.md) —— 包命名、跨包限制、三个 source、第三方解析器、环境变量分隔符。
- [`extraction.md`](extraction.zh.md) —— JSON 数值边界、`FromConfig`、serde、`derive(FromJson)`。
- [`validation-spec.md`](validation-spec.zh.md) —— 校验、级别、选项规格。
- [`errors-positions.md`](errors-positions.zh.md) —— 错误来源、解析错误位置、逐节点位置。
- [`cli.md`](cli.zh.md) —— 命令行取值风格、开关、负数。

编号、状态和影响文档以 [`index.md`](index.zh.md) 顶部的索引为准；本文件不重复维护一份。

## 规则

- 每个编号标题下写一行 `状态：<状态>｜影响：<路径>`；索引里的同一行必须一致。
- 状态只用 `生效` / `部分被取代` / `已取代` / `作废`；取代关系写在括号里，例如 `生效（取代 #11）`。
- 被取代时两边都写 `#N`：旧条目写 `部分被取代（#N ...）`，新条目写 `生效（取代 #N ...）`。
- `影响` 写相对 `docs/` 的路径，多个用 `、` 分隔；纯实现约定写 `无（仅实现）`。
- 写清日期、实测或证据、结论的代价；没有证据的偏好不写进来。
- 一次决定一条；放进匹配的主题文件，并更新 [`index.md`](index.zh.md) 的索引。全局 `#N` 编号必须连续。
