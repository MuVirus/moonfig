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
| #3 | `Value` 加 `Bytes` 分支 | 生效 | design/README.md、design/sources.md |
| #4 | JSON 数值的边界 | 生效 | design/extract.md |
| #5 | CBOR 库的选择 | 生效 | design/sources.md |
| #6 | 来源追踪与合并规则 | 部分被取代（#19 用查询解决来源问题；#20 给 MergeConflict 一个抛出点） | design/README.md、design/sources.md、guides/layer-sources.md |
| #7 | 文件、环境变量、命令行三个 source | 部分被取代（#18 改了环境变量的默认分隔符） | design/sources.md、design/cli-args.md、guides/layer-sources.md |
| #8 | `String::compare` 先比长度 | 生效 | 无（仅实现） |
| #9 | 校验 | 生效 | design/validate.md |
| #10 | 浮点加宽与带来源快照 | 生效 | design/README.md、design/sources.md |
| #11 | 手写 `FromConfig` 而不是 derive 标签 | 部分被取代（#13 改了默认提取顺序） | design/from_config.md、design/extract.md、guides/choose-extraction.md |
| #12 | serde 结合走独立包，不进 core | 部分被取代（#15 把它移进独立模块） | design/extract.md |
| #13 | 提取路径的默认顺序 | 生效（取代 #11 的默认顺序） | design/from_config.md、design/extract.md、guides/choose-extraction.md |
| #14 | `derive(FromJson)` 提取标记为实验性 | 生效 | design/extract.md、design/from_config.md、guides/choose-extraction.md |
| #15 | 第三方解析器放进独立模块，不只是独立包 | 生效（取代 #12 的包放置） | design/sources.md、design/extract.md、plan/roadmap.md |
| #16 | 长选项布尔开关可以登记 | 部分被取代（#17 改了取值边界） | design/cli-args.md、guides/layer-sources.md |
| #17 | `Separate` 下负数当值 | 生效（取代 #16 的取值边界） | design/cli-args.md、guides/layer-sources.md |
| #18 | 环境变量分隔符改为显式开启 | 生效（取代 #7 的环境变量分隔符） | design/sources.md、guides/layer-sources.md |
| #19 | 错误的来源是查询，不进错误变体 | 生效（取代 #6 把来源写进取值错误变体的计划） | design/sources.md、reference/errors.md、plan/roadmap.md |
| #20 | 列表合并策略是按键的独立维度，不进 MergeRule | 生效（取代 #6「没有代码路径抛 MergeConflict」的结论） | design/README.md、reference/errors.md、guides/layer-sources.md、plan/roadmap.md |
| #21 | 解析错误的位置是字段，文件标签留在消息里 | 生效 | reference/errors.md、design/sources.md、plan/roadmap.md |
| #22 | 位置表挂在 site 上，格式能填多少填多少 | 生效 | design/source-map.md、design/sources.md、reference/errors.md、plan/roadmap.md |
| #23 | 级别是规则的维度，完整清单靠查询 | 生效 | design/validate.md、plan/roadmap.md |
| #24 | 选项规格是键的单一事实来源 | 生效 | design/spec.md、design/validate.md、plan/roadmap.md |
