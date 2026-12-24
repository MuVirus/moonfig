///|
test "expand resolves a whole-string path reference and keeps the type" {
  let cfg = @config.Config::new()
    .add(
      @config.MemorySource::new(
        @config.Value::table({
          "a": @config.Value::int(7L),
          "b": @config.Value::str("${a}"),
        }),
      ),
    )
    .build()
  assert_eq(cfg.expand().get_int("b"), 7L)
}

///|
test "expand resolves a substring reference" {
  let cfg = @config.Config::new()
    .add(
      @config.MemorySource::new(
        @config.Value::table({
          "host": @config.Value::str("localhost"),
          "url": @config.Value::str("http://${host}:80"),
        }),
      ),
    )
    .build()
  assert_eq(cfg.expand().get_string("url"), "http://localhost:80")
}

///|
test "expand_with resolves env through the resolver" {
  let cfg = @config.Config::new()
    .add(
      @config.MemorySource::new(
        @config.Value::table({ "token": @config.Value::str("${env:TOKEN}") }),
      ),
    )
    .build()
  let expanded = cfg.expand_with(fn(name) {
    if name == "TOKEN" {
      Some("secret")
    } else {
      None
    }
  })
  assert_eq(expanded.get_string("token"), "secret")
}

///|
test "expand reports an unresolved reference" {
  let cfg = @config.Config::new()
    .add(
      @config.MemorySource::new(
        @config.Value::table({ "x": @config.Value::str("${nope}") }),
      ),
    )
    .build()
  try {
    let _ = cfg.expand()
    fail("expected an interpolation error")
  } catch {
    _ => ()
  }
}

///|
test "expand reports a cycle" {
  let cfg = @config.Config::new()
    .add(
      @config.MemorySource::new(
        @config.Value::table({
          "a": @config.Value::str("${b}"),
          "b": @config.Value::str("${a}"),
        }),
      ),
    )
    .build()
  try {
    let _ = cfg.expand()
    fail("expected an interpolation cycle error")
  } catch {
    _ => ()
  }
}

///|
test "expand_with uses the env fallback after :-" {
  let cfg = @config.Config::new()
    .add(
      @config.MemorySource::new(
        @config.Value::table({
          "x": @config.Value::str("${env:MISSING:-fallback}"),
        }),
      ),
    )
    .build()
  let expanded = cfg.expand_with(fn(_name) { None })
  assert_eq(expanded.get_string("x"), "fallback")
}
