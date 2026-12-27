# reference 指南

参考页是查阅表，不是叙述。它给具体形状一个唯一权威位置，避免多篇文档各抄一份。

## 文件

- [`README.zh.md`](README.zh.md) —— 本目录的分工与表格模板
- [`errors.zh.md`](errors.zh.md) —— `ConfigError` 每个变体：字段、触发条件、消息原文
- [`capabilities.zh.md`](capabilities.zh.md) —— 今天支持什么，带状态与位置
- [`capability-matrix-core.zh.md`](capability-matrix-core.zh.md) —— 对齐矩阵：数据模型与读取路径
- [`capability-matrix-sources.zh.md`](capability-matrix-sources.zh.md) —— 对齐矩阵：来源、格式、远程访问
- [`capability-matrix-runtime.zh.md`](capability-matrix-runtime.zh.md) —— 对齐矩阵：运行时、质量、平台
- [`matrix/`](matrix/index.zh.md) —— 各功能面矩阵（格式、来源、命令行、提取、校验、远程……）
- [`quick-api.zh.md`](quick-api.zh.md) —— `Spec` 驱动的 `load` / `build` 一步到位，外加 `CliSource::from_spec`
- [`core-api.zh.md`](core-api.zh.md) —— `Value`、合并、`Config` 与取值、来源与位置查询
- [`source-api.zh.md`](source-api.zh.md) —— Source / Format / Locator / OriginSite、六种 source、格式检测
- [`secrets-api.zh.md`](secrets-api.zh.md) —— `SecretKey`、加密/解密值、`SecretSource`、脱敏
- [`extract-api.zh.md`](extract-api.zh.md) —— `FromConfig` + `Getter`、serde、实验性 `derive(FromJson)`
- [`validate-api.zh.md`](validate-api.zh.md) —— `Rule`、`Validate`、诊断、`OptionSpec` / `Spec`
- [`runtime-api.zh.md`](runtime-api.zh.md) —— `build_live`、`LiveConfig`、`Watcher`

## 规则

- 一页只放一类具体对象：一个错误类型、一张 API 签名表、一份环境变量清单。
- 参考页对描述的对象是规范；代码实现是另一半。链到代码，不重复实现细节。
- 每一行都要能脱离上下文使用：写清场景、字段、触发条件和输出。
- 能力视图（`capabilities.md`、`capability-matrix-*.md`）沿用功能面布局：章节标题、`- **项名**`、子列表第一条写状态，不强制用表格。
- 代码变了，同一次改动里更新参考页；其他文档链到这里，不复制表格。
- 新增文件后在本文件登记。
