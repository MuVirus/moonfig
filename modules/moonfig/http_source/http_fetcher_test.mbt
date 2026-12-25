///|
struct FakeTransport {
  response : @http_source.HttpResponse
  last : Ref[@http_source.HttpRequest?]
}

///|
impl @http_source.HttpTransport for FakeTransport with fn request(
  self : FakeTransport,
  request : @http_source.HttpRequest,
) -> @http_source.HttpResponse raise @config.ConfigError {
  self.last.val = Some(request)
  self.response
}

///|
fn ok_response(etag : String) -> @http_source.HttpResponse {
  @http_source.HttpResponse::{
    status: 200,
    headers: [("ETag", etag)],
    body: b"{\"a\": 1}",
  }
}

///|
test "http fetcher reads a 200 and its etag" {
  let transport = FakeTransport::{
    response: ok_response("v1"),
    last: Ref(None),
  }
  let fetcher = @http_source.HttpFetcher::new(
    transport as &@http_source.HttpTransport,
  )
  let response = @remote_source.Fetcher::fetch(fetcher, "http://x/a.json", None)
  assert_false(response.not_modified)
  assert_eq(response.etag, Some("v1"))
  assert_true(response.bytes.length() > 0)
}

///|
test "http fetcher treats 304 as not-modified" {
  let transport = FakeTransport::{
    response: @http_source.HttpResponse::{
      status: 304,
      headers: [],
      body: b"",
    },
    last: Ref(None),
  }
  let fetcher = @http_source.HttpFetcher::new(
    transport as &@http_source.HttpTransport,
  )
  let response = @remote_source.Fetcher::fetch(
    fetcher,
    "http://x/a.json",
    Some("v1"),
  )
  assert_true(response.not_modified)
  assert_eq(response.etag, Some("v1"))
}

///|
test "http fetcher raises on a non-2xx status" {
  let transport = FakeTransport::{
    response: @http_source.HttpResponse::{
      status: 500,
      headers: [],
      body: b"",
    },
    last: Ref(None),
  }
  let fetcher = @http_source.HttpFetcher::new(
    transport as &@http_source.HttpTransport,
  )
  try {
    ignore(@remote_source.Fetcher::fetch(fetcher, "http://x/a.json", None))
    fail("expected an HTTP error")
  } catch {
    _ => ()
  }
}

///|
test "http fetcher sends conditional and auth headers" {
  let last = Ref(None)
  let transport = FakeTransport::{ response: ok_response("v2"), last, }
  let fetcher = @http_source.HttpFetcher::new(
    transport as &@http_source.HttpTransport,
  ).with_header("Authorization", "Bearer t")
  ignore(@remote_source.Fetcher::fetch(fetcher, "http://x/a.json", Some("v1")))
  match last.val {
    Some(request) => {
      let mut has_conditional = false
      let mut has_auth = false
      for header in request.headers {
        if header.0 == "If-None-Match" && header.1 == "v1" {
          has_conditional = true
        }
        if header.0 == "Authorization" && header.1 == "Bearer t" {
          has_auth = true
        }
      }
      assert_true(has_conditional)
      assert_true(has_auth)
    }
    None => fail("expected a recorded request")
  }
}
