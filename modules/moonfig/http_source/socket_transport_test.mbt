///|
struct FakeConnector {
  response : Bytes
  sent : Ref[Bytes]
}

///|
impl @http_source.Connector for FakeConnector with fn connect(
  self : FakeConnector,
  _ : String,
  _ : Int32,
) -> @http_source.Connection raise @config.ConfigError {
  @http_source.Connection::new(fn(bytes : Bytes) { self.sent.val = bytes }, fn() -> Bytes {
    self.response
  })
}

///|
fn text_of(bytes : Bytes) -> String {
  @utf8.decode(bytes) catch {
    _ => ""
  }
}

///|
test "socket transport serializes a GET and parses a 200" {
  let response_text = "HTTP/1.1 200 OK\r\nETag: v9\r\n\r\n{\"a\": 3}"
  let sent = Ref(b"")
  let connector = FakeConnector::{
    response: @utf8.encode(response_text),
    sent,
  }
  let transport = @http_source.SocketTransport::new(
    connector as &@http_source.Connector,
  )
  let fetcher = @http_source.HttpFetcher::new(
    transport as &@http_source.HttpTransport,
  )
  let response = @remote_source.Fetcher::fetch(
    fetcher,
    "http://example/app.json",
    Some("v8"),
  )
  assert_eq(response.etag, Some("v9"))
  assert_true(text_of(response.bytes).contains("\"a\": 3"))
  let request_text = text_of(sent.val)
  assert_true(request_text.contains("GET /app.json HTTP/1.1"))
  assert_true(request_text.contains("Host: example"))
  assert_true(request_text.contains("If-None-Match: v8"))
}

///|
test "socket transport maps a 304 status" {
  let response_text = "HTTP/1.1 304 Not Modified\r\n\r\n"
  let connector = FakeConnector::{
    response: @utf8.encode(response_text),
    sent: Ref(b""),
  }
  let transport = @http_source.SocketTransport::new(
    connector as &@http_source.Connector,
  )
  let fetcher = @http_source.HttpFetcher::new(
    transport as &@http_source.HttpTransport,
  )
  let response = @remote_source.Fetcher::fetch(
    fetcher,
    "http://example/app.json",
    Some("v1"),
  )
  assert_true(response.not_modified)
}
