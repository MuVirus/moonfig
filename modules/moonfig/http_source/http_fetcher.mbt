///|
/// HTTP 传输层：把一次 HTTP 请求交给底层实现（真实 socket / FFI / mock）。
pub(open) trait HttpTransport {
  fn request(Self, HttpRequest) -> HttpResponse raise @config.ConfigError
}

///|
pub(all) struct HttpRequest {
  verb : String
  url : String
  headers : Array[(String, String)]
  body : Bytes?
}

///|
pub(all) struct HttpResponse {
  status : Int32
  headers : Array[(String, String)]
  body : Bytes
}

///|
/// `remote_source.Fetcher` 的 HTTP 语义实现：构造 GET、带 `If-None-Match`、
/// 解析 `304` 与 `ETag`。真正的网络 IO 由注入的 `HttpTransport` 承担。
pub struct HttpFetcher {
  transport : &HttpTransport
  headers : Array[(String, String)]
}

///|
pub fn HttpFetcher::new(transport : &HttpTransport) -> HttpFetcher {
  { transport, headers: [], }
}

///|
/// 加一个固定请求头（例如鉴权 `Authorization`）。
pub fn HttpFetcher::with_header(
  self : HttpFetcher,
  name : String,
  value : String,
) -> HttpFetcher {
  let headers : Array[(String, String)] = []
  for header in self.headers {
    headers.push(header)
  }
  headers.push((name, value))
  { transport: self.transport, headers, }
}

///|
pub impl @remote_source.Fetcher for HttpFetcher with fn fetch(
  self : HttpFetcher,
  url : String,
  etag : String?,
) -> @remote_source.FetchResponse raise @config.ConfigError {
  let headers : Array[(String, String)] = []
  for header in self.headers {
    headers.push(header)
  }
  match etag {
    Some(tag) => headers.push(("If-None-Match", tag))
    None => ()
  }
  let response = self.transport.request(HttpRequest::{
    verb: "GET",
    url,
    headers,
    body: None,
  })
  if response.status == 304 {
    @remote_source.FetchResponse::{ bytes: b"", etag, not_modified: true, }
  } else if response.status >= 200 && response.status < 300 {
    @remote_source.FetchResponse::{
      bytes: response.body,
      etag: header_value(response.headers, "etag"),
      not_modified: false,
    }
  } else {
    raise @config.ConfigError::IoError("HTTP \{response.status} for \{url}")
  }
}

///|
fn header_value(headers : Array[(String, String)], name : String) -> String? {
  for header in headers {
    if eq_ignore_case(header.0, name) {
      return Some(header.1)
    }
  }
  None
}

///|
fn eq_ignore_case(left : String, right : String) -> Bool {
  if left.length() != right.length() {
    return false
  }
  let mut i = 0
  while i < left.length() {
    if lower_ascii(left.get_char(i).unwrap()) !=
      lower_ascii(right.get_char(i).unwrap()) {
      return false
    }
    i = i + 1
  }
  true
}

///|
fn lower_ascii(ch : Char) -> Char {
  let code = ch.to_int()
  if code >= 65 && code <= 90 {
    (code + 32).unsafe_to_char()
  } else {
    ch
  }
}

///|
pub extend HttpFetcher with @remote_source.Fetcher::{fetch}
