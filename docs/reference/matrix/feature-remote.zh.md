# 功能面 —— 远程访问

> 远程来源功能面：协议、客户端、后端、缓存、可靠性、watch。状态：`full` /
> `partial` / `planned`。核心是 `RemoteSource` + 注入的 `Fetcher`。

## 功能面

| 维度 | 项 | 状态 | 说明 |
|---|---|---|---|
| 协议 | 本地镜像文件 | full | `file_source::FileFetcher` |
| 协议 | HTTP / HTTPS | partial | `moonfig-http` 用 `async/http`（native）；联网测试不进 CI |
| 客户端 | `moonfig-http`（`async/http`）；`HttpFetcher`/`SocketTransport` 备选 | partial | 响应映射已测；async 拉取需 native |
| 客户端 | async/http 适配 | planned | 独立可选包 |
| 后端 | KV：etcd / Consul / Nacos / Apollo | planned | Tier 2 |
| 后端 | 云：AWS / Azure / GCP / Vault | planned | Tier 3 |
| 缓存 | ETag / If-None-Match | full | not-modified 时复用缓存字节 |
| 缓存 | TTL 缓存 | planned | — |
| 可靠性 | 重试 | full | `RemoteSource::with_retries` |
| 可靠性 | 超时 | planned | 在传输适配器 |
| 鉴权 | header / token | partial | `HttpFetcher::with_header`；mTLS / IAM 待做 |
| 通知 | watch / push（长轮询、SSE、WebSocket） | planned | Tier 2 |
| 失败 | 保留旧快照 | full | 经 `LiveConfig` 轮询 |
