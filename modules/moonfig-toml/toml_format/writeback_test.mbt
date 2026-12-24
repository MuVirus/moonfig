///|
test "to_toml_text renders scalars and a table" {
  assert_true(@toml_format.to_toml_text(@config.Value::int(1L)).contains("1"))
  let table = @config.Value::table({
    "a": @config.Value::int(1L),
    "b": @config.Value::str("x"),
  })
  let text = @toml_format.to_toml_text(table)
  assert_true(text.contains("a = 1"))
  assert_true(text.contains("x"))
}

///|
test "to_toml_text covers float/null/array/bytes/nested" {
  ignore(@toml_format.to_toml_text(@config.Value::float(1.5)))
  ignore(@toml_format.to_toml_text(@config.Value::null()))
  ignore(@toml_format.to_toml_text(@config.Value::bytes(b"AB")))
  ignore(
    @toml_format.to_toml_text(@config.Value::array([@config.Value::int(1L)])),
  )
  ignore(
    @toml_format.to_toml_text(
      @config.Value::table({
        "t": @config.Value::table({ "x": @config.Value::bool(true) }),
      }),
    ),
  )
}
