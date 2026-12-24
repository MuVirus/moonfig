# moonfig 路线图

常驻路线图：只写方向、阶段成果与验收。字段与实现级的工作放临时计划。当前重点见
[priority.md](priority.zh.md)。

状态：✅ 已完成（维护中）、🚧 进行中、⬜ 未开始。每条写清验收，完成后链接来源。

## 核心　✅

方向：统一的内存表示、按键合并、按键或结构体取值，外加校验，所有 target 可用。

- [x] **数据模型**：一棵 `Value` 树覆盖各格式的取值
  - 验收：`get_*` 能从合并后的树按路径取值。
  - 来源：[core-api](../reference/core-api.zh.md)
- [x] **合并**：按键合并、数组整体替换、按键列表策略
  - 验收：`MergeRule` 排序来源，`with_strategy` 生效，两侧非数组抛 `MergeConflict`。
  - 来源：[设计 §2](../design/README.zh.md#2-合并)
- [x] **取值**：`get_*` / `get_opt_*` / `get_struct`
  - 验收：缺 key 报 `MissingKey`，类型不符报 `TypeMismatch`。
  - 来源：[设计 §3](../design/README.zh.md#3-配置对象与取值)
- [x] **来源追踪**：`origin_of` / `origins` / `origin_of_error`
  - 验收：能报出值或错误背后的赢家层。
  - 来源：[sources](../design/sources.zh.md#来源追踪)
- [x] **结构体提取**：默认 `FromConfig`，可选 `derive(FromJson)` 与 serde
  - 验收：三条路径都能提取，默认 `FromConfig`。
  - 来源：[extract-api](../reference/extract-api.zh.md)
- [x] **错误与位置**：结构化 `ParseError` 位置与 `position_of_error`
  - 验收：解析错误带位置，取值错误能按查询取到位置。
  - 来源：[errors](../reference/errors.zh.md)、[source-map](../design/source-map.zh.md)
- [x] **脚本 / quick API**：一次调用从 args（可选 env）构建配置，带 `--help`
  - 验收：moonx 脚本一行读到配置；帮助列出 `Spec` 里的选项。
  - 来源：[quick-api](../reference/quick-api.zh.md)
- [x] **值插值**：`${path}` / `${env:VAR}` 由 `Config::expand` / `expand_with` 解析
  - 验收：引用能解析到其它键，或经 resolver 解析环境变量；成环或缺失报 `Interpolation`。
  - 来源：[core-api](../reference/core-api.zh.md#插值)
- [x] **Profiles 与组合**：把 `profiles.<name>` 盖在根上；用分层的来源做组合
  - 验收：`with_profile(name)` 覆盖对应 profile 并删掉 `profiles`；叠加来源即组合。
  - 来源：[core-api](../reference/core-api.zh.md#config-与取值)
- [x] **从文件 include**：`include_config` 把文件的 `include` 列表作为低层合并
  - 验收：include 合并为主文件之下，主文件覆盖同键，origin 指向文件。
  - 来源：[source-api](../reference/source-api.zh.md)
- [x] **写回**：把 `Value` 渲染成 JSON / TOML / YAML 文本
  - 验收：标量、数组、表按各格式渲染；字节串渲染成整数数组（数据保留，非类型还原）。
  - 来源：[core-api](../reference/core-api.zh.md#value)

## 多格式　✅

方向：每种格式都解析成同一个 `Value`；换格式不改声明。

- [x] **内置格式**：JSON / INI / `.env`，手写
  - 验收：三者都解析成 `Value`，无第三方依赖。
  - 来源：[sources](../design/sources.zh.md)
- [x] **第三方格式**：TOML / YAML / XML / CBOR，各成一个模块
  - 验收：用哪个模块才 `moon add` 哪个解析器；core 只依赖 `moonbitlang/x`。
  - 来源：[决策 #15](../decisions/sources-formats.zh.md#15-第三方解析器放进独立模块不只是独立包)

## 外部 Source　✅

方向：把外部世界（文件、环境变量、argv）读进配置；core 不碰 IO。

- [x] **文件**：`FileSource`
  - 验收：通过 `Format` 读文件；失败报 `IoError`。
  - 来源：[source-api](../reference/source-api.zh.md)
- [x] **环境变量**：`EnvSource`
  - 验收：默认只按 `.` 分层，`with_separator` 才开启更多。
  - 来源：[sources](../design/sources.zh.md)
- [x] **命令行**：`CliSource`
  - 验收：一个来源只用一种取值风格；短选项要登记。
  - 来源：[cli-args](../design/cli-args.zh.md)
- [x] **分层**：任意来源组合，按加入顺序
  - 验收：默认后加者赢，`MergeRule` 可改。
  - 来源：[source-api](../reference/source-api.zh.md)

## 校验　✅

方向：启动时校验——按键 `Rule`、结构体 `Validate`、级别与 `diagnose`，以及声明式选项规格。

- [x] **规则与结构体校验**
  - 验收：缺失路径报 `MissingKey`；违反约束报 `InvalidValue` / `UnknownKey`。
  - 来源：[validate-api](../reference/validate-api.zh.md)
- [x] **级别与诊断**
  - 验收：警告不使 `validate` 失败；`diagnose` 列出两种级别。
  - 来源：[validate](../design/validate.zh.md)
- [x] **选项规格 `Spec`**
  - 验收：一张表派生出规则、未知键、默认值与文档。
  - 来源：[spec](../design/spec.zh.md)

## 自动发现格式　✅

方向：后缀优先，其次按候选顺序看内容，都不像则 `UnknownFormat`。

- [x] **后缀优先、内容嗅探**
  - 验收：已知后缀直接胜出；无后缀时按候选顺序尝试；都不匹配报 `UnknownFormat`。
  - 来源：[format-detect](../design/format-detect.zh.md)

## 热更新（轮询）　✅

方向：文件变化后重读重合并；重载失败保留旧配置。

- [x] **快照替换与轮询**
  - 验收：`poll` 仅在成功时替换快照；失败保留旧快照。
  - 来源：[hot-reload](../design/hot-reload.zh.md)
- [ ] **原生 OS 文件事件**：inotify / kqueue / ReadDirectoryChangesW
  - 验收：文件变化无需轮询即可触发；`watch` 用法不变。

## 远程配置　⬜

方向：把远端当作 `Source`（字节或键值对）；复用解析、合并、校验、来源与热更新。

- [ ] **Tier 1 —— 通用 HTTP(S) 文件源**：URL + 可选格式、鉴权、超时重试、条件请求、本地缓存
  - 验收：远程文件端到端可用；刷新失败保留旧快照；`origin` 报 URL 与版本。
- [ ] **Tier 2 —— KV / 配置中心**：etcd、Consul、Nacos、Apollo 等 + watch
  - 验收：共享的 KV + watch 抽象，至少接一个 KV 和一个配置中心。
- [ ] **Tier 3 —— 云参数与密钥服务**：AWS / Azure / GCP / Vault
  - 验收：一个云服务通过原生鉴权读到参数和密钥，错误与 `origin` 中脱敏。
- [ ] **Tier 4 —— 存储与特性开关源**
  - 验收：tier 1–3 之后再定。

## 后续方向　⬜

方向：尚未排期的大方向。

- [ ] **加密存储**：敏感值的加密解析与安全存储
  - 验收：敏感字段加密解析与存储，仍能被取值读到。
- [ ] **预处理**：在不改源数据的前提下加工现有配置文本或数据
  - 验收：解析前有一层预处理；来源仍指向原数据。
- [ ] **异步 / 并发读取**：跨任务共享配置且无数据竞争
  - 验收：有文档化的线程 / 异步模型与相应测试。

## 依赖关系

```mermaid
graph LR
  core[核心] --> formats[多格式]
  core --> validation[校验]
  formats --> sources[外部 Source]
  sources --> detect[自动发现格式]
  detect --> reload[热更新]
```

「校验」与「多格式」互不阻塞；「自动发现格式」要多于一种格式才有意义；「远程配置」
建立在「外部 Source」和「自动发现格式」之上，并复用「热更新」。
