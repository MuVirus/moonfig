# 能力

> moonfig 目前支持什么、各部分在哪。签名见 `reference/*-api.md`；取舍见 `design/`；
> 计划能力与验收见 [plan/roadmap.md](../plan/roadmap.zh.md#后续方向)。
> 每个 `full` 项的 `位置` 链接同时是它的验收依据；测试就在对应包里。

## 状态

- **full** —— 已实现、有测试、有文档。
- **partial** —— 已实现，但有明确边界。
- **planned** —— 尚未实现，记录在路线图上。

## 核心模型与合并

- **多来源分层合并**
  - 状态：full
  - 位置：[source-api](source-api.zh.md)、[设计 §2](../design/README.zh.md#2-合并)
- **合并规则与按键列表策略**
  - 状态：full
  - 位置：[core-api](core-api.zh.md)、[设计 §2](../design/README.zh.md#2-合并)
- **来源追踪（`origin_of` / `origins` / `origin_of_error`）**
  - 状态：full
  - 位置：[core-api](core-api.zh.md)
- **解析错误位置与逐节点位置**
  - 状态：full
  - 位置：[core-api](core-api.zh.md)、[source-map](../design/source-map.zh.md)
- **零依赖 core；native / wasm / js**
  - 状态：full
  - 位置：[设计 §1](../design/README.zh.md#1-核心类型)

## 格式与来源

- **格式：JSON / INI / `.env` / TOML / YAML / XML / CBOR**
  - 状态：full
  - 位置：[source-api](source-api.zh.md)
- **环境变量来源**
  - 状态：full
  - 位置：[source-api](source-api.zh.md)
- **命令行来源（风格、长短选项、数组、位置、负值）**
  - 状态：full
  - 位置：[source-api](source-api.zh.md)、[cli-args](../design/cli-args.zh.md)
- **远程来源（HTTP、KV、云）**
  - 状态：partial
  - 位置：[source-api](source-api.zh.md) —— Tier 1 HTTP 文件源：`RemoteSource` + `FileFetcher` + `moonfig-http`（`async/http`，端到端已测）；KV/云、watch 待做

## 提取、校验与规格

- **类型化提取：`FromConfig`、serde、`derive(FromJson)`**
  - 状态：full
  - 位置：[extract-api](extract-api.zh.md)
- **校验、级别与诊断**
  - 状态：full
  - 位置：[validate-api](validate-api.zh.md)
- **选项规格与 Markdown 生成**
  - 状态：full
  - 位置：[validate-api](validate-api.zh.md)、[spec](../design/spec.zh.md)
- **脚本 / quick API 与 spec 驱动 CLI 帮助**
  - 状态：full
  - 位置：[quick-api](quick-api.zh.md)、[cli-args](../design/cli-args.zh.md)

## 运行时与组合

- **热更新（轮询）**
  - 状态：partial
  - 位置：[runtime-api](runtime-api.zh.md) —— 轮询任何可重读来源（文件、远程）；无 OS 文件事件
- **加密 / 密钥存储**
  - 状态：full
  - 位置：[secrets-api](secrets-api.zh.md) —— `moonfig-secrets`：加密/解密、`SecretSource`、脱敏
- **值插值（`${path}` / `${env:VAR}`）**
  - 状态：full
  - 位置：[core-api](core-api.zh.md#插值)
- **包含 / 组合与 profile**
  - 状态：partial
  - 位置：[source-api](source-api.zh.md) `include_config`（文件、同格式、非递归）；profiles 见 [core-api](core-api.zh.md#config-与取值)
- **写回（Config → JSON/TOML/YAML）**
  - 状态：partial
  - 位置：[core-api](core-api.zh.md#value) —— JSON / TOML / YAML 文本；Bytes 写成整数数组（数据保留，非类型还原）
- **异步 / 并发读取**
  - 状态：planned
  - 位置：[路线图](../plan/roadmap.zh.md#后续方向)
