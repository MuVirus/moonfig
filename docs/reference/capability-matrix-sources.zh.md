# 来源能力

> 来源、格式与远程访问的永久对齐视图。状态：`full` / `partial` / `planned`。
> 当前状态视图另见 [capabilities.md](capabilities.zh.md)。

## 本地来源与格式

- **文件来源**
  - 状态：full
  - 通行做法：读路径、按格式解析
  - 目标：保持
  - 验收：[capabilities](capabilities.zh.md)
- **环境变量**
  - 状态：full
  - 通行做法：前缀、可选分隔符
  - 目标：保持
  - 验收：[capabilities](capabilities.zh.md)
- **命令行**
  - 状态：full
  - 通行做法：取值风格、长短选项、数组、位置参数
  - 目标：保持
  - 验收：[capabilities](capabilities.zh.md)
- **内存 / 字符串 / 字节来源**
  - 状态：full
  - 通行做法：供默认值与测试的内存层
  - 目标：保持
  - 验收：[capabilities](capabilities.zh.md)
- **格式自动检测**
  - 状态：full
  - 通行做法：后缀优先，再按内容嗅探
  - 目标：保持
  - 验收：[capabilities](capabilities.zh.md)
- **第三方解析器隔离**
  - 状态：full
  - 通行做法：每个解析器一个可选模块
  - 目标：保持
  - 验收：[capabilities](capabilities.zh.md)

## 远程访问

- **远程 HTTP 文件来源**
  - 状态：full
  - 通行做法：provider 适配 + 条件缓存 + 重试
  - 目标：保持
  - 验收：[source-api](../reference/source-api.zh.md#六种-source)
- **远程 KV / 配置中心**
  - 状态：planned
  - 通行做法：KV + watch provider
  - 目标：Tier 2 provider
  - 验收：[roadmap](../plan/roadmap.zh.md#远程配置)
- **推送 / watch 通知**
  - 状态：planned
  - 通行做法：长轮询、SSE、原生 watch
  - 目标：变更通知
  - 验收：[roadmap](../plan/roadmap.zh.md#远程配置)
- **鉴权 / 超时**
  - 状态：partial
  - 通行做法：请求头、token、mTLS、超时
  - 目标：mTLS / IAM
  - 验收：[roadmap](../plan/roadmap.zh.md#远程配置)
- **条件缓存 / TTL**
  - 状态：partial
  - 通行做法：ETag / If-None-Match、TTL 缓存
  - 目标：补 TTL 与 last-good 报告
  - 验收：[roadmap](../plan/roadmap.zh.md#远程配置)
