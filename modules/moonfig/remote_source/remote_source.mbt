///|
/// 远程来源（传输无关核心）：`RemoteSource` 负责条件缓存与重试，「URL → 字节」
/// 交给注入的 `Fetcher`，拿到字节后交给 `Format` 解析，并以 URL 作为来源。
///
/// 真实 HTTP(S)、鉴权、超时由 `Fetcher` 的实现承担；这一层保持 core 零依赖、
/// 可离线单测。条件请求走 ETag：首次拿到 `etag` 缓存，下次把它传回 fetcher，
/// 命中 `not_modified` 就复用缓存字节。

///|
/// 一次取字节的结果：`not_modified` 表示服务端说内容没变（304），`etag` 是
/// 下次可回传的版本标识。
pub(all) struct FetchResponse {
  bytes : Bytes
  etag : String?
  not_modified : Bool
}

///|
/// 取字节的传输层。失败时抛 `ConfigError`（通常是 `IoError`）。
pub(open) trait Fetcher {
  fn fetch(Self, String, String?) -> FetchResponse raise @config.ConfigError
}

///|
priv struct Cache {
  etag : String?
  bytes : Bytes?
}

///|
pub struct RemoteSource {
  url : String
  format : &@config.Format
  fetcher : &Fetcher
  retries : Int32
  priv cache : Ref[Cache]
}

///|
pub fn RemoteSource::new(
  url : String,
  format : &@config.Format,
  fetcher : &Fetcher,
) -> RemoteSource {
  {
    url,
    format,
    fetcher,
    retries: 0,
    cache: Ref(Cache::{ etag: None, bytes: None, }),
  }
}

///|
/// 失败时最多重试 `retries` 次（不含首次）。
pub fn RemoteSource::with_retries(
  self : RemoteSource,
  retries : Int32,
) -> RemoteSource {
  {
    url: self.url,
    format: self.format,
    fetcher: self.fetcher,
    retries,
    cache: self.cache,
  }
}

///|
fn RemoteSource::fetch_with_retries(
  self : RemoteSource,
  etag : String?,
) -> FetchResponse raise @config.ConfigError {
  let mut attempt = 0
  let mut success : FetchResponse? = None
  let mut failure : @config.ConfigError? = None
  while attempt <= self.retries && success is None {
    let got = Some(self.fetcher.fetch(self.url, etag)) catch {
      error => {
        failure = Some(error)
        None
      }
    }
    match got {
      Some(response) => success = Some(response)
      None => ()
    }
    attempt = attempt + 1
  }
  match success {
    Some(response) => response
    None =>
      match failure {
        Some(error) => raise error
        None => raise @config.ConfigError::IoError("fetch '\{self.url}' failed")
      }
  }
}

///|
pub impl @config.Locator for RemoteSource with fn read(self : RemoteSource) -> Bytes raise @config.ConfigError {
  let cache = self.cache.val
  let response = self.fetch_with_retries(cache.etag)
  if response.not_modified {
    match cache.bytes {
      Some(bytes) => bytes
      None =>
        raise @config.ConfigError::IoError(
          "remote '\{self.url}' returned not-modified but nothing is cached",
        )
    }
  } else {
    self.cache.val = Cache::{
      etag: response.etag,
      bytes: Some(response.bytes),
    }
    response.bytes
  }
}

///|
priv struct RemoteSite {
  url : String
  revision : String?
  locator : &@config.Locator
  positions : Map[String, @config.SourcePosition]
}

///|
impl @config.OriginSite for RemoteSite with fn kind(_ : RemoteSite) -> @config.SourceKind {
  @config.SourceKind::Custom
}

///|
impl @config.OriginSite for RemoteSite with fn describe(
  self : RemoteSite,
  _ : @config.KeyPath,
) -> String {
  match self.revision {
    Some(revision) => "url:\{self.url}@\{revision}"
    None => "url:\{self.url}"
  }
}

///|
impl @config.OriginSite for RemoteSite with fn locator(self : RemoteSite) -> &@config.Locator? {
  Some(self.locator)
}

///|
impl @config.OriginSite for RemoteSite with fn position(
  self : RemoteSite,
  path : @config.KeyPath,
) -> @config.SourcePosition? {
  self.positions.get(path.to_string())
}

///|
pub impl @config.Source for RemoteSource with fn collect(self : RemoteSource) -> @config.Layer raise @config.ConfigError {
  let bytes = @config.Locator::read(self)
  let value = self.format.decode_path(self.url, bytes) catch {
    @config.ConfigError::ParseError(message, position) =>
      raise @config.ConfigError::ParseError(
        "url '\{self.url}': \{message}",
        position,
      )
    error => raise error
  }
  let positions = self.format.positions_path(self.url, bytes)
  let revision = self.cache.val.etag
  @config.Layer::new(
    value,
    Some(
      RemoteSite::{
        url: self.url,
        revision,
        locator: self as &@config.Locator,
        positions,
      }
      as &@config.OriginSite,
    ),
  )
}

///|
pub impl @config.Source for RemoteSource with fn kind(_ : RemoteSource) -> @config.SourceKind {
  @config.SourceKind::Custom
}

///|
pub impl @config.Source for RemoteSource with fn raw_locator(
  self : RemoteSource,
) -> &@config.Locator? {
  Some(self as &@config.Locator)
}

///|
pub extend RemoteSource with @config.Locator::{read}

///|
pub extend RemoteSource with @config.Source::{collect, kind, raw_locator}
