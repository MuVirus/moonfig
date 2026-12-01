///|
/// moonfig 示例：选项规格
///
/// 运行：`moon run examples/option_spec`
///
/// 场景：服务的选项——端口、主机、日志级别——写进一张规格表。校验规则、
/// 未知键、默认值和文档表格全部从这张表派生，键名只写一遍。

///|
using @config {
  type Config,
  type MemorySource,
  type OptionKind,
  type OptionSpec,
  type Severity,
  type Spec,
  type Value,
}

///|
/// 规格表：键路径、类型、默认值、取值域、帮助文本，只写这一遍
fn option_spec() -> Spec {
  Spec::new([
    OptionSpec::int("db.port")
    .with_int_range(1L, 65535L)
    .with_default(Value::int(5432L))
    .with_help("listen port"),
    OptionSpec::str("db.host")
    .with_default(Value::str("localhost"))
    .with_help("database host"),
    OptionSpec::str("log.level")
    .with_one_of(["debug", "info", "warn", "error"])
    .with_help("log verbosity"),
    OptionSpec::bool("debug").with_default(Value::bool(false)),
    OptionSpec::array("tags", OptionKind::Str).with_help("extra labels"),
  ])
}

///|
/// 故意写坏的配置：端口越界，`db` 下多了 `extra`，根下多了 `mystery`；
/// `db.host` 和 `debug` 没写，由默认值层补
fn build_config() -> Config raise {
  Config::new()
  .add(MemorySource::new(option_spec().defaults()))
  .add(
    MemorySource::new(
      Value::table({
        "db": Value::table({
          "port": Value::int(70000L),
          "extra": Value::bool(true),
        }),
        "mystery": Value::str("?"),
      }),
    ),
  )
  .build()
}

///|
fn main raise {
  let spec = option_spec()
  let cfg = build_config()

  println("== 1. One table drives diagnosis ==")
  for diag in spec.diagnose(cfg) {
    let label = match diag.severity() {
      Severity::Error => "error"
      Severity::Warning => "warning"
    }
    println("[\{label}] \{diag.error().to_string()}")
  }

  println("")
  println("== 2. Defaults fill what the config misses ==")
  println("db.host = \{cfg.get_string("db.host")}")
  println("debug = \{cfg.get_bool("debug")}")

  println("")
  println("== 3. The same table renders docs ==")
  // to_markdown 以换行结尾，逐行打印避免末尾多出空行
  for line in spec.to_markdown().split("\n") {
    if line != "" {
      println(line)
    }
  }
}
