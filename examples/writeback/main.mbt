///|
/// moonfig 示例：把 `Value` 写回 JSON 文本。
///
/// 运行：`moon run examples/writeback`

///|
using @config {type Value}

///|
fn main {
  let value = Value::table({ "name": Value::str("moonfig") })
  println("json = \{value.to_json_text()}")
}
