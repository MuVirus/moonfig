///|
/// 环境变量来源：把进程环境变量读成一棵树。
///
/// **前缀决定读谁。** 只有以 `prefix` 开头的变量会被读进来，其余忽略；
/// 前缀本身不参与键名。`EnvSource::new("APP_")` 读 `APP_DB_PORT`，
/// 键是 `db_port`；要 `db.port` 就加 `with_separator("_")`。`EnvSource::all()`
/// 读全部变量。
///
/// **默认只有点算层级。** `APP_DB_PORT` → `db_port`，`APP_DB.PORT` → `db.port`。
/// 下划线要当层级得显式开：`with_separator("_")` 后 `APP_DB_PORT` → `db.port`。
/// 用 `with_separator("__")` 时双下划线分层、单个下划线留在键名里：
/// `APP_DB__HOST_NAME` → `db.host_name`。键名统一转小写，因为环境变量习惯
/// 全大写，而路径习惯小写。
///
/// **值按字面猜类型。** `"true"` / `"false"` 是布尔，整数按 `Int64` 解析
/// （超出范围报错），带小数点或指数的是浮点，其余是字符串。空值是空字符串。
///
/// **冲突报错，不猜谁该赢。** `APP_DB=1` 和 `APP_DB_PORT=2` 同时存在时，
/// `db` 已经是整数，没法再放 `db.port`，报 `ParseError` 并点名两个变量；
/// 两个变量只差大小写时同样报错。
///
/// 整层共用一个 site：`kind` 是 `Env`，`describe` 按路径查回具体变量名，
/// 所以用 `with_separator("_")` 时 `origin_of("db.port")` 能指出是 `APP_DB_PORT`，
/// 而 `Value` 上不存这个字符串。
pub struct EnvSource {
  prefix : String
  separator : String
}

///|
/// 环境变量层的 site：保留前缀和「路径 → 变量名」的索引。
///
/// 索引来自这次真正读到的变量，不是格式化好的 label；`describe` 时才拼成
/// `env:APP_DB_PORT`。表节点在索引里没有条目，退回 `env:APP_*`。
priv struct EnvSite {
  prefix : String
  names : Map[String, String]
}

///|
impl @config.OriginSite for EnvSite with fn kind(_ : EnvSite) -> @config.SourceKind {
  @config.SourceKind::Env
}

///|
impl @config.OriginSite for EnvSite with fn describe(
  self : EnvSite,
  path : @config.KeyPath,
) -> String {
  match self.names.get(path.to_string()) {
    Some(name) => "env:\{name}"
    None => "env:\{self.prefix}*"
  }
}

///|
/// 读以 `prefix` 开头的环境变量
///
/// Example:
///
/// ```mbt check
/// test {
///   @env.set_env_var("MOONFIG_DEMO_PORT", "6543")
///   let cfg = @config.Config::new()
///     .add(@env_source.EnvSource::new("MOONFIG_DEMO_"))
///     .build()
///   assert_eq(cfg.get_int("port"), 6543L)
///   @env.unset_env_var("MOONFIG_DEMO_PORT")
/// }
/// ```
pub fn EnvSource::new(prefix : String) -> EnvSource {
  { prefix, separator: "", }
}

///|
/// 读全部环境变量
pub fn EnvSource::all() -> EnvSource {
  { prefix: "", separator: "", }
}

///|
/// 选环境变量名里的层级分隔符；默认空串，只按 `.` 分层
///
/// 分隔符按字面匹配，可以多字符；`.` 永远分层。`with_separator("_")` 让
/// `APP_DB_PORT` → `db.port`；`with_separator("__")` 让
/// `APP_DB__HOST_NAME` → `db.host_name`，单个 `_` 留在键名里。
///
/// Example:
///
/// ```mbt check
/// test {
///   @env.set_env_var("MOONFIG_SEP_DB_PORT", "6543")
///   let cfg = @config.Config::new()
///     .add(@env_source.EnvSource::new("MOONFIG_SEP_").with_separator("_"))
///     .build()
///   assert_eq(cfg.get_int("db.port"), 6543L)
///   @env.unset_env_var("MOONFIG_SEP_DB_PORT")
/// }
/// ```
pub fn EnvSource::with_separator(
  self : EnvSource,
  separator : String,
) -> EnvSource {
  { prefix: self.prefix, separator, }
}

///|
pub impl @config.Source for EnvSource with fn collect(self : EnvSource) -> @config.Layer raise @config.ConfigError {
  let vars = @env.get_env_vars()
  let names : Array[String] = []
  for name, _ in vars {
    if name.has_prefix(self.prefix) {
      let key = name.strip_prefix(self.prefix).unwrap()
      // 前缀自己（`APP_`）不构成一个键
      if key.length() > 0 {
        names.push(name)
      }
    }
  }
  // 排序让结果和 Map 的遍历顺序无关
  names.sort()
  let root : Map[String, @config.Value] = Map([])
  let seen : Map[String, String] = Map([])
  for name in names {
    let key = name.strip_prefix(self.prefix).unwrap()
    let path = key_path(key, name, self.separator)
    let raw = vars.get(name).unwrap()
    let value = @config.Value::from_literal(raw) catch {
      @config.ConfigError::ParseError(message, position) =>
        raise @config.ConfigError::ParseError(
          "environment variable \{name}: \{message}",
          position,
        )
      error => raise error
    }
    assign(root, seen, path, name, value)
  }
  @config.Layer::new(
    @config.Value::table(root),
    Some(EnvSite::{ prefix: self.prefix, names: seen, } as &@config.OriginSite),
  )
}

///|
pub impl @config.Source for EnvSource with fn kind(_ : EnvSource) -> @config.SourceKind {
  @config.SourceKind::Env
}

///|
pub extend EnvSource with @config.Source::{collect, kind, raw_locator}

///|
/// 变量名 → 层级路径：去掉前缀后按 `.` 和给定分隔符拆层，统一转小写。
///
/// `.` 始终分层；分隔符为空时不再按别的字符拆，所以 `APP_DB_PORT` 是一个键。
/// 先按 `.` 拆，再按分隔符拆，两个方向都从左到右、不重叠。
fn key_path(
  key : StringView,
  name : String,
  separator : String,
) -> Array[String] raise @config.ConfigError {
  let path : Array[String] = []
  for part in key.split(".") {
    if separator.length() == 0 {
      push_segment(path, part, name)
    } else {
      for piece in part.split(separator.clamped_view()) {
        push_segment(path, piece, name)
      }
    }
  }
  path
}

///|
/// 一段键名收进路径；空的层说明变量名写坏了
fn push_segment(
  path : Array[String],
  segment : StringView,
  name : String,
) -> Unit raise @config.ConfigError {
  if segment.length() == 0 {
    raise @config.ConfigError::ParseError(
      "environment variable \{name}: key has an empty segment",
      None,
    )
  }
  let text = StringBuilder()
  for c in segment {
    text.write_char(c.to_ascii_lowercase())
  }
  path.push(text.to_string())
}

///|
/// 顺着层级路径写入，中间缺的层顺手建出来。
/// 路径被标量占了就报错，并点名写出这个键的变量。
fn assign(
  root : Map[String, @config.Value],
  seen : Map[String, String],
  path : Array[String],
  name : String,
  value : @config.Value,
) -> Unit raise @config.ConfigError {
  let mut cur = root
  let mut joined = ""
  let mut i = 0
  while i < path.length() - 1 {
    let seg = path[i]
    joined = if joined == "" { seg } else { "\{joined}.\{seg}" }
    let next = match cur.get(seg) {
      Some(existing) =>
        match existing.kind {
          @config.ValueKind::Table(table) => table
          k => {
            let owner = seen.get(joined).unwrap_or("?")
            raise @config.ConfigError::ParseError(
              "environment variable \{name}: \{joined} is already \{k.name()} (provided by \{owner}) and cannot be used as a path segment",
              None,
            )
          }
        }
      None => {
        let table : Map[String, @config.Value] = Map([])
        cur[seg] = @config.Value::table(table)
        table
      }
    }
    cur = next
    i += 1
  }
  let leaf = path[path.length() - 1]
  joined = if joined == "" { leaf } else { "\{joined}.\{leaf}" }
  match seen.get(joined) {
    Some(other) =>
      if other != name {
        raise @config.ConfigError::ParseError(
          "environment variables \{name} and \{other} both map to \{joined}",
          None,
        )
      }
    None => ()
  }
  seen[joined] = name
  cur[leaf] = value
}
