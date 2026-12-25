// Blackbox tests for the json package, against its public API.

///|
using @config {
  type StringSource,
  type Config,
  type ConfigError,
  type MemorySource,
  type SourcePosition,
  type Value,
}

///|
using @json_format {
  type JsonFormat,
  extract,
  extract_from,
  extract_validated_from,
}

///|
/// 测试里省掉重复的 `StringSource::new(..., JsonFormat::new())`
fn json(text : String) -> StringSource {
  StringSource::new(text, JsonFormat::new())
}

///|
/// 用户自己的类型只要 `derive(FromJson)`，库不生成任何代码
#derive(@json.FromJson)
struct DbCfg {
  host : String
  port : Int32
}

///|
pub extend DbCfg with @json.FromJson::{from_json}

///|
/// 结构体自己的约束：端口必须落在合法范围内
impl @config.Validate for DbCfg with fn validate(
  self : DbCfg,
  prefix : @config.KeyPath,
) -> Unit raise @config.ConfigError {
  @config.check_int_range(prefix.add("port"), self.port.to_int64(), 1L, 65535L)
}

///|
/// 64 位字段写 `Int64Text`：core 的 `Int64` 只吃 JSON 字符串，和本库的integermap对不上
#derive(@json.FromJson)
struct BigCfg {
  id : @json_format.Int64Text
}

///|
pub extend BigCfg with @json.FromJson::{from_json}

///|
/// 只用来验证「直接写 Int64」时的报错，不参与别的测试
#derive(@json.FromJson)
#warnings("-unused_field")
struct LegacyCfg {
  id : Int64
}

///|
pub extend LegacyCfg with @json.FromJson::{from_json}

///|
/// 浮点字段仍然要能正常提取；浮点探针不能把 `Double` 也拦掉
#derive(@json.FromJson)
struct RatioCfg {
  ratio : Double
}

///|
pub extend RatioCfg with @json.FromJson::{from_json}

///|
/// integer值取 `Int`，带小数的取 `Float`
test "json source splits int and float" {
  let cfg = Config::new()
    .add(
      json(
        "{\"api\": {\"url\": \"https://x.com\", \"timeout\": 30, \"ratio\": 1.5}}",
      ),
    )
    .build()
  assert_eq(cfg.get_string("api.url"), "https://x.com")
  assert_eq(cfg.get_int("api.timeout"), 30L)
  assert_eq(cfg.get_float("api.ratio"), 1.5)
}

///|
/// 整数来源可以加宽到 Double 字段
test "extract widens an integer into a Double field" {
  let cfg = Config::new().add(json("{\"ratio\": 1}")).build()
  let ratio : RatioCfg = extract_from(cfg, "")
  assert_eq(ratio.ratio, 1.0)
}

///|
/// `1.0` 这种integer值的浮点写法仍然按 Float 存，`get_int` 不能把它当integer。
test "integral float is not readable as Int" {
  let cfg = Config::new().add(json("{\"port\": 1.0}")).build()
  let message = try {
    ignore(cfg.get_int("port"))
    "no error"
  } catch {
    error => error.to_string()
  }
  assert_eq(message, "key 'port': expected Int, got Float")
  assert_eq(cfg.get_float("port"), 1.0)
}

///|
/// bad text报 ParseError，别崩
test "bad json raises ParseError" {
  let failed = try {
    // 解析发生在 build() 里，来源是坏的就要在这一步报出来
    let cfg = Config::new().add(json("{oops")).build()
    ignore(cfg.get_value("anything"))
    false
  } catch {
    ConfigError::ParseError(_, _) => true
    _ => false
  }
  assert_true(failed)
}

///|
/// 位置直接读字段，不用解析消息；`@json` 的列号从 0 起，归一到 1 起
test "bad json carries the position in the field" {
  let parts = try {
    ignore(JsonFormat::new().decode(b"{oops"))
    None
  } catch {
    ConfigError::ParseError(message, position) => Some((message, position))
    _ => None
  }
  assert_eq(
    parts,
    Some(("Invalid character 'o'", Some(SourcePosition::Text(1, Some(2))))),
  )
}

///|
/// 大integer端到端不丢：9007199254740993 超出 Double 精度
test "big int keeps full precision" {
  let cfg = Config::new().add(json("{\"id\": 9007199254740993}")).build()
  assert_eq(cfg.get_int("id"), 9007199254740993L)
}

///|
/// 提取到用户结构体
test "extract into user struct" {
  let cfg = Config::new()
    .add(json("{\"db\": {\"host\": \"localhost\", \"port\": 5432}}"))
    .build()
  let db : DbCfg = extract_from(cfg, "db")
  assert_eq(db.host, "localhost")
  assert_eq(db.port, 5432)
}

///|
/// 结构体里的 64 位字段用 `Int64Text`，超出 Double 精度也不丢
test "extract keeps 64-bit field exact" {
  let cfg = Config::new()
    .add(json("{\"db\": {\"id\": 9007199254740993}}"))
    .build()
  let big : BigCfg = extract_from(cfg, "db")
  assert_eq(big.id.to_int64(), 9007199254740993L)
}

///|
/// 结构体里直接写 Int64：报错并给出改法
test "extract explains Int64 fields" {
  let cfg = Config::new().add(json("{\"db\": {\"id\": 5432}}")).build()
  let message = try {
    let legacy : LegacyCfg = extract_from(cfg, "db")
    ignore(legacy)
    ""
  } catch {
    error => error.to_string()
  }
  assert_eq(
    message, "parse error: key 'db.id' is a 64-bit integer: declare the struct field as Int64Text or use get_int",
  )
}

///|
/// 64 位字段也不接受字符串来源：严格类型不做隐式转换
test "Int64Text rejects string source" {
  let cfg = Config::new().add(json("{\"db\": {\"id\": \"5432\"}}")).build()
  let message = try {
    let big : BigCfg = extract_from(cfg, "db")
    ignore(big)
    ""
  } catch {
    error => error.to_string()
  }
  assert_eq(message, "key 'db.id': expected Int64, got Str")
}

///|
/// 提取失败也报键名、期望类型、实际类型
test "extract reports key and types" {
  let cfg = Config::new()
    .add(json("{\"db\": {\"host\": \"localhost\", \"port\": \"5432\"}}"))
    .build()
  let message = try {
    let db : DbCfg = extract_from(cfg, "db")
    ignore(db)
    ""
  } catch {
    error => error.to_string()
  }
  assert_eq(message, "key 'db.port': expected Int, got Str")
}

///|
/// 浮点提取成 `Int` 不能截断：标准库的 `Int::from_json` 会直接 `to_int()`，
/// 库里的 `"NaN"` 探针负责把它拦下来。
test "extract rejects float into Int field" {
  let cfg = Config::new()
    .add(json("{\"db\": {\"host\": \"localhost\", \"port\": 5432.7}}"))
    .build()
  let message = try {
    let db : DbCfg = extract_from(cfg, "db")
    ignore(db)
    "no error"
  } catch {
    error => error.to_string()
  }
  assert_eq(message, "key 'db.port': expected Int, got Float")
}

///|
/// 同一棵树里的 `Double` 字段不受浮点探针影响，原值照常取回。
test "extract keeps fractional Double field" {
  let cfg = Config::new().add(json("{\"ratio\": 1.25}")).build()
  let ratio : RatioCfg = extract_from(cfg, "")
  assert_eq(ratio.ratio, 1.25)
}

///|
/// 提取也可以先拿原始值再走 `extract`
test "extract from raw value" {
  let cfg = Config::new()
    .add(json("{\"db\": {\"host\": \"localhost\", \"port\": 5432}}"))
    .build()
  let db : DbCfg = extract(cfg.get_value("db"))
  assert_eq(db.host, "localhost")
}

///|
/// JSON 来源和内存来源可以混着叠，后者赢
///
/// 这是核心 `Config` 不认识任何格式的最好证明：两个来源分属两个包，
/// 却能进同一个 `Config`。
test "json and memory sources combine" {
  let cfg = Config::new()
    .add(json("{\"db\": {\"host\": \"localhost\", \"port\": 5432}}"))
    .add(
      MemorySource::new(
        Value::table({ "db": Value::table({ "port": Value::int(6543L) }) }),
      ),
    )
    .build()
  assert_eq(cfg.get_string("db.host"), "localhost")
  assert_eq(cfg.get_int("db.port"), 6543L)
}

///|
/// 提取后立刻跑结构体自己的 `Validate`，路径拼上提取时的前缀
test "extract_validated_from reports the constraint" {
  let cfg = Config::new()
    .add(json("{\"db\": {\"host\": \"localhost\", \"port\": 70000}}"))
    .build()
  let message = try {
    let _ : DbCfg = extract_validated_from(cfg, "db")
    "no error"
  } catch {
    error => error.to_string()
  }
  assert_eq(
    message, "invalid value for key 'db.port': expected 1..65535, got 70000",
  )
}

///|
/// 符合约束时原样返回提取结果
test "extract_validated_from returns the struct" {
  let cfg = Config::new()
    .add(json("{\"db\": {\"host\": \"localhost\", \"port\": 5432}}"))
    .build()
  let db : DbCfg = extract_validated_from(cfg, "db")
  assert_eq(db.host, "localhost")
  assert_eq(db.port, 5432)
}

///|
/// StringSource 的层带格式给的位置表，端到端查得到
test "string sources carry positions" {
  let cfg = Config::new()
    .add(json("{\n  \"db\": { \"port\": 5432 }\n}"))
    .build()
  assert_eq(cfg.position_of("db.port"), Some(SourcePosition::Text(2, Some(19))))
  // 类型不符的取值错误也能查到位置
  let message = try {
    ignore(cfg.get_string("db.port"))
    None
  } catch {
    error => Some(error)
  }
  assert_true(message is Some(_))
  assert_eq(
    @config.position_of_error(cfg, message.unwrap()),
    Some(SourcePosition::Text(2, Some(19))),
  )
}

///|
test "to_json covers value kinds" {
  ignore(@json_format.to_json(@config.Value::null()))
  ignore(@json_format.to_json(@config.Value::bool(true)))
  ignore(@json_format.to_json(@config.Value::int(1L)))
  ignore(@json_format.to_json(@config.Value::float(1.5)))
  ignore(@json_format.to_json(@config.Value::str("x")))
  ignore(@json_format.to_json(@config.Value::bytes(b"AB")))
  ignore(
    @json_format.to_json(
      @config.Value::array([
        @config.Value::int(1L),
        @config.Value::table({ "a": @config.Value::int(2L) }),
      ]),
    ),
  )
}
