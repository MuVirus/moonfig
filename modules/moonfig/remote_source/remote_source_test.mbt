///|
struct FakeFetcher {
  bytes : Bytes
  etag : String?
}

///|
impl @remote_source.Fetcher for FakeFetcher with fn fetch(
  self : FakeFetcher,
  _ : String,
  _ : String?,
) -> @remote_source.FetchResponse raise @config.ConfigError {
  @remote_source.FetchResponse::{
    bytes: self.bytes,
    etag: self.etag,
    not_modified: false,
  }
}

///|
struct FailingFetcher {}

///|
impl @remote_source.Fetcher for FailingFetcher with fn fetch(
  _ : FailingFetcher,
  url : String,
  _ : String?,
) -> @remote_source.FetchResponse raise @config.ConfigError {
  raise @config.ConfigError::IoError("cannot reach \{url}")
}

///|
struct CacheFetcher {
  etag : String
  bytes : Bytes
  calls : Ref[Int32]
}

///|
impl @remote_source.Fetcher for CacheFetcher with fn fetch(
  self : CacheFetcher,
  _ : String,
  seen : String?,
) -> @remote_source.FetchResponse raise @config.ConfigError {
  self.calls.val = self.calls.val + 1
  if seen == Some(self.etag) {
    @remote_source.FetchResponse::{
      bytes: b"",
      etag: Some(self.etag),
      not_modified: true,
    }
  } else {
    @remote_source.FetchResponse::{
      bytes: self.bytes,
      etag: Some(self.etag),
      not_modified: false,
    }
  }
}

///|
struct RetryFetcher {
  fail_times : Int32
  calls : Ref[Int32]
}

///|
impl @remote_source.Fetcher for RetryFetcher with fn fetch(
  self : RetryFetcher,
  _ : String,
  _ : String?,
) -> @remote_source.FetchResponse raise @config.ConfigError {
  self.calls.val = self.calls.val + 1
  if self.calls.val <= self.fail_times {
    raise @config.ConfigError::IoError("transient failure")
  }
  @remote_source.FetchResponse::{
    bytes: b"{\"a\": 1}",
    etag: None,
    not_modified: false,
  }
}

///|
test "remote source decodes fetched bytes and reports the url" {
  let source = @remote_source.RemoteSource::new(
    "http://example/app.json",
    @jsonfmt.JsonFormat::new(),
    FakeFetcher::{ bytes: b"{\"a\": 1}", etag: Some("v1"), },
  )
  let cfg = @config.Config::new().add(source).build()
  assert_eq(cfg.get_int("a"), 1L)
  match cfg.origin_of("a") {
    Some(origin) => {
      assert_true(origin.label().contains("http://example/app.json"))
      assert_true(origin.label().contains("v1"))
    }
    None => fail("expected an origin")
  }
}

///|
test "remote source surfaces fetch errors" {
  let source = @remote_source.RemoteSource::new(
    "http://example/app.json",
    @jsonfmt.JsonFormat::new(),
    FailingFetcher::{ },
  )
  try {
    let _ = @config.Config::new().add(source).build()
    fail("expected a fetch error")
  } catch {
    _ => ()
  }
}

///|
test "remote source prefixes parse errors with the url" {
  let source = @remote_source.RemoteSource::new(
    "http://example/bad.json",
    @jsonfmt.JsonFormat::new(),
    FakeFetcher::{ bytes: b"{oops}", etag: None, },
  )
  let message = try {
    let _ = @config.Config::new().add(source).build()
    "no error"
  } catch {
    error => error.to_string()
  }
  assert_true(message.contains("bad.json"))
}

///|
test "remote source reuses the cache on not-modified" {
  let calls = Ref(0)
  let source = @remote_source.RemoteSource::new(
    "http://example/app.json",
    @jsonfmt.JsonFormat::new(),
    CacheFetcher::{ etag: "v1", bytes: b"{\"a\": 1}", calls, },
  )
  let first = @config.Locator::read(source)
  let second = @config.Locator::read(source)
  assert_eq(calls.val, 2)
  assert_true(first.length() > 0)
  assert_eq(first.length(), second.length())
}

///|
test "remote source retries transient failures" {
  let calls = Ref(0)
  let source = @remote_source.RemoteSource::new(
    "http://example/app.json",
    @jsonfmt.JsonFormat::new(),
    RetryFetcher::{ fail_times: 2, calls, },
  ).with_retries(2)
  ignore(@config.Locator::read(source))
  assert_eq(calls.val, 3)
}

///|
test "remote source gives up after retries" {
  let calls = Ref(0)
  let source = @remote_source.RemoteSource::new(
    "http://example/app.json",
    @jsonfmt.JsonFormat::new(),
    RetryFetcher::{ fail_times: 3, calls, },
  ).with_retries(2)
  try {
    ignore(@config.Locator::read(source))
    fail("expected a fetch error")
  } catch {
    _ => ()
  }
  assert_eq(calls.val, 3)
}

///|
struct MutableFetcher {
  bytes : Ref[Bytes]
  fail : Ref[Bool]
}

///|
impl @remote_source.Fetcher for MutableFetcher with fn fetch(
  self : MutableFetcher,
  _ : String,
  _ : String?,
) -> @remote_source.FetchResponse raise @config.ConfigError {
  if self.fail.val {
    raise @config.ConfigError::IoError("transient")
  }
  @remote_source.FetchResponse::{
    bytes: self.bytes.val,
    etag: None,
    not_modified: false,
  }
}

///|
test "remote source participates in live polling" {
  let bytes = Ref(b"{\"a\": 1}")
  let should_fail = Ref(false)
  let source = @remote_source.RemoteSource::new(
    "http://example/app.json",
    @jsonfmt.JsonFormat::new(),
    MutableFetcher::{ bytes, fail: should_fail, },
  )
  let live = @config.Config::new().add(source).build_live()
  assert_eq(live.current().get_int("a"), 1L)
  assert_false(live.poll())
  bytes.val = b"{\"a\": 2}"
  assert_true(live.poll())
  assert_eq(live.current().get_int("a"), 2L)
  should_fail.val = true
  try {
    ignore(live.poll())
    fail("expected a reload error")
  } catch {
    _ => ()
  }
  assert_eq(live.current().get_int("a"), 2L)
}
