// Blackbox tests for the option spec.

///|
using @config {type OptionKind, type OptionSpec, type Spec}

///|
/// 故意写坏的配置：端口越界、`tags` 里混了整数、`db` 下多了 `extra`、
/// 根下多了 `mystery`
fn broken_config() -> Config raise {
  Config::new()
  .add(
    MemorySource::new(
      Value::table({
        "db": Value::table({
          "host": Value::str("localhost"),
          "port": Value::int(70000L),
          "extra": Value::bool(true),
        }),
        "tags": Value::array([Value::str("a"), Value::int(2L)]),
        "mystery": Value::str("?"),
      }),
    ),
  )
  .build()
}

///|
/// 与 `broken_config` 对应的规格表
fn broken_spec() -> Spec {
  Spec::new([
    OptionSpec::str("db.host"),
    OptionSpec::int("db.port").with_int_range(1L, 65535L),
    OptionSpec::array("tags", OptionKind::Str),
  ])
}

///|
/// 类型不符报 `TypeMismatch`（数组元素带下标），取值越界报与规则一致的
/// `InvalidValue`；未知键按警告排在错误后面，根层含中间表名
test "spec diagnose reports errors then unknown-key warnings" {
  let report = broken_spec().diagnose(broken_config())
  assert_eq(report.length(), 4)
  assert_eq(report[0].severity(), Severity::Error)
  assert_eq(
    report[0].error().to_string(),
    "invalid value for key 'db.port': expected 1..65535, got 70000",
  )
  assert_eq(report[1].severity(), Severity::Error)
  assert_eq(
    report[1].error().to_string(),
    "key 'tags.1': expected Str, got Int",
  )
  assert_eq(report[2].severity(), Severity::Warning)
  assert_eq(report[2].error().to_string(), "key 'mystery' is not allowed")
  assert_eq(report[3].severity(), Severity::Warning)
  assert_eq(report[3].error().to_string(), "key 'db.extra' is not allowed")
}

///|
/// 派生规则也能直接喂给 `validate`
test "derived rules work with validate" {
  let message = try {
    broken_config().validate(broken_spec().rules())
    "no error"
  } catch {
    error => error.to_string()
  }
  assert_eq(
    message, "invalid value for key 'db.port': expected 1..65535, got 70000",
  )
}

///|
/// 未知键按 `Error` 派生时，`validate_all` 把它们当错误一起列出
test "unknown keys can be strict" {
  let spec = broken_spec()
  let rules = spec.rules()
  for rule in spec.unknown_keys(Severity::Error) {
    rules.push(rule)
  }
  let errors = broken_config().validate_all(rules)
  assert_eq(errors.length(), 4)
  assert_eq(errors[2].to_string(), "key 'mystery' is not allowed")
  assert_eq(errors[3].to_string(), "key 'db.extra' is not allowed")
}

///|
/// 缺失或显式 `null` 的选项安静跳过，必填性归提取管
test "spec rules skip missing and null options" {
  let spec = Spec::new([
    OptionSpec::int("db.port").with_int_range(1L, 65535L),
    OptionSpec::str("log.level").with_one_of(["debug", "info"]),
  ])
  let cfg = Config::new()
    .add(
      MemorySource::new(
        Value::table({
          "db": Value::table({}),
          "log": Value::table({ "level": Value::null() }),
        }),
      ),
    )
    .build()
  assert_eq(spec.diagnose(cfg).length(), 0)
}

///|
/// 整节缺失时未知键规则安静跳过，不报 `MissingKey`
test "unknown-key rules skip missing sections" {
  let spec = Spec::new([
    OptionSpec::int("db.port"),
    OptionSpec::str("cache.dir"),
  ])
  let cfg = Config::new().add(MemorySource::new(Value::table({}))).build()
  assert_eq(spec.diagnose(cfg).length(), 0)
}

///|
/// 父层被标量占用时，选项和父层各报一条 `TypeMismatch`
test "scalar where a section belongs is reported" {
  let spec = Spec::new([OptionSpec::int("db.port")])
  let cfg = Config::new()
    .add(MemorySource::new(Value::table({ "db": Value::int(1L) })))
    .build()
  let report = spec.diagnose(cfg)
  assert_eq(report.length(), 2)
  assert_eq(
    report[0].error().to_string(),
    "key 'db.port': expected Table, got Int",
  )
  assert_eq(report[1].error().to_string(), "key 'db': expected Table, got Int")
}

///|
/// `Float` 选项接受整数值，与 `get_float` 的放宽一致
test "float options accept integers" {
  let spec = Spec::new([OptionSpec::float("ratio")])
  let cfg = Config::new()
    .add(MemorySource::new(Value::table({ "ratio": Value::int(1L) })))
    .build()
  assert_eq(spec.diagnose(cfg).length(), 0)
  assert_eq(cfg.get_float("ratio"), 1.0)
}

///|
/// 其余标量类型一一对应，`Bytes` 与 `Str` 不互换
test "kind checks pass matching scalars" {
  let spec = Spec::new([
    OptionSpec::bool("flag"),
    OptionSpec::float("ratio"),
    OptionSpec::bytes("raw"),
  ])
  let cfg = Config::new()
    .add(
      MemorySource::new(
        Value::table({
          "flag": Value::bool(true),
          "ratio": Value::float(1.5),
          "raw": Value::bytes(b"raw"),
        }),
      ),
    )
    .build()
  assert_eq(spec.diagnose(cfg).length(), 0)
}

///|
/// 自定义取值域与 `Rule::custom` 同消息
test "custom constraint reuses the rule message" {
  let spec = Spec::new([
    OptionSpec::str("db.host").with_check("non-empty", fn(value) {
      match value.kind {
        ValueKind::Str(text) =>
          if text.length() == 0 {
            Some("empty string")
          } else {
            None
          }
        kind => Some(kind.name())
      }
    }),
  ])
  let cfg = Config::new()
    .add(
      MemorySource::new(
        Value::table({ "db": Value::table({ "host": Value::str("") }) }),
      ),
    )
    .build()
  assert_eq(
    spec.diagnose(cfg)[0].error().to_string(),
    "invalid value for key 'db.host': expected non-empty, got empty string",
  )
}

///|
/// 默认值拼成树，当最低优先级来源；后面的来源只补空缺
test "defaults act as the lowest layer" {
  let spec = Spec::new([
    OptionSpec::int("db.port").with_default(Value::int(5432L)),
    OptionSpec::str("db.host").with_default(Value::str("localhost")),
    OptionSpec::bool("debug").with_default(Value::bool(false)),
  ])
  let cfg = Config::new()
    .add(MemorySource::new(spec.defaults()))
    .add(
      MemorySource::new(
        Value::table({ "db": Value::table({ "port": Value::int(8080L) }) }),
      ),
    )
    .build()
  assert_eq(cfg.get_int("db.port"), 8080L)
  assert_eq(cfg.get_string("db.host"), "localhost")
  assert_false(cfg.get_bool("debug"))
}

///|
/// 坏默认值也会被规格规则抓住
test "bad defaults are diagnosed" {
  let spec = Spec::new([
    OptionSpec::int("db.port")
    .with_int_range(1L, 65535L)
    .with_default(Value::int(0L)),
  ])
  let cfg = Config::new().add(MemorySource::new(spec.defaults())).build()
  let report = spec.diagnose(cfg)
  assert_eq(report.length(), 1)
  assert_eq(
    report[0].error().to_string(),
    "invalid value for key 'db.port': expected 1..65535, got 0",
  )
}

///|
/// 同一路径写两次，后一个生效
test "duplicate paths keep the later one" {
  let spec = Spec::new([
    OptionSpec::int("db.port").with_int_range(1L, 10L),
    OptionSpec::int("db.port").with_int_range(100L, 65535L),
  ])
  assert_eq(spec.options().length(), 1)
  let within = Config::new()
    .add(
      MemorySource::new(
        Value::table({ "db": Value::table({ "port": Value::int(5432L) }) }),
      ),
    )
    .build()
  assert_eq(spec.diagnose(within).length(), 0)
  let outside = Config::new()
    .add(
      MemorySource::new(
        Value::table({ "db": Value::table({ "port": Value::int(5L) }) }),
      ),
    )
    .build()
  assert_eq(
    spec.diagnose(outside)[0].error().to_string(),
    "invalid value for key 'db.port': expected 100..65535, got 5",
  )
}

///|
/// 文档表格：类型、默认值、说明，单元格竖线转义
test "to_markdown renders the table" {
  let spec = Spec::new([
    OptionSpec::int("db.port")
    .with_int_range(1L, 65535L)
    .with_default(Value::int(5432L))
    .with_help("listen port"),
    OptionSpec::array("tags", OptionKind::Str).with_default(
      Value::array([Value::str("a"), Value::str("b")]),
    ),
    OptionSpec::str("note").with_help("a | b"),
  ])
  assert_eq(
    spec.to_markdown(),
    "| Key | Type | Default | Description |\n| --- | --- | --- | --- |\n| db.port | Int | `5432` | listen port |\n| tags | array of Str | `[\"a\", \"b\"]` |  |\n| note | Str |  | a \\| b |\n",
  )
}

///|
/// 类型不符时，期望类型按 `OptionKind::name` 的词汇写进消息
test "type mismatches name the expected kind" {
  let spec = Spec::new([
    OptionSpec::bool("flag"),
    OptionSpec::float("ratio"),
    OptionSpec::bytes("raw"),
  ])
  let cfg = Config::new()
    .add(
      MemorySource::new(
        Value::table({
          "flag": Value::str("yes"),
          "ratio": Value::str("half"),
          "raw": Value::str("text"),
        }),
      ),
    )
    .build()
  let report = spec.diagnose(cfg)
  assert_eq(report.length(), 3)
  assert_eq(report[0].error().to_string(), "key 'flag': expected Bool, got Str")
  assert_eq(
    report[1].error().to_string(),
    "key 'ratio': expected Float, got Str",
  )
  assert_eq(report[2].error().to_string(), "key 'raw': expected Bytes, got Str")
}

///|
/// 字符串长度取值域，消息与 `Rule::string_len` 一字不差
test "string length domains are enforced" {
  let spec = Spec::new([OptionSpec::str("name").with_str_len(1, 4)])
  let cfg = Config::new()
    .add(MemorySource::new(Value::table({ "name": Value::str("toolong") })))
    .build()
  let report = spec.diagnose(cfg)
  assert_eq(report.length(), 1)
  assert_eq(
    report[0].error().to_string(),
    "invalid value for key 'name': expected 1..4 characters, got 7 characters",
  )
}

///|
/// 没有默认值的选项不进默认值树
test "options without a default contribute nothing" {
  let spec = Spec::new([
    OptionSpec::int("db.port").with_default(Value::int(5432L)),
    OptionSpec::str("db.host"),
  ])
  let cfg = Config::new().add(MemorySource::new(spec.defaults())).build()
  assert_eq(cfg.get_int("db.port"), 5432L)
  let missing = try {
    let _ = cfg.get_string("db.host")
    None
  } catch {
    e => Some(e)
  }
  assert_true(missing is Some(@config.ConfigError::MissingKey(_)))
}

///|
/// 整节是 `null`：未知键检查安静跳过，子键取不到值报类型不符
test "a null section is not an unknown key" {
  let spec = Spec::new([OptionSpec::int("cache.ttl")])
  let cfg = Config::new()
    .add(MemorySource::new(Value::table({ "cache": Value::null() })))
    .build()
  let report = spec.diagnose(cfg)
  assert_eq(report.length(), 1)
  assert_eq(
    report[0].error().to_string(),
    "key 'cache.ttl': expected Table, got Null",
  )
}

///|
/// 标量默认值让位给后写的分节默认值
test "a scalar default gives way to a section default" {
  let spec = Spec::new([
    OptionSpec::int("db").with_default(Value::int(1L)),
    OptionSpec::int("db.port").with_default(Value::int(2L)),
  ])
  let cfg = Config::new().add(MemorySource::new(spec.defaults())).build()
  assert_eq(cfg.get_int("db.port"), 2L)
  let error = try {
    let _ = cfg.get_int("db")
    None
  } catch {
    e => Some(e)
  }
  assert_true(error is Some(@config.ConfigError::TypeMismatch(_, _, _)))
}

///|
/// 文档表格：默认值的各种形态都写得出
test "to_markdown renders every default type" {
  let spec = Spec::new([
    OptionSpec::bool("flag").with_default(Value::bool(true)),
    OptionSpec::float("ratio").with_default(Value::float(1.5)),
    OptionSpec::bytes("raw").with_default(Value::bytes(b"raw")),
    OptionSpec::int("maybe").with_default(Value::null()),
  ])
  assert_eq(
    spec.to_markdown(),
    "| Key | Type | Default | Description |\n| --- | --- | --- | --- |\n| flag | Bool | `true` |  |\n| ratio | Float | `1.5` |  |\n| raw | Bytes | `bytes` |  |\n| maybe | Int | `null` |  |\n",
  )
}

///|
/// 字符串默认值里的引号和反斜杠要转义
test "string defaults escape quotes" {
  let spec = Spec::new([
    OptionSpec::str("note").with_default(Value::str("a\"b")),
  ])
  assert_eq(
    spec.to_markdown(),
    "| Key | Type | Default | Description |\n| --- | --- | --- | --- |\n| note | Str | `\"a\\\"b\"` |  |\n",
  )
}

///|
/// 空路径没有段，默认值无处可挂
test "an empty path contributes no default" {
  let spec = Spec::new([OptionSpec::int("").with_default(Value::int(1L))])
  let empty = match spec.defaults().kind {
    ValueKind::Table(table) => table.length() == 0
    _ => false
  }
  assert_true(empty)
}

///|
/// 候选集取值域，消息与 `Rule::one_of` 一字不差
test "one-of domains are enforced" {
  let spec = Spec::new([
    OptionSpec::str("log.level").with_one_of(["debug", "info"]),
  ])
  let cfg = Config::new()
    .add(
      MemorySource::new(
        Value::table({ "log": Value::table({ "level": Value::str("verbose") }) }),
      ),
    )
    .build()
  let report = spec.diagnose(cfg)
  assert_eq(report.length(), 1)
  assert_eq(
    report[0].error().to_string(),
    "invalid value for key 'log.level': expected debug / info, got verbose",
  )
}

///|
/// 数组选项不接受非数组的值
test "an array option rejects a non-array value" {
  let spec = Spec::new([OptionSpec::array("tags", OptionKind::Str)])
  let cfg = Config::new()
    .add(MemorySource::new(Value::table({ "tags": Value::str("a,b") })))
    .build()
  let report = spec.diagnose(cfg)
  assert_eq(report.length(), 1)
  assert_eq(
    report[0].error().to_string(),
    "key 'tags': expected Array, got Str",
  )
}

///|
/// 表类型的默认值在文档里写成 `table`
test "a table default renders as table" {
  let spec = Spec::new([
    OptionSpec::int("db").with_default(Value::table({ "port": Value::int(1L) })),
  ])
  assert_eq(
    spec.to_markdown(),
    "| Key | Type | Default | Description |\n| --- | --- | --- | --- |\n| db | Int | `table` |  |\n",
  )
}
