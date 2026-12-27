# 功能面页面指南

二级功能面页面，一个笼统功能一个文件，列出具体项及状态。标题只用功能名（不加
`功能面 ——` 前缀）。

## 文件

- [`index.md`](index.zh.md) —— 索引与状态说明
- [`feature-formats.md`](feature-formats.zh.md) —— 各格式的读 / 写 / 位置 / 边角行为
- [`feature-sources.md`](feature-sources.zh.md) —— 文件、环境变量、命令行、内存来源与检测
- [`feature-cli.md`](feature-cli.zh.md) —— 取值风格、长短选项、数组、位置、负值
- [`feature-extraction.md`](feature-extraction.zh.md) —— FromConfig、serde、derive(FromJson)
- [`feature-validation.md`](feature-validation.zh.md) —— 规则种类、级别、诊断、规格
- [`feature-remote.md`](feature-remote.zh.md) —— 协议、客户端、后端、鉴权、缓存、watch
- [`feature-secrets.md`](feature-secrets.zh.md) —— 敏感值加密与脱敏：算法、令牌格式、密钥来源、脱敏
- [`feature-interpolation.md`](feature-interpolation.zh.md) —— `${path}` / `${env:VAR}` 插值
- [`feature-profiles.md`](feature-profiles.zh.md) —— profile 与文件 include
- [`feature-writeback.md`](feature-writeback.zh.md) —— 把值写回文本
- [`feature-hot-reload.md`](feature-hot-reload.zh.md) —— 轮询重载功能面
- [`feature-errors.md`](feature-errors.zh.md) —— 错误变体与源码位置
- [`feature-quick.md`](feature-quick.zh.md) —— quick API 与 Spec 驱动 CLI

## 规则

- 布局：用章节标题分组具体项；不用 `维度` 列，也不强制用表格。
- 条目：`- **项名**`，必须是一个具体对象（算法、格式、构造函数、选项、后端），不能用笼统类别；同类另一项在同一标题下另起一条。
- 详情：条目下的子列表，第一条写 `状态：full|partial|planned`（或 `experimental`），其余一条一个事实。
- 范围：一个页面把一个笼统路线图条目展开成具体功能项；路线图条目链到它，共用页面须清楚覆盖每个条目；`full` 项链验收来源。
- 同步更新 `index.md`；只写匿名通行做法。
