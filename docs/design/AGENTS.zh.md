# design 指南

设计文档讲「为什么这样定」：取舍、边界、坑。操作步骤写 `../guides/`，确切的形状与签名写
`../reference/`，可运行证明写 `../../examples/`。

## 目的

- [README.zh.md](README.zh.md) 是当前架构面向人类的概览。
- 一页一个设计，按主题命名；加进下面的文件清单。
- 只描述当前架构。目标或未来架构写进 `../plan/` 或决策记录；历史留在 `../decisions/`。

## 文件

- [`README.zh.md`](README.zh.md) —— 主线与核心数据模型（概览）
- [`sources.zh.md`](sources.zh.md) —— Source / Format 接口、core 边界、package 划分、来源追踪、第三方解析器的取舍
- [`source-map.zh.md`](source-map.zh.md) —— 逐节点位置：site 上的位置表、格式能填多少填多少、`position_of_error` 查询
- [`cli-args.zh.md`](cli-args.zh.md) —— 命令行参数：取值风格、短选项登记、数组声明、位置映射、冲突与来源标签
- [`extract.zh.md`](extract.zh.md) —— 提取到结构体：三条路径（`FromConfig`、serde、实验性的 `derive(FromJson)`）
- [`from_config.zh.md`](from_config.zh.md) —— 默认提取路径：`FromConfig`、`Getter` 方法族与严格性
- [`validate.zh.md`](validate.zh.md) —— 校验：按键规则表、结构体 `Validate`、未知键、错误
- [`spec.zh.md`](spec.zh.md) —— 选项规格：一张表驱动规则、未知键、默认值与文档
- [`format-detect.zh.md`](format-detect.zh.md) —— 自动发现格式：后缀优先、内容判断、候选顺序
- [`hot-reload.zh.md`](hot-reload.zh.md) —— 热更新：快照替换、文件轮询、失败保留旧配置

## 模板

```markdown
# <主题>

> **结论**：<一句话结论>
> **权威边界**：<规范还是导览>
> **不覆盖**：<其余内容在哪>

<引言段>

## <小节>
<为什么这样定>
```

## 规则

- 写「为什么这样定」：结论先行，再给取舍、边界、代价。
- 开头三行固定写 `结论`、`权威边界`（这篇是规范还是导览）、`不覆盖`；检查脚本会验证。
- 规范类结论写清谁说了算：签名以 `.mbti` 为准，行为以本文为准。
- 历史只留在 `../decisions/`；用现在时，不写「原来……后来……」。
- 设计文档描述**当前**架构，写给人类看。目标或未来架构写进 `../plan/` 或决策记录，不写在这里。
- 图用 Mermaid（`mermaid` 代码块）画，不用 ASCII 画图；检查脚本不校验图，正确性靠 review。
- API 表面（签名、枚举、入口）放在 `../reference/*-api.md`；设计文档保持叙述，改为链接过去，不内嵌代码。
- 新增文件后加进上面的文件清单。
