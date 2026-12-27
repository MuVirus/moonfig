# 成熟度与缺口：临时计划

本文件是临时执行计划，对应最初五问（测试 / 矩阵 / design / 功能缺口 / 通用性）。执行完勾选 roadmap、删除本文件；不登记、不需要中文副本、不进 pre-commit。

## 1. 测试、覆盖率与工程性

现状：14 个包都有测试文件，`moon test` native 554 / wasm 551 通过；`from_config` 覆盖 100%、`serde_bridge` 94%，库整体 88%（full_summary，CI 门槛 85%）；属行为 / 回归测试，非严格 TDD。

- [x] **覆盖率门槛**: CI 只统计 `modules/`，低于阈值失败
  - 验收：库覆盖率 <78% 时 CI 变红。
  - 来源：[scripts/check-coverage.mbtx](../../scripts/check-coverage.mbtx)
- [x] **门槛到 80%**: CI 门槛从 78% 提到 80%（当前库覆盖约 81%）
  - 验收：低于 80% 时 CI 失败。
- [x] **覆盖率到 82%**: 补 from_config / serde_bridge / json extract 未覆盖分支
  - 验收：库覆盖率 ≥82%，CI 门槛同步提高。
  - 来源：[scripts/check-coverage.mbtx](../../scripts/check-coverage.mbtx)
- [x] **补齐未覆盖分支**: from_config 到 100%，serde_bridge 到 94%，xml/json 边角补测
  - 验收：from_config 无未覆盖行；serde_bridge 剩余仅 Eof 兜底与错误映射。
  - 来源：[from_config_test.mbt](../../modules/moonfig/core/from_config_test.mbt)、[serde_bridge_test.mbt](../../modules/moonfig-serde/serde_bridge/serde_bridge_test.mbt)
- [x] **property 测试**: 合并的幂等 / 结合性、值往返
  - 验收：至少一组 property 测试入库并稳定通过。
  - 来源：[core_wbtest.mbt](../../modules/moonfig/core/core_wbtest.mbt)
- [x] **TDD 定位说明**: 在测试规范里写明是行为驱动、非严格 TDD
  - 验收：文档写清定位与要求。
  - 来源：[testing.md](../conventions/testing.md)

## 2. 能力 / 缺口 / 验收矩阵

现状：已有能力矩阵（能力 + 状态 + 位置）与路线图（缺口任务 + 验收）。

- [x] **能力矩阵**: 每能力标注 full / partial / planned 与位置
  - 验收：矩阵覆盖核心能力，缺口指向路线图。
  - 来源：[capabilities.md](../reference/capabilities.md)
- [x] **外部能力对齐矩阵**: 按核心 / 来源 / 运行时三份永久矩阵
  - 验收：能力域 × 现状 × 通行做法 × 目标 × 验收，供后续对齐。
  - 来源：[core](../reference/capability-matrix-core.md)、[sources](../reference/capability-matrix-sources.md)、[runtime](../reference/capability-matrix-runtime.md)、[feature matrices](../reference/matrix/index.md)
- [x] **矩阵状态校验**: check-docs 校验矩阵每行状态合法
  - 验收：状态不是 full / partial / planned 时检查失败。
  - 来源：[scripts/check-docs.mbtx](../../scripts/check-docs.mbtx)
- [x] **验收来源**: 每个 full 能力在矩阵里指向其验收用例或文档
  - 验收：矩阵每行都能追到验收依据。

## 3. design：人读、架构图、支持功能

现状：`design/README` 有主线图与能力图，各分文档有图；实现细节在代码，用法在 reference。

- [x] **能力总览**: design 概述里有能力图与清单
  - 验收：能力图用 Mermaid，中英成对。
  - 来源：[design/README.md](../design/README.md)
- [x] **补图**: 来源→格式→Config、提取三路径、校验与诊断、热更新一轮
  - 验收：每张图用 Mermaid，中英配对，无 ASCII 图。
  - 来源：[design/README.md](../design/README.md)、[validate.md](../design/validate.md)
- [x] **术语补全**: glossary 增补 interpolation / profile / write-back / quick
  - 验收：术语表覆盖 B2 新概念。
  - 来源：[glossary.md](../glossary.md)

## 4. 成熟度与功能缺口

现状：核心读写 / 合并 / 校验 / 来源已成熟；B2 补了插值、profile、写回（JSON / TOML / YAML）与 include。剩余缺口按值排序，优先高价值项。

- [x] **值插值**: `${path}` 与 `${env:VAR}`（resolver 注入）
  - 验收：整串保留类型、成环 / 缺失报错。
  - 来源：[core-api#interpolation](../reference/core-api.md#interpolation)
- [x] **profile 与组合**: 命名 profile 覆盖；组合等于分层来源
  - 验收：`with_profile` 覆盖并删除 profiles。
  - 来源：[core-api#config-and-getters](../reference/core-api.md#config-and-getters)
- [x] **写回（JSON）**: `Value` 渲染为 JSON 文本
  - 验收：标量 / 数组 / 表可渲染。
  - 来源：[core-api#value](../reference/core-api.md#value)
- [x] **写回 TOML/YAML**: 新增 `to_toml_text` / `to_yaml_text`
  - 验收：标量 / 数组 / 表按各格式渲染，有测试。
  - 来源：[toml writeback](../../modules/moonfig-toml/toml_format/writeback.mbt)、[yaml writeback](../../modules/moonfig-yaml/yaml_format/writeback.mbt)
- [x] **写回 Bytes（数据保留）**: JSON / TOML / YAML 把 Bytes 写成整数数组
  - 验收：Bytes 渲染为整数数组，数据不丢（非类型还原）。
  - 来源：[core writeback](../../modules/moonfig/core/writeback.mbt)
- [x] **include（文件组合）**: `include_config` 读 include 列表作低层
  - 验收：include 合并为一层，主文件覆盖同键，origin 指向文件。
  - 来源：[file_source include](../../modules/moonfig/file_source/include.mbt)
- [x] **远程 Tier 1**: HTTP(S) 文件源
  - 验收：远程文件端到端；刷新失败保留旧快照；origin 报 URL 与版本。
  - 来源：[roadmap#remote-configuration](../plan/roadmap.md#remote-configuration)
  - [x] **远程核心**: 传输无关 `RemoteSource` + 注入 `Fetcher`
    - 验收：`FetchResponse`（bytes+etag+not_modified）、ETag 条件缓存、重试；origin 报 URL；并参与 `LiveConfig` 轮询（有测试）。
    - 来源：[remote_source.mbt](../../modules/moonfig/remote_source/remote_source.mbt)
  - [x] **HTTP 语义**: `HttpFetcher`（GET / If-None-Match / 304 / ETag / 鉴权头）over 注入的 `HttpTransport`
    - 验收：200 取字节+ETag、304 视为未变、非 2xx 报错、条件/鉴权头下发；有测试。
    - 来源：[http_fetcher.mbt](../../modules/moonfig/http_source/http_fetcher.mbt)
  - [x] **HTTP 线协议**: `SocketTransport`（序列化 GET、解析状态/头部/body、304）over 注入的 `Connector`
    - 验收：请求含 Host / If-None-Match，响应解析状态/头部/body；有测试。
    - 来源：[socket_transport.mbt](../../modules/moonfig/http_source/socket_transport.mbt)
  - [x] **HTTP 客户端（async/http）**: `moonfig-http` 模块的 `fetch_http` / `load_http_value`（native），`classify` 纯逻辑
    - 验收：200+ETag、304 未变、非 2xx 报错；`classify` 有测试；整包在 native 测试通过。
    - 来源：[remote_http.mbt](../../modules/moonfig-http/http_source/remote_http.mbt)
- [x] **加密 / 密钥**: 独立可选包，不破坏 core 零依赖
  - 验收：敏感字段加密存储，错误 / 来源脱敏。
  - 来源：[secrets-api](../reference/secrets-api.md)
- [ ] **异步 / 并发**: 文档化线程 / 异步读取模型
  - 验收：有模型说明与对应测试。

## 5. 通用性 / CLI / moonx 易用性

现状：core 零依赖、可在 wasm（moonx）用；已有 `Spec` 驱动的一键 API。

- [x] **quick API**: Spec 驱动、`--help`、args + env + 默认 + 校验
  - 验收：moonx 脚本一行读配置；帮助列出 Spec 选项。
  - 来源：[quick-api.md](../reference/quick-api.md)
- [x] **`--version`**: `load` 支持版本号
  - 验收：`--version` 打印版本并退出 0。
  - 来源：[quick-api.md](../reference/quick-api.md)
- [x] **插值默认值**: `${VAR:-default}`
  - 验收：未设置时用默认值。
  - 来源：[core-api#interpolation](../reference/core-api.md#interpolation)
- [x] **Spec 短选项 + env 帮助**: `with_short`、`Spec::to_env_help`
  - 验收：短选项可用；环境变量帮助可打印。
  - 来源：[quick-api.md](../reference/quick-api.md)
- [ ] **moonx 示例**: 一个 moonx 脚本一行读配置的示例
  - 验收：示例加入 `examples/` 并通过输出比对。
- [x] **示例 / 基准**: quick / 插值 / profile / 写回 example + merge 基准
  - 验收：示例输出块与 README 一致（CI 比对），基准可跑。
  - 来源：[examples/README.md](../../examples/README.md)、[benchmarks/README.md](../../benchmarks/README.md)
