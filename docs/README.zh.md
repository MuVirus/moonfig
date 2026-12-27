# moonfig 文档

文档入口。项目定位和安装看 [README](../README_ZH.md)。

## 按处境读

| 你现在的处境 | 从这里开始 |
|---|---|
| 第一次用，想先跑起来 | [最小示例](../README_ZH.md#最小示例) → [叠加多来源](guides/layer-sources.zh.md) |
| 要把配置读进结构体 | [提取到结构体：三选一](guides/choose-extraction.zh.md) |
| 查某个能力的完整代码 | [示例](../examples/README.md) |
| 查一条错误消息的原文 | [错误参考](reference/errors.zh.md) |
| 遇到不熟的术语或缩写 | [术语表](glossary.zh.md) |
| 查确切的 API 形状 | [核心 API](reference/core-api.zh.md)、[Source API](reference/source-api.zh.md)、[提取 API](reference/extract-api.zh.md)、[校验 API](reference/validate-api.zh.md)、[运行时 API](reference/runtime-api.zh.md) |
| 看今天支持什么 | [能力矩阵](reference/capabilities.zh.md) |
| 对照通行做法 | [能力域矩阵](reference/capability-matrix-core.zh.md)与[功能面矩阵](reference/matrix/index.zh.md) |
| 改代码，先看模块边界 | [代码区域与文档](#代码区域与文档) |
| 写文档或改文档 | [文档检查](conventions/docs.zh.md)、[写作规则](AGENTS.zh.md) |

## 核心概念

配置从 **Source** 来（内存默认值、文件、环境变量、命令行），由 **Format** 解析成统一的
**Value** 树；`Config` 按 **MergeRule** 把各层叠成一份配置，再按键或结构体读取。
来源追踪记录一个值来自哪一层；热更新轮询文件，失败时保留旧配置。

展开解释和取舍在 `design/`；每个术语的一句话定义见[术语表](glossary.zh.md)；按代码找文档见[代码区域与文档](#代码区域与文档)。

## 代码区域与文档

| 代码 | 先读 |
|---|---|
| `modules/moonfig/core/` | [README.md](design/README.zh.md) |
| `modules/moonfig/core/format/*_format/` | [sources.md](design/sources.zh.md)、[format-detect.md](design/format-detect.zh.md) |
| `modules/moonfig-toml/`、`modules/moonfig-yaml/`、`modules/moonfig-xml/`、`modules/moonfig-cbor/` | [sources.md](design/sources.zh.md) |
| `modules/moonfig/file_source/`、`env_source/`、`cli_source/` | [sources.md](design/sources.zh.md)、[cli-args.md](design/cli-args.zh.md) |
| `modules/moonfig/format_detect/` | [format-detect.md](design/format-detect.zh.md) |
| `modules/moonfig/hot_reload/` | [hot-reload.md](design/hot-reload.zh.md) |
| `modules/moonfig-secrets/secrets/` | [secrets-api.md](reference/secrets-api.zh.md) |
| `FromConfig`、`modules/moonfig/core/from_config.mbt` | [from_config.md](design/from_config.zh.md) |
| `modules/moonfig-serde/serde_bridge/`、`derive(FromJson)` | [extract.md](design/extract.zh.md) |
| 校验 | [validate.md](design/validate.zh.md) |
| 选项规格（`Spec`） | [spec.md](design/spec.zh.md) |
| `modules/moonfig/core/error.mbt`、错误消息 | [errors.md](reference/errors.zh.md) |
| `examples/` | [examples/README.md](../examples/README.md) |
| `scripts/` | [conventions/docs.zh.md](conventions/docs.zh.md) |

## 目录

- `guides/` —— 按任务的操作步骤
- `design/` —— 为什么这样定
- `decisions/` —— 当时为什么这么定
- `plan/` —— 接下来做什么
- `conventions/` —— 贡献者怎么做
- `reference/` —— 具体形状的查阅表
- 子目录索引和写作规则：[AGENTS.zh.md](AGENTS.zh.md)
