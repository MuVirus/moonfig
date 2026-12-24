///|
test "to_json_text renders scalars, arrays and a table" {
  assert_eq(@config.Value::int(42L).to_json_text(), "42")
  assert_eq(@config.Value::bool(true).to_json_text(), "true")
  assert_eq(@config.Value::null().to_json_text(), "null")
  assert_eq(@config.Value::str("abc").to_json_text(), "\"abc\"")
  let array = @config.Value::array([
    @config.Value::int(1L),
    @config.Value::int(2L),
  ])
  assert_eq(array.to_json_text(), "[1,2]")
  let table = @config.Value::table({ "a": @config.Value::int(1L) })
  assert_eq(table.to_json_text(), "{\"a\":1}")
}

///|
test "to_json_text covers every value kind" {
  assert_eq(@config.Value::float(1.5).to_json_text(), "1.5")
  assert_eq(@config.Value::bytes(b"AB").to_json_text(), "[65,66]")
  let nested = @config.Value::array([
    @config.Value::array([@config.Value::int(1L)]),
  ])
  assert_eq(nested.to_json_text(), "[[1]]")
  let table = @config.Value::table({
    "a": @config.Value::table({ "b": @config.Value::bool(false) }),
  })
  assert_eq(table.to_json_text(), "{\"a\":{\"b\":false}}")
}
