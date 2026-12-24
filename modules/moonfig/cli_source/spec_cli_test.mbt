///|
test "from_spec declares array options and parses them" {
  let spec = @config.Spec::new([
    @config.OptionSpec::int("db.port"),
    @config.OptionSpec::array("tag", @config.OptionKind::Str),
  ])
  let source = @cli_source.CliSource::from_spec_args(
    spec,
    ["--db.port=6543", "--tag=a", "--tag=b"],
    false,
  )
  let cfg = @config.Config::new().add(source).build()
  assert_eq(cfg.get_int("db.port"), 6543L)
  match cfg.get_value("tag").kind {
    @config.ValueKind::Array(items) => {
      assert_eq(items.length(), 2)
      match items[1].kind {
        @config.ValueKind::Str(text) => assert_eq(text, "b")
        _ => fail("expected string element")
      }
    }
    _ => fail("expected an array")
  }
}

///|
test "from_spec registers short options" {
  let spec = @config.Spec::new([
    @config.OptionSpec::int("db.port").with_short("p"),
  ])
  let source = @cli_source.CliSource::from_spec_args(spec, ["-p=6543"], false)
  let cfg = @config.Config::new().add(source).build()
  assert_eq(cfg.get_int("db.port"), 6543L)
}
