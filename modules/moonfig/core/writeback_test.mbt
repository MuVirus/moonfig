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
