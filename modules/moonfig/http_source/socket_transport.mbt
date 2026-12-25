///|
/// 一条已建立的字节连接（真实 socket / TLS / 测试替身）。
pub struct Connection {
  send : (Bytes) -> Unit raise @config.ConfigError
  receive : () -> Bytes raise @config.ConfigError
}

///|
/// 用发送 / 接收回调构造一条连接（真实实现或测试替身）。
pub fn Connection::new(
  send : (Bytes) -> Unit raise @config.ConfigError,
  receive : () -> Bytes raise @config.ConfigError,
) -> Connection {
  { send, receive, }
}

///|
/// 建立连接：`http` 用明文；真实实现负责 TCP（和 TLS）。
pub(open) trait Connector {
  fn connect(Self, String, Int32) -> Connection raise @config.ConfigError
}

///|
/// HTTP/1.1 线协议传输：序列化请求、`Connection: close` 读完整响应、解析
/// 状态行与头部。真实网络只差一个 `Connector` 实现。
pub struct SocketTransport {
  connector : &Connector
}

///|
pub fn SocketTransport::new(connector : &Connector) -> SocketTransport {
  { connector, }
}

///|
pub impl HttpTransport for SocketTransport with fn request(
  self : SocketTransport,
  request : HttpRequest,
) -> HttpResponse raise @config.ConfigError {
  let (host, port, path) = split_url(request.url)
  let connection = self.connector.connect(host, port)
  let send = connection.send
  send(serialize(host, port, path, request))
  let receive = connection.receive
  parse_response(receive())
}

///|
fn split_url(url : String) -> (String, Int32, String) raise @config.ConfigError {
  if !url.has_prefix("http://") {
    raise @config.ConfigError::IoError("only http:// is supported: \{url}")
  }
  let rest = url[7:].to_owned()
  let (authority, path) = match rest.find("/") {
    Some(index) => (rest[0:index].to_owned(), rest[index:].to_owned())
    None => (rest, "/")
  }
  let (host, port) = match authority.find(":") {
    Some(index) =>
      (
        authority[0:index].to_owned(),
        parse_uint(authority[index + 1:].to_owned()),
      )
    None => (authority, 80)
  }
  (host, port, path)
}

///|
fn parse_uint(text : String) -> Int32 {
  let mut value = 0
  for ch in text {
    let code = ch.to_int()
    if code >= 48 && code <= 57 {
      value = value * 10 + (code - 48)
    }
  }
  value
}

///|
fn serialize(
  host : String,
  port : Int32,
  path : String,
  request : HttpRequest,
) -> Bytes {
  let out = StringBuilder()
  push_text(out, request.verb)
  out.write_char(' ')
  push_text(out, path)
  push_text(out, " HTTP/1.1\r\nHost: ")
  push_text(out, host)
  if port != 80 {
    out.write_char(':')
    push_text(out, port.to_string())
  }
  push_text(out, "\r\n")
  for header in request.headers {
    push_text(out, header.0)
    push_text(out, ": ")
    push_text(out, header.1)
    push_text(out, "\r\n")
  }
  push_text(out, "Connection: close\r\n\r\n")
  @utf8.encode(out.to_string())
}

///|
fn parse_response(raw : Bytes) -> HttpResponse raise @config.ConfigError {
  let text = @utf8.decode(raw) catch {
    _ => raise @config.ConfigError::IoError("http: response is not UTF-8")
  }
  let (head, body) = match text.find("\r\n\r\n") {
    Some(index) => (text[0:index].to_owned(), text[index + 4:].to_owned())
    None => (text, "")
  }
  let lines : Array[String] = []
  for line in head.split("\r\n") {
    lines.push(line.to_owned())
  }
  if lines.length() == 0 {
    raise @config.ConfigError::IoError("http: empty response")
  }
  let status = status_of(lines[0])
  let headers : Array[(String, String)] = []
  let mut i = 1
  while i < lines.length() {
    match lines[i].find(": ") {
      Some(index) =>
        headers.push(
          (lines[i][0:index].to_owned(), lines[i][index + 2:].to_owned()),
        )
      None => ()
    }
    i = i + 1
  }
  HttpResponse::{ status, headers, body: @utf8.encode(body), }
}

///|
fn status_of(line : String) -> Int32 raise @config.ConfigError {
  let parts : Array[String] = []
  for part in line.split(" ") {
    parts.push(part.to_owned())
  }
  if parts.length() < 2 {
    raise @config.ConfigError::IoError("http: bad status line '\{line}'")
  }
  parse_uint(parts[1])
}

///|
fn push_text(out : StringBuilder, text : String) -> Unit {
  for ch in text {
    out.write_char(ch)
  }
}
