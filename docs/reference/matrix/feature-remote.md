# Remote access

> Remote source surface: protocol, client, backend, cache, reliability, watch.
> Status: `full` / `partial` / `planned`. Core is `RemoteSource` + an injected
> `Fetcher`. Acceptance: [source-api](../source-api.md),
> [remote-note](../../../modules/moonfig-http/README.md).

## Protocol

- **Local mirror file**
  - Status: full
  - `file_source::FileFetcher`
- **HTTP / HTTPS**
  - Status: partial
  - `moonfig-http` uses `async/http` (native).
  - HTTP end-to-end tested with a local server; HTTPS goes through native TLS.

## Client

- **`moonfig-http` (`async/http`)**
  - Status: full
  - `fetch_http` / `load_http_value`.
  - 200 / 304 / ETag / headers / timeout tested against a local server.
- **`HttpFetcher` / `SocketTransport`**
  - Status: full
  - Injected transport / connector fallback tested offline.

## Backend

- **KV: etcd / Consul / Nacos / Apollo**
  - Status: planned
  - Tier 2.
- **Cloud: AWS / Azure / GCP / Vault**
  - Status: planned
  - Tier 3.

## Cache

- **ETag / If-None-Match**
  - Status: full
  - Reuses the cached bytes on not-modified.
- **TTL cache**
  - Status: planned
  - Not implemented.

## Reliability

- **Retries**
  - Status: full
  - `RemoteSource::with_retries`
- **Timeout**
  - Status: full
  - `fetch_http` optional `timeout_ms`.

## Auth

- **Header / token**
  - Status: partial
  - Headers on `fetch_http` / `HttpFetcher`; mTLS and IAM pending.

## Notifications

- **Watch / push (long-poll, SSE, WebSocket)**
  - Status: planned
  - Tier 2.

## Failure handling

- **Keep last good snapshot**
  - Status: full
  - Via `LiveConfig` polling.
