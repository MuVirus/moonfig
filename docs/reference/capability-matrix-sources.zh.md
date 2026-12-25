# 能力对齐矩阵 —— 来源

> 来源、格式与远程访问的永久对齐矩阵。状态：`full` / `partial` / `planned`。
> 当前状态视图另见 [capabilities.md](capabilities.zh.md)。

## 矩阵

| 能力 | 现状 | 通行做法 | 目标 | 验收 |
|---|---|---|---|---|
| 文件来源 | full | 读路径、按格式解析 | 保持 | [capabilities](capabilities.zh.md) |
| 环境变量 | full | 前缀、可选分隔符 | 保持 | [capabilities](capabilities.zh.md) |
| 命令行 | full | 取值风格、长短选项、数组、位置参数 | 保持 | [capabilities](capabilities.zh.md) |
| 内存 / 字符串 / 字节来源 | full | 供默认值与测试的内存层 | 保持 | [capabilities](capabilities.zh.md) |
| 格式自动检测 | full | 后缀优先，再按内容嗅探 | 保持 | [capabilities](capabilities.zh.md) |
| 第三方解析器隔离 | full | 每个解析器一个可选模块 | 保持 | [capabilities](capabilities.zh.md) |
| 远程 HTTP 文件来源 | partial | provider 适配 + 条件缓存 + 重试 | 真实 HTTP 传输适配器 | [roadmap](../plan/roadmap.zh.md#远程配置) |
| 远程 KV / 配置中心 | planned | KV + watch provider | Tier 2 provider | [roadmap](../plan/roadmap.zh.md#远程配置) |
| 推送 / watch 通知 | planned | 长轮询、SSE、原生 watch | 变更通知 | [roadmap](../plan/roadmap.zh.md#远程配置) |
| 鉴权 / 超时 | partial | 请求头、token、mTLS、超时 | 放在传输适配器 | [roadmap](../plan/roadmap.zh.md#远程配置) |
| 条件缓存 / TTL | partial | ETag / If-None-Match、TTL 缓存 | 补 TTL 与 last-good 报告 | [roadmap](../plan/roadmap.zh.md#远程配置) |
