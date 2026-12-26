# 能力

> moonfig 目前支持什么、各部分在哪。签名见 `reference/*-api.md`；取舍见 `design/`；
> 计划能力与验收见 [plan/roadmap.md](../plan/roadmap.zh.md#后续方向)。
> 每个 `full` 行的 `位置` 链接同时是它的验收依据；测试就在对应包里。

## 状态

- **full** —— 已实现、有测试、有文档。
- **partial** —— 已实现，但有明确边界。
- **planned** —— 尚未实现，记录在路线图上。

## 矩阵

| 能力 | 状态 | 位置 |
|---|---|---|
| 多来源分层合并 | full | [source-api](source-api.zh.md)、[设计 §2](../design/README.zh.md#2-合并) |
| 合并规则与按键列表策略 | full | [core-api](core-api.zh.md)、[设计 §2](../design/README.zh.md#2-合并) |
| 格式：JSON / INI / `.env` / TOML / YAML / XML / CBOR | full | [source-api](source-api.zh.md) |
| 环境变量来源 | full | [source-api](source-api.zh.md) |
| 命令行来源（风格、长短选项、数组、位置、负值） | full | [source-api](source-api.zh.md)、[cli-args](../design/cli-args.zh.md) |
| 类型化提取：`FromConfig`、serde、`derive(FromJson)` | full | [extract-api](extract-api.zh.md) |
| 校验、级别与诊断 | full | [validate-api](validate-api.zh.md) |
| 选项规格与 Markdown 生成 | full | [validate-api](validate-api.zh.md)、[spec](../design/spec.zh.md) |
| 来源追踪（`origin_of` / `origins` / `origin_of_error`） | full | [core-api](core-api.zh.md) |
| 解析错误位置与逐节点位置 | full | [core-api](core-api.zh.md)、[source-map](../design/source-map.zh.md) |
| 零依赖 core；native / wasm / js | full | [设计 §1](../design/README.zh.md#1-核心类型) |
| 热更新（轮询） | partial | [runtime-api](runtime-api.zh.md) —— 轮询任何可重读来源（文件、远程）；无 OS 文件事件 |
| 远程来源（HTTP、KV、云） | partial | [source-api](source-api.zh.md) —— `RemoteSource` + `FileFetcher` + `moonfig-http`（`async/http`）；KV/云、watch 待做 |
| 加密 / 密钥存储 | planned | [路线图](../plan/roadmap.zh.md#后续方向) |
| 值插值（`${path}` / `${env:VAR}`） | full | [core-api](core-api.zh.md#插值) |
| 包含 / 组合与 profile | partial | [source-api](source-api.zh.md) `include_config`（文件、同格式、非递归）；profiles 见 [core-api](core-api.zh.md#config-与取值) |
| 写回（Config → JSON/TOML/YAML） | partial | [core-api](core-api.zh.md#value) —— JSON / TOML / YAML 文本；Bytes 写成整数数组（数据保留，非类型还原） |
| 脚本 / quick API 与 spec 驱动 CLI 帮助 | full | [quick-api](quick-api.zh.md)、[cli-args](../design/cli-args.zh.md) |
| 异步 / 并发读取 | planned | [路线图](../plan/roadmap.zh.md#后续方向) |
