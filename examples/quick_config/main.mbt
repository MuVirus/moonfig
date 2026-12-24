///|
/// moonfig 示例：一张 Spec 驱动 CLI、默认值与校验。
///
/// 运行：`moon run examples/quick_config`
///
/// 参数用固定的 argv 演示（真实脚本用 `@quick.load` 直接读进程参数）。

///|
using @config {type OptionKind, type OptionSpec, type Spec, type Value}

///|
fn main raise {
  let spec = Spec::new([
    OptionSpec::str("db.host")
    .with_short("h")
    .with_default(Value::str("localhost")),
    OptionSpec::int("db.port")
    .with_short("p")
    .with_default(Value::int(5432L))
    .with_int_range(1L, 65535L),
    OptionSpec::bool("debug"),
    OptionSpec::array("tag", OptionKind::Str),
  ])
  let cfg = @quick.build(
    spec,
    ["-p=6543", "--db.host=example", "--debug", "--tag=a", "--tag=b"],
    false,
  )
  println("db.host = \{cfg.get_string("db.host")}")
  println("db.port = \{cfg.get_int("db.port")}")
  println("debug = \{cfg.get_bool("debug")}")
  let tags = match cfg.get_value("tag").kind {
    @config.ValueKind::Array(items) => items.length()
    _ => 0
  }
  println("tags = \{tags}")
}
