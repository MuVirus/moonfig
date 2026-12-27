///|
/// 用 `moonbitlang/async/http` 拉远程配置：GET、带 `If-None-Match`，把响应
/// 映射成 `remote_source` 的 `FetchResponse`（200 取字节+ETag、304 视为未变、
/// 非 2xx 报错）。鉴权等固定请求头通过 `headers` 传入。
pub async fn fetch_http(
  url : String,
  etag : String?,
  headers : Array[(String, String)],
  timeout_ms? : Int32,
) -> @remote_source.FetchResponse raise @config.ConfigError {
  let map : Map[@http.CaseInsensitiveString, String] = Map([], capacity=0)
  for header in headers {
    map[@http.CaseInsensitiveString(header.0)] = header.1
  }
  match etag {
    Some(tag) => map[@http.CaseInsensitiveString("If-None-Match")] = tag
    None => ()
  }
  let (response, body) = match timeout_ms {
    Some(ms) =>
      @async.with_timeout(
        ms,
        () => @http.get(url, headers=map),
        error=@config.ConfigError::IoError("http request timed out for \{url}"),
      ) catch {
        @config.ConfigError::IoError(message) =>
          raise @config.ConfigError::IoError(message)
        _ =>
          raise @config.ConfigError::IoError("http request failed for \{url}")
      }
    None =>
      @http.get(url, headers=map) catch {
        _ =>
          raise @config.ConfigError::IoError("http request failed for \{url}")
      }
  }
  classify(url, etag, response.code, response.headers, body.binary())
}

///|
/// 取远程并直接按 `Format` 解析成 `Value`。
pub async fn load_http_value(
  url : String,
  format : &@config.Format,
  etag : String?,
  headers : Array[(String, String)],
  timeout_ms? : Int32,
) -> @config.Value raise @config.ConfigError {
  let response = fetch_http(url, etag, headers, timeout_ms?)
  format.decode_path(url, response.bytes)
}

///|
/// 把 HTTP 状态 + 头部 + body 映射成 `FetchResponse`（纯函数，便于测试）。
pub fn classify(
  url : String,
  sent_etag : String?,
  code : Int32,
  response_headers : Map[@http.CaseInsensitiveString, String],
  body : Bytes,
) -> @remote_source.FetchResponse raise @config.ConfigError {
  if code == 304 {
    @remote_source.FetchResponse::{
      bytes: b"",
      etag: sent_etag,
      not_modified: true,
    }
  } else if code >= 200 && code < 300 {
    @remote_source.FetchResponse::{
      bytes: body,
      etag: response_headers.get(@http.CaseInsensitiveString("etag")),
      not_modified: false,
    }
  } else {
    raise @config.ConfigError::IoError("HTTP \{code} for \{url}")
  }
}
