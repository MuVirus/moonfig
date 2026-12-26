# Source 与 Format API

> Source / Format 接口、六种 source、来源追踪与格式检测的查找表。取舍见 [sources.md](../design/sources.zh.md)
> 和 [format-detect.md](../design/format-detect.zh.md)；签名以 `.mbti` 为准。

## Source 与 Layer

| 项 | 形状 |
|---|---|
| `Source` | `fn collect(Self) -> Layer raise ConfigError`；`fn kind(Self) -> SourceKind = _`（默认 `Custom`）；`fn raw_locator(Self) -> &Locator? = _`（默认 `None`） |
| `Layer` | `value : Value`、`origin : &OriginSite?` |
| `Config::add` | 接受任意 `Source`；默认按加入顺序合并 |

## Format

| 项 | 形状 |
|---|---|
| `Format` | `decode(bytes) -> Value`；`decode_path(path, bytes) -> Value` |
| 自描述 | `suffixes() -> Array[String]`、`sniff(bytes) -> Bool`，都有默认实现 |
| 位置 | `positions(bytes)` / `positions_path(path, bytes) -> Map[String, SourcePosition]`，默认空 |

## 来源追踪

| 项 | 形状 |
|---|---|
| `SourceKind` | `Memory`、`File`、`Env`、`Cli`、`Custom` |
| `OriginSite` | `kind(Self) -> SourceKind`；`describe(Self, KeyPath) -> String`；`locator(Self) -> &Locator?`（默认 `None`）；`position(Self, KeyPath) -> SourcePosition?`（默认 `None`） |
| `Locator` | `read(Self) -> Bytes raise ConfigError` |
| `Origin` | `kind()`、`label()`、`path()`、`locator()`、`site()`、`position()` |

## 六种 Source

| Source | 构造 |
|---|---|
| `MemorySource` | `MemorySource::new(value)`——默认值与合并规则测试 |
| `StringSource` | `StringSource::new(text, format)` |
| `BytesSource` | `BytesSource::new(bytes, format)` |
| `FileSource` | `FileSource::new(path, format)`、`FileSource::auto(path)`（自动检测） |
| `EnvSource` | 读指定前缀；`.with_separator("_")` 显式开启嵌套 |
| `CliSource` | `new()` / `from_args`；`with_value_style`、`with_short_option`、`with_short_flag`、`with_long_flag`、`with_array`、`with_positional`、`with_hyphen_values` |

在 `file_source` 里，`include_config(path, format)` 用文件的 `include` 列表组装：include 作为低层合并，主文件覆盖，同一格式、非递归。

`remote_source` 提供 `RemoteSource(url, format, fetcher)`，带 ETag 条件缓存与重试：`Fetcher` 返回 `FetchResponse`（bytes + etag + not_modified），`Format` 解析，来源报 URL。同步传输可用 `file_source::FileFetcher` 读本地镜像；异步 / watch 适配器（`async/http`）计划作为独立包，喂同一套核心。`http_source` 的 `HttpFetcher` 在注入的 `HttpTransport` 上实现 GET / If-None-Match / 304 / ETag，只剩原始 socket 传输；`SocketTransport` 在注入的 `Connector` 上加了 HTTP/1.1 线协议（请求序列化、状态/头部/body 解析）；TCP/TLS 待做。可选 native 模块 `moonfig-http` 在 `moonbitlang/async/http` 上提供 `fetch_http` / `load_http_value`。鉴权以请求头形式挂在 fetcher 上。

## 格式检测

| 项 | 形状 |
|---|---|
| `Detector::new(candidates)` | 规范化后缀、拒绝重复后缀、按候选顺序做内容检测 |
| 当作 `Format` 用 | `StringSource` / `BytesSource` 交给它字节；`FileSource::auto` 交给它路径 + 字节 |
