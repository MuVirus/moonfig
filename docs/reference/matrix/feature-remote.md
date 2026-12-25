# Feature — remote access

> Remote source surface: protocol, client, backend, cache, reliability, watch.
> Status: `full` / `partial` / `planned`. Core is `RemoteSource` + an injected
> `Fetcher`.

## Surface

| Dimension | Item | Status | Notes |
|---|---|---|---|
| Protocol | local mirror file | full | `file_source::FileFetcher` |
| Protocol | HTTP / HTTPS | partial | HTTP semantics + HTTP/1.1 wire (`SocketTransport`); TCP/TLS connector pending |
| Client | `HttpFetcher` + `SocketTransport` | partial | request/response + wire done; real connector pending |
| Client | async/http adapter | planned | separate optional package |
| Backend | KV: etcd / Consul / Nacos / Apollo | planned | Tier 2 |
| Backend | cloud: AWS / Azure / GCP / Vault | planned | Tier 3 |
| Cache | ETag / If-None-Match | full | reuses the cached bytes on not-modified |
| Cache | TTL cache | planned | — |
| Reliability | retries | full | `RemoteSource::with_retries` |
| Reliability | timeout | planned | in the transport adapter |
| Auth | header / token | partial | `HttpFetcher::with_header`; mTLS / IAM pending |
| Notifications | watch / push (long-poll, SSE, WebSocket) | planned | Tier 2 |
| Failure | keep last good snapshot | full | via `LiveConfig` polling |
