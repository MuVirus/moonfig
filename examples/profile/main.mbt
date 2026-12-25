///|
/// moonfig 示例：用命名 profile 覆盖配置。
///
/// 运行：`moon run examples/profile`

///|
using @config {type Config, type MemorySource, type Value}

///|
fn main raise {
  let cfg = Config::new()
    .add(
      MemorySource::new(
        Value::table({
          "db": Value::table({
            "host": Value::str("localhost"),
            "port": Value::int(5432L),
          }),
          "profiles": Value::table({
            "prod": Value::table({
              "db": Value::table({ "host": Value::str("prod.example") }),
            }),
          }),
        }),
      ),
    )
    .build()
  let prod = cfg.with_profile("prod")
  println("host = \{prod.get_string("db.host")}")
  println("port = \{prod.get_int("db.port")}")
}
