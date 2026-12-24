///|
test "with_profile overlays the named profile and drops profiles" {
  let cfg = @config.Config::new()
    .add(
      @config.MemorySource::new(
        @config.Value::table({
          "db": @config.Value::table({ "host": @config.Value::str("localhost") }),
          "profiles": @config.Value::table({
            "prod": @config.Value::table({
              "db": @config.Value::table({ "host": @config.Value::str("prod") }),
            }),
          }),
        }),
      ),
    )
    .build()
  let prod = cfg.with_profile("prod")
  assert_eq(prod.get_string("db.host"), "prod")
  let still_has_profiles = try {
    let _ = prod.get_value("profiles")
    true
  } catch {
    _ => false
  }
  assert_false(still_has_profiles)
}

///|
test "with_profile reports a missing profile" {
  let cfg = @config.Config::new()
    .add(
      @config.MemorySource::new(
        @config.Value::table({
          "db": @config.Value::table({ "host": @config.Value::str("localhost") }),
          "profiles": @config.Value::table({}),
        }),
      ),
    )
    .build()
  try {
    let _ = cfg.with_profile("prod")
    fail("expected a missing-profiles error")
  } catch {
    _ => ()
  }
}
