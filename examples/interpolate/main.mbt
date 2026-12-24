///|
/// moonfig 示例：`${path}` 值插值。
///
/// 运行：`moon run examples/interpolate`

///|
using @config {type Config, type MemorySource, type Value}

///|
fn main raise {
  let cfg = Config::new()
    .add(
      MemorySource::new(
        Value::table({
          "host": Value::str("localhost"),
          "port": Value::int(80L),
          "url": Value::str("http://${host}:${port}"),
        }),
      ),
    )
    .build()
  let expanded = cfg.expand()
  println("url = \{expanded.get_string("url")}")
}
