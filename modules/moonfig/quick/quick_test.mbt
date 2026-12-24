///|
test "build reads argv and applies defaults" {
  let spec = @config.Spec::new([
    @config.OptionSpec::int("db.port").with_default(@config.Value::int(5432L)),
    @config.OptionSpec::bool("debug"),
  ])
  let cfg = @quick.build(spec, ["--db.port=6543", "--debug"], false)
  assert_eq(cfg.get_int("db.port"), 6543L)
  assert_true(cfg.get_bool("debug"))
}

///|
test "build keeps the default when the flag is absent" {
  let spec = @config.Spec::new([
    @config.OptionSpec::int("db.port").with_default(@config.Value::int(5432L)),
  ])
  let cfg = @quick.build(spec, [], false)
  assert_eq(cfg.get_int("db.port"), 5432L)
}

///|
test "build validates against the spec" {
  let spec = @config.Spec::new([
    @config.OptionSpec::int("db.port").with_int_range(1L, 65535L),
  ])
  try {
    let _ = @quick.build(spec, ["--db.port=70000"], false)
    fail("expected validation error")
  } catch {
    _ => ()
  }
}
