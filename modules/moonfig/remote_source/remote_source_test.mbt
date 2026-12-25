///|
struct FakeFetcher {
  bytes : Bytes
}

///|
impl @remote_source.Fetcher for FakeFetcher with fn fetch(
  self : FakeFetcher,
  _ : String,
) -> Bytes raise @config.ConfigError {
  self.bytes
}

///|
struct FailingFetcher {}

///|
impl @remote_source.Fetcher for FailingFetcher with fn fetch(
  _ : FailingFetcher,
  url : String,
) -> Bytes raise @config.ConfigError {
  raise @config.ConfigError::IoError("cannot reach \{url}")
}

///|
test "remote source decodes fetched bytes and reports the url" {
  let source = @remote_source.RemoteSource::new(
    "http://example/app.json",
    @jsonfmt.JsonFormat::new(),
    FakeFetcher::{ bytes: b"{\"a\": 1}", },
  )
  let cfg = @config.Config::new().add(source).build()
  assert_eq(cfg.get_int("a"), 1L)
  match cfg.origin_of("a") {
    Some(origin) => assert_true(origin.label().contains("http"))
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
    FakeFetcher::{ bytes: b"{oops}" },
  )
  let message = try {
    let _ = @config.Config::new().add(source).build()
    "no error"
  } catch {
    error => error.to_string()
  }
  assert_true(message.contains("bad.json"))
}