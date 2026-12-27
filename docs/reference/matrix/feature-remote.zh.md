# 远程访问

> 远程来源功能面：协议、客户端、后端、缓存、可靠性、watch。状态：`full` /
> `partial` / `planned`。核心是 `RemoteSource` + 注入的 `Fetcher`。验收：
> [source-api](../source-api.zh.md)、
> [远程说明](../../../modules/moonfig-http/README.zh.md)。

## 协议

- **本地镜像文件**
  - 状态：full
  - `file_source::FileFetcher`
- **HTTP / HTTPS**
  - 状态：partial
  - `moonfig-http` 用 `async/http`（native）。
  - HTTP 用本地服务器端到端已测；HTTPS 走 native TLS。

## 客户端

- **`moonfig-http`（`async/http`）**
  - 状态：full
  - `fetch_http` / `load_http_value`。
  - 200 / 304 / ETag / 请求头 / 超时 已用本地服务器测。
- **`HttpFetcher` / `SocketTransport`**
  - 状态：full
  - 注入传输 / 连接的离线备选已测。

## 后端

- **KV：etcd / Consul / Nacos / Apollo**
  - 状态：planned
  - Tier 2。
- **云：AWS / Azure / GCP / Vault**
  - 状态：planned
  - Tier 3。

## 缓存

- **ETag / If-None-Match**
  - 状态：full
  - not-modified 时复用缓存字节。
- **TTL 缓存**
  - 状态：planned
  - 未实现。

## 可靠性

- **重试**
  - 状态：full
  - `RemoteSource::with_retries`
- **超时**
  - 状态：full
  - `fetch_http` 可选 `timeout_ms`。

## 鉴权

- **请求头 / token**
  - 状态：partial
  - `fetch_http` / `HttpFetcher` 请求头；mTLS 与 IAM 待做。

## 通知

- **watch / push（长轮询、SSE、WebSocket）**
  - 状态：planned
  - Tier 2。

## 失败处理

- **保留旧快照**
  - 状态：full
  - 经 `LiveConfig` 轮询。
