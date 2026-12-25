///|
/// 同步传输适配器：把本地文件当作「远程字节」喂给 `RemoteSource`。
/// 适合本地镜像 / `file://` 场景，也可离线测试；真实 HTTP 客户端实现同一个
/// `@remote_source.Fetcher` 即可插进同一套逻辑。
pub struct FileFetcher {
  path : String
}

///|
pub fn FileFetcher::new(path : String) -> FileFetcher {
  { path, }
}

///|
pub impl @remote_source.Fetcher for FileFetcher with fn fetch(
  self : FileFetcher,
  _ : String,
  _ : String?,
) -> @remote_source.FetchResponse raise @config.ConfigError {
  let bytes = @fs.read_file_to_bytes(self.path) catch {
    @fs.IOError(message) =>
      raise @config.ConfigError::IoError("file '\{self.path}': \{message}")
  }
  @remote_source.FetchResponse::{ bytes, etag: None, not_modified: false, }
}

///|
pub extend FileFetcher with @remote_source.Fetcher::{fetch}
