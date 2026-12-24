///|
test "to_yaml_text renders scalars and a table" {
  assert_true(@yaml_format.to_yaml_text(@config.Value::int(1L)).contains("1"))
  let table = @config.Value::table({
    "a": @config.Value::int(1L),
    "b": @config.Value::str("x"),
  })
  let text = @yaml_format.to_yaml_text(table)
  assert_true(text.contains("a: 1"))
  assert_true(text.contains("x"))
}

///|
test "to_yaml_text covers float/null/array/bytes/nested" {
  ignore(@yaml_format.to_yaml_text(@config.Value::float(1.5)))
  ignore(@yaml_format.to_yaml_text(@config.Value::null()))
  ignore(@yaml_format.to_yaml_text(@config.Value::bytes(b"AB")))
  ignore(
    @yaml_format.to_yaml_text(@config.Value::array([@config.Value::int(1L)])),
  )
  ignore(
    @yaml_format.to_yaml_text(
      @config.Value::table({
        "t": @config.Value::table({ "x": @config.Value::bool(true) }),
      }),
    ),
  )
}
