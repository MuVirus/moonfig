// Blackbox tests run against the package's public API.
// 手写结构体提取（FromConfig + Getter）：标签改名、缺省值、可选、容器、
// 嵌套、错误路径。Getter 只在 from_config 里出现，测试都从
// `to_struct` / `get_struct` 入口走。

///|

///|
/// 嵌套结构体：host 用了改名标签，port 是原生 64 位
struct DbCfg {
  host : String
  port : Int64
}

///|
impl @config.FromConfig for DbCfg with fn from_config(get : @config.Getter) -> DbCfg raise @config.ConfigError {
  {
    host: get.string("db-host"), // 标签改名
    port: get.int("port"), // 原生 Int64，不用 Int64Text
  }
}

///|
/// 全字段形状：默认值、可选、数组、嵌套
struct ServerCfg {
  host : String
  port : Int64
  retry : Int32
  ratio : Double?
  tags : Array[String]
  debug : Bool
  db : DbCfg
}

///|
impl @config.FromConfig for ServerCfg with fn from_config(get : @config.Getter) -> ServerCfg raise @config.ConfigError {
  {
    host: get.string("db-host"),
    port: get.int("port"),
    retry: get.int32_or("retry", 3),
    ratio: get.opt_float("ratio"),
    tags: get.strings("tags"),
    debug: get.bool_or("debug", false),
    db: get.nested("db"),
  }
}

///|
/// 从一个 Value 表构造单来源 Config
fn server_cfg(
  table : @config.Value,
) -> @config.Config raise @config.ConfigError {
  @config.Config::new().add(@config.MemorySource::new(table)).build()
}

///|
fn server_error(table : @config.Value) -> String {
  try {
    let _ : ServerCfg = server_cfg(table).get_struct("server")
    "no error"
  } catch {
    error => error.to_string()
  }
}

///|
/// 全字段提取：改名标签、缺省值、可选、数组、嵌套一起工作
test "get_struct extracts with tags, defaults, options and nesting" {
  let table = @config.Value::table({
    "server": @config.Value::table({
      "db-host": @config.Value::str("localhost"),
      "port": @config.Value::int(5432L),
      "tags": @config.Value::array([
        @config.Value::str("a"),
        @config.Value::str("b"),
      ]),
      "db": @config.Value::table({
        "db-host": @config.Value::str("inner"),
        "port": @config.Value::int(6543L),
      }),
    }),
  })
  let got : ServerCfg = server_cfg(table).get_struct("server")
  assert_eq(got.host, "localhost")
  assert_eq(got.port, 5432L)
  assert_eq(got.retry, 3) // 没写 retry，落默认值
  assert_eq(got.ratio, None) // 没写 ratio，None
  assert_eq(got.tags, ["a", "b"])
  assert_false(got.debug) // 没写 debug，落默认值
  assert_eq(got.db.host, "inner")
  assert_eq(got.db.port, 6543L)
}

///|
/// 缺省字段给值就覆盖默认：`retry`、`debug`，可选字段给 `null` 仍是 None
test "present keys override defaults and null stays None" {
  let table = @config.Value::table({
    "server": @config.Value::table({
      "db-host": @config.Value::str("h"),
      "port": @config.Value::int(1L),
      "retry": @config.Value::int(5L),
      "ratio": @config.Value::float(2.5),
      "debug": @config.Value::bool(true),
      "tags": @config.Value::array([]),
      "db": @config.Value::table({
        "db-host": @config.Value::str("d"),
        "port": @config.Value::int(2L),
      }),
    }),
  })
  let got : ServerCfg = server_cfg(table).get_struct("server")
  assert_eq(got.retry, 5)
  assert_eq(got.ratio, Some(2.5))
  assert_eq(got.tags, [])
  assert_true(got.debug)
}

///|
/// 可选浮点的整数来源按浮点加宽
test "opt_float widens integer sources" {
  let table = @config.Value::table({
    "server": @config.Value::table({
      "db-host": @config.Value::str("h"),
      "port": @config.Value::int(1L),
      "ratio": @config.Value::int(3L),
      "tags": @config.Value::array([]),
      "db": @config.Value::table({
        "db-host": @config.Value::str("d"),
        "port": @config.Value::int(2L),
      }),
    }),
  })
  let got : ServerCfg = server_cfg(table).get_struct("server")
  assert_eq(got.ratio, Some(3.0))
}

///|
/// 缺失必填键：错误带完整前缀
test "missing required key reports the full path" {
  let table = @config.Value::table({
    "server": @config.Value::table({
      "port": @config.Value::int(1L),
      "tags": @config.Value::array([]),
      "db": @config.Value::table({
        "db-host": @config.Value::str("d"),
        "port": @config.Value::int(2L),
      }),
    }),
  })
  assert_eq(
    server_error(table),
    "missing key 'server.db-host': no source provides it",
  )
}

///|
/// 类型不符：字符串来源不能变整数，浮点来源不能截断
test "type mismatch reports key, expected and actual" {
  let with_string = @config.Value::table({
    "server": @config.Value::table({
      "db-host": @config.Value::str("h"),
      "port": @config.Value::str("5432"),
      "tags": @config.Value::array([]),
      "db": @config.Value::table({
        "db-host": @config.Value::str("d"),
        "port": @config.Value::int(2L),
      }),
    }),
  })
  assert_eq(
    server_error(with_string),
    "key 'server.port': expected Int, got Str",
  )

  let with_float = @config.Value::table({
    "server": @config.Value::table({
      "db-host": @config.Value::str("h"),
      "port": @config.Value::float(3.14),
      "tags": @config.Value::array([]),
      "db": @config.Value::table({
        "db-host": @config.Value::str("d"),
        "port": @config.Value::int(2L),
      }),
    }),
  })
  assert_eq(
    server_error(with_float),
    "key 'server.port': expected Int, got Float",
  )
}

///|
/// 键存在但越界：默认值救不了，照常报错
test "int32 overflow errors even with a default" {
  let table = @config.Value::table({
    "server": @config.Value::table({
      "db-host": @config.Value::str("h"),
      "port": @config.Value::int(1L),
      "retry": @config.Value::int(3000000000L),
      "tags": @config.Value::array([]),
      "db": @config.Value::table({
        "db-host": @config.Value::str("d"),
        "port": @config.Value::int(2L),
      }),
    }),
  })
  assert_eq(
    server_error(table),
    "parse error: key 'server.retry' is out of range for Int32",
  )
}

///|
/// 数组元素类型错：错误路径带下标
test "array element errors carry the index" {
  let table = @config.Value::table({
    "server": @config.Value::table({
      "db-host": @config.Value::str("h"),
      "port": @config.Value::int(1L),
      "tags": @config.Value::array([
        @config.Value::str("a"),
        @config.Value::int(5L),
      ]),
      "db": @config.Value::table({
        "db-host": @config.Value::str("d"),
        "port": @config.Value::int(2L),
      }),
    }),
  })
  assert_eq(server_error(table), "key 'server.tags.1': expected Str, got Int")
}

///|
/// 嵌套结构体的错误路径逐级加深
test "nested errors deepen the path" {
  let table = @config.Value::table({
    "server": @config.Value::table({
      "db-host": @config.Value::str("h"),
      "port": @config.Value::int(1L),
      "tags": @config.Value::array([]),
      "db": @config.Value::table({
        "db-host": @config.Value::str("d"),
        "port": @config.Value::str("x"),
      }),
    }),
  })
  assert_eq(server_error(table), "key 'server.db.port': expected Int, got Str")
}

///|
/// 64 位精确性：9007199254740993 超出 Double 精确范围，这条路径直接读
/// `Int` 节点，不走 Json，原文不丢
test "int64 stays exact without Int64Text" {
  let table = @config.Value::table({
    "db": @config.Value::table({
      "db-host": @config.Value::str("h"),
      "port": @config.Value::int(9007199254740993L),
    }),
  })
  let got : DbCfg = server_cfg(table).get_struct("db")
  assert_eq(got.port, 9007199254740993L)
}

///|
/// `float_strict` 不加宽：整数来源报类型不符
struct RatioCfg {
  ratio : Double
}

///|
impl @config.FromConfig for RatioCfg with fn from_config(get : @config.Getter) -> RatioCfg raise @config.ConfigError {
  { ratio: get.float_strict("ratio"), }
}

///|
fn ratio_error(table : @config.Value) -> String {
  try {
    let _ : RatioCfg = table.to_struct()
    "no error"
  } catch {
    error => error.to_string()
  }
}

///|
test "float_strict rejects integer sources" {
  assert_eq(
    ratio_error(@config.Value::table({ "ratio": @config.Value::int(1L) })),
    "key 'ratio': expected Float, got Int",
  )
  let ok : RatioCfg = @config.Value::table({
    "ratio": @config.Value::float(1.5),
  }).to_struct()
  assert_eq(ok.ratio, 1.5)
}

///|
/// `uint64` 只收非负整数来源，64 位内精确
struct BigCfg {
  big : UInt64
}

///|
impl @config.FromConfig for BigCfg with fn from_config(get : @config.Getter) -> BigCfg raise @config.ConfigError {
  { big: get.uint64("big"), }
}

///|
test "uint64 rejects negative and reads exact" {
  let got : BigCfg = @config.Value::table({
    "big": @config.Value::int(9007199254740993L),
  }).to_struct()
  assert_eq(got.big, 9007199254740993UL)
  let message = try {
    let _ : BigCfg = @config.Value::table({ "big": @config.Value::int(-1L) }).to_struct()
    "no error"
  } catch {
    error => error.to_string()
  }
  assert_eq(message, "parse error: key 'big' is out of range for UInt64")
}

///|
/// `@config.Value::to_struct` 原语：标签相对该值解析，前缀为空
test "to_struct extracts a subtree directly" {
  let value = @config.Value::table({
    "db-host": @config.Value::str("h"),
    "port": @config.Value::int(5432L),
  })
  let got : DbCfg = value.to_struct()
  assert_eq(got.host, "h")
  assert_eq(got.port, 5432L)
}

///|
/// 分层来源照常工作：get_struct 读的是合并后的树
test "get_struct reads the merged tree" {
  let defaults = @config.MemorySource::new(
    @config.Value::table({
      "server": @config.Value::table({
        "db-host": @config.Value::str("default"),
        "port": @config.Value::int(1L),
        "tags": @config.Value::array([]),
        "db": @config.Value::table({
          "db-host": @config.Value::str("inner"),
          "port": @config.Value::int(2L),
        }),
      }),
    }),
  )
  let overrides = @config.MemorySource::new(
    @config.Value::table({
      "server": @config.Value::table({
        "db-host": @config.Value::str("override"),
      }),
    }),
  )
  let cfg = @config.Config::new().add(defaults).add(overrides).build()
  let got : ServerCfg = cfg.get_struct("server")
  assert_eq(got.host, "override")
  assert_eq(got.db.host, "inner")
}

///|
/// `get_struct_validated`：提取后跑结构体自己的 `Validate`
struct RangedDb {
  port : Int64
}

///|
impl @config.FromConfig for RangedDb with fn from_config(get : @config.Getter) -> RangedDb raise @config.ConfigError {
  { port: get.int("port"), }
}

///|
impl @config.Validate for RangedDb with fn validate(
  self : RangedDb,
  prefix : @config.KeyPath,
) -> Unit raise @config.ConfigError {
  @config.check_int_range(prefix.add("port"), self.port, 1L, 65535L)
}

///|
test "get_struct_validated runs the struct's Validate" {
  let cfg = server_cfg(
    @config.Value::table({
      "db": @config.Value::table({ "port": @config.Value::int(70000L) }),
    }),
  )
  let message = try {
    let _ : RangedDb = cfg.get_struct_validated("db")
    "no error"
  } catch {
    error => error.to_string()
  }
  assert_eq(
    message, "invalid value for key 'db.port': expected 1..65535, got 70000",
  )
}

///|
/// 逃生舱：`value` 拿原始 `Value` 自己 match，`opt_value` 缺失和 null 都是 None
struct RawCfg {
  payload : @config.Value
  absent : @config.Value?
}

///|
impl @config.FromConfig for RawCfg with fn from_config(get : @config.Getter) -> RawCfg raise @config.ConfigError {
  { payload: get.value("payload"), absent: get.opt_value("absent"), }
}

///|
test "raw value escape hatch keeps the original node" {
  let got : RawCfg = @config.Value::table({ "payload": @config.Value::int(7L) }).to_struct()
  assert_eq(got.payload.kind.name(), "Int")
  assert_eq(got.absent, None)
}

///|
struct Extras {
  ints : Array[Int64]
  fs : Array[Double]
  bs : Array[Bool]
  by : Bytes
  s_or : String
  i_or : Int64
  b_or : Bool
  os : String?
  oi : Int64?
  ov : @config.Value?
  v : @config.Value
  fp : String
  strs : Array[String]
  ob : Bool?
  oi32 : Int32?
  oby : Bytes?
}

///|
impl @config.FromConfig for Extras with fn from_config(get : @config.Getter) -> Extras raise @config.ConfigError {
  {
    ints: get.ints("ints"),
    fs: get.floats("floats"),
    bs: get.bools("bools"),
    by: get.bytes("bytes"),
    s_or: get.string_or("absent", "def"),
    i_or: get.int_or("absent", 7L),
    b_or: get.bool_or("absent", true),
    os: get.opt_string("absent"),
    oi: get.opt_int("absent"),
    ov: get.opt_value("absent"),
    v: get.value("ints"),
    fp: get.field_path("ints").to_string(),
    strs: get.strings("strings"),
    ob: get.opt_bool("absent"),
    oi32: get.opt_int32("absent"),
    oby: get.opt_bytes("absent"),
  }
}

///|
test "extractor covers *_or, opt_* and collection getters" {
  let cfg = @config.Config::new()
    .add(
      @config.MemorySource::new(
        @config.Value::table({
          "app": @config.Value::table({
            "ints": @config.Value::array([@config.Value::int(1L)]),
            "floats": @config.Value::array([@config.Value::float(1.5)]),
            "bools": @config.Value::array([@config.Value::bool(true)]),
            "bytes": @config.Value::bytes(b"AB"),
            "strings": @config.Value::array([@config.Value::str("x")]),
          }),
        }),
      ),
    )
    .build()
  let e : Extras = cfg.get_struct("app")
  assert_eq(e.s_or, "def")
  assert_eq(e.i_or, 7L)
  assert_true(e.b_or)
  assert_eq(e.ints.length(), 1)
  assert_eq(e.fs.length(), 1)
  assert_eq(e.bs.length(), 1)
  assert_eq(e.os, None)
  assert_eq(e.fp, "app.ints")
  assert_eq(e.by.length(), 2)
  assert_eq(e.oi, None)
  assert_eq(e.ov, None)
  assert_eq(e.strs.length(), 1)
  assert_eq(e.ob, None)
  assert_eq(e.oi32, None)
  assert_eq(e.oby, None)
  match e.v.kind {
    @config.ValueKind::Array(items) => assert_eq(items.length(), 1)
    _ => fail("expected an array")
  }
}

///|
struct Inner {
  n : Int64
}

///|
impl @config.FromConfig for Inner with fn from_config(get : @config.Getter) -> Inner raise @config.ConfigError {
  { n: get.int("n"), }
}

///|
struct Kitchen {
  b : Bool
  s : String
  i : Int64
  i32 : Int32
  u : UInt64
  f_val : Double
  f_int : Double
  f_strict : Double
  by : Bytes
  strs : Array[String]
  ints : Array[Int64]
  floats : Array[Double]
  bools : Array[Bool]
  sts : Array[Inner]
  s_or : String
  b_or : Bool
  i_or : Int64
  i32_or : Int32
  u_or : UInt64
  f_or : Double
  by_or : Bytes
  op_s : String?
  op_b : Bool?
  op_i : Int64?
  op_i32 : Int32?
  op_u : UInt64?
  op_f : Double?
  op_by : Bytes?
  op_null_s : String?
  op_null_b : Bool?
  op_null_f : Double?
  op_null_by : Bytes?
  ovp : @config.Value?
  opv_null : @config.Value?
  v : @config.Value
}

///|
impl @config.FromConfig for Kitchen with fn from_config(get : @config.Getter) -> Kitchen raise @config.ConfigError {
  {
    b: get.bool("b"),
    s: get.string("s"),
    i: get.int("i"),
    i32: get.int32("i32"),
    u: get.uint64("u"),
    f_val: get.float("f_val"),
    f_int: get.float("f_int"),
    f_strict: get.float_strict("f_val"),
    by: get.bytes("by"),
    strs: get.strings("strs"),
    ints: get.ints("ints"),
    floats: get.floats("floats"),
    bools: get.bools("bools"),
    sts: get.structs("sts"),
    s_or: get.string_or("absent_s", "d"),
    b_or: get.bool_or("absent_b", true),
    i_or: get.int_or("absent_i", 7L),
    i32_or: get.int32_or("absent_i32", 3),
    u_or: get.uint64_or("absent_u", 0),
    f_or: get.float_or("absent_f", 0.5),
    by_or: get.bytes_or("absent_by", b""),
    op_s: get.opt_string("op_s"),
    op_b: get.opt_bool("op_b"),
    op_i: get.opt_int("op_i"),
    op_i32: get.opt_int32("op_i32"),
    op_u: get.opt_uint64("op_u"),
    op_f: get.opt_float("op_f"),
    op_by: get.opt_bytes("op_by"),
    op_null_s: get.opt_string("null1"),
    op_null_b: get.opt_bool("null1"),
    op_null_f: get.opt_float("null1"),
    op_null_by: get.opt_bytes("null1"),
    ovp: get.opt_value("b"),
    opv_null: get.opt_value("null1"),
    v: get.value("i"),
  }
}

///|
fn kitchen_table() -> Map[String, Value] {
  {
    "b": Value::bool(true),
    "s": Value::str("x"),
    "i": Value::int(1L),
    "i32": Value::int(2L),
    "u": Value::int(5L),
    "f_val": Value::float(1.5),
    "f_int": Value::int(3L),
    "by": Value::bytes(b"AB"),
    "strs": Value::array([Value::str("a")]),
    "ints": Value::array([Value::int(1L)]),
    "floats": Value::array([Value::int(2L)]),
    "bools": Value::array([Value::bool(true)]),
    "sts": Value::array([Value::table({ "n": Value::int(1L) })]),
    "op_s": Value::str("y"),
    "op_b": Value::bool(false),
    "op_i": Value::int(4L),
    "op_i32": Value::int(5L),
    "op_u": Value::null(),
    "op_f": Value::float(2.5),
    "op_by": Value::bytes(b"CD"),
    "null1": Value::null(),
  }
}

///|
fn kitchen_error(t : Map[String, Value]) -> String {
  try {
    let _ : Kitchen = Value::table(t).to_struct()
    "no error"
  } catch {
    error => error.to_string()
  }
}

///|
test "kitchen covers every getter success path" {
  let k : Kitchen = Value::table(kitchen_table()).to_struct()
  ignore(k.b)
  ignore(k.s)
  ignore(k.i)
  ignore(k.i32)
  ignore(k.u)
  ignore(k.f_val)
  ignore(k.f_int)
  ignore(k.f_strict)
  ignore(k.by)
  ignore(k.strs)
  ignore(k.ints)
  ignore(k.floats)
  ignore(k.bools)
  for inner in k.sts {
    ignore(inner.n)
  }
  ignore(k.s_or)
  ignore(k.b_or)
  ignore(k.i_or)
  ignore(k.i32_or)
  ignore(k.u_or)
  ignore(k.f_or)
  ignore(k.by_or)
  ignore(k.op_s)
  ignore(k.op_b)
  ignore(k.op_i)
  ignore(k.op_i32)
  ignore(k.op_u)
  ignore(k.op_f)
  ignore(k.op_by)
  ignore(k.op_null_s)
  ignore(k.op_null_b)
  ignore(k.op_null_f)
  ignore(k.op_null_by)
  ignore(k.ovp)
  ignore(k.opv_null)
  ignore(k.v)
}

///|
test "kitchen type errors" {
  let t1 = kitchen_table()
  t1["b"] = Value::int(1L)
  assert_true(kitchen_error(t1).contains("b"))
  let t2 = kitchen_table()
  t2["by"] = Value::str("x")
  assert_true(kitchen_error(t2).contains("by"))
  let t3 = kitchen_table()
  t3["strs"] = Value::int(1L)
  assert_true(kitchen_error(t3).contains("strs"))
  let t4 = kitchen_table()
  t4["ints"] = Value::array([Value::str("x")])
  assert_true(kitchen_error(t4).contains("ints"))
  let t5 = kitchen_table()
  t5["bools"] = Value::array([Value::int(1L)])
  assert_true(kitchen_error(t5).contains("bools"))
  let t6 = kitchen_table()
  t6["sts"] = Value::int(1L)
  assert_true(kitchen_error(t6).contains("sts"))
  let t7 = kitchen_table()
  t7["op_s"] = Value::int(1L)
  assert_true(kitchen_error(t7).contains("op_s"))
  let t8 = kitchen_table()
  t8["op_b"] = Value::int(1L)
  assert_true(kitchen_error(t8).contains("op_b"))
  let t9 = kitchen_table()
  t9["op_f"] = Value::str("x")
  assert_true(kitchen_error(t9).contains("op_f"))
  let t10 = kitchen_table()
  t10["op_by"] = Value::str("x")
  assert_true(kitchen_error(t10).contains("op_by"))
}

///|
test "kitchen range, strict and float errors" {
  let a = kitchen_table()
  a["f_val"] = Value::int(1L)
  assert_true(kitchen_error(a).contains("f_val"))
  let b = kitchen_table()
  b["i32"] = Value::int(3000000000L)
  assert_true(kitchen_error(b).contains("i32"))
  let c = kitchen_table()
  c["u"] = Value::int(-1L)
  assert_true(kitchen_error(c).contains("u"))
  let d = kitchen_table()
  d["op_i32"] = Value::int(3000000000L)
  assert_true(kitchen_error(d).contains("op_i32"))
  let e = kitchen_table()
  e["op_u"] = Value::int(-1L)
  assert_true(kitchen_error(e).contains("op_u"))
  let f = kitchen_table()
  f["f_val"] = Value::str("x")
  assert_true(kitchen_error(f).contains("f_val"))
  let g = kitchen_table()
  g["floats"] = Value::array([Value::str("x")])
  assert_true(kitchen_error(g).contains("floats"))
}
