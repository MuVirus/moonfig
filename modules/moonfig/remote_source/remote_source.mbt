///|
/// 远程来源（传输无关核心）：`RemoteSource` 只负责把「URL → 字节」这一步
/// 交给注入的 `Fetcher`，拿到字节后交给 `Format` 解析，并以 URL 作为来源。
///
/// 真实 HTTP(S)、鉴权、超时、重试由 `Fetcher` 的实现承担（例如一个基于
/// HTTP 客户端的适配器）；这一层保持 core 零依赖、可离线单测。

///|
/// 取字节的传输层。失败时抛 `ConfigError`（通常是 `IoError`）。
pub(open) trait Fetcher {
  fn fetch(Self, String) -> Bytes raise @config.ConfigError
}

///|
pub struct RemoteSource {
  url : String
  format : &@config.Format
  fetcher : &Fetcher
}

///|
pub fn RemoteSource::new(
  url : String,
  format : &@config.Format,
  fetcher : &Fetcher,
) -> RemoteSource {
  { url, format, fetcher, }
}

///|
pub impl @config.Locator for RemoteSource with fn read(self : RemoteSource) -> Bytes raise @config.ConfigError {
  self.fetcher.fetch(self.url)
}

///|
/// 远程来源的 site：标签是 URL。
priv struct RemoteSite {
  url : String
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
  "url:\{self.url}"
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
  @config.Layer::new(
    value,
    Some(
      RemoteSite::{
        url: self.url,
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
