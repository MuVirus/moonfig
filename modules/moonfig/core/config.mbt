///|
/// 配置：一串来源、一条合并规则、一棵合并结果。
///
/// `build()` 之后来源就摊平成一棵树，取值全部走这棵树。
///
/// 这个类型不认识任何具体格式——它只认识 `Source`。
/// 想读 JSON、读文件、读环境变量，是来源包的事。
pub struct Config {
  sources : Array[&Source]
  rule : MergeRule
  priv strategies : Map[String, MergeStrategy]
  value : Value
}

///|
/// 创建一个新的配置，默认后加者优先
pub fn Config::new() -> Config {
  {
    sources: [],
    rule: MergeRule::LastWins,
    strategies: Map([], capacity=0),
    value: Value::table(Map([], capacity=0)),
  }
}

///|
/// 添加一个来源
pub fn Config::add(self : Config, source : &Source) -> Config {
  self.sources.push(source)
  self
}

///|
/// 换一条合并规则
pub fn Config::with_rule(self : Config, rule : MergeRule) -> Config {
  {
    sources: self.sources,
    rule,
    strategies: self.strategies,
    value: self.value,
  }
}

///|
/// 给一个路径声明列表合并策略；同一路径多次声明，后一次赢。
///
/// 策略只影响该路径上「两侧都是数组」的合并；路径要写全（`"db.hosts"`，
/// 不是 `"hosts"`）。`MergeRule::Custom` 自己接管合并，策略对它不生效。
///
/// Example:
///
/// ```mbt check
/// test {
///   let file = MemorySource::new(
///     Value::table({ "set": Value::array([Value::str("a")]) }),
///   )
///   let cli = MemorySource::new(
///     Value::table({ "set": Value::array([Value::str("b")]) }),
///   )
///   let cfg = Config::new()
///     .add(file)
///     .add(cli)
///     .with_strategy("set", @config.MergeStrategy::Append)
///     .build()
///   assert_eq(
///     cfg.get_value("set"),
///     Value::array([Value::str("a"), Value::str("b")]),
///   )
/// }
/// ```
pub fn Config::with_strategy(
  self : Config,
  path : String,
  strategy : MergeStrategy,
) -> Config {
  let strategies = self.strategies.copy()
  strategies[KeyPath::parse(path).to_string()] = strategy
  { sources: self.sources, rule: self.rule, strategies, value: self.value, }
}

///|
/// 按规则合并所有来源
pub fn Config::build(self : Config) -> Config raise ConfigError {
  {
    sources: [],
    rule: self.rule,
    strategies: self.strategies,
    value: self.merged(),
  }
}

///|
/// 当前配置对应的值：还有来源就现场合并，已经 `build` 过就直接用结果。
fn Config::merged(self : Config) -> Value raise ConfigError {
  if self.sources.is_empty() {
    return self.value
  }
  let ordered = self.ordered_sources()
  let rule = self.rule
  let mut acc : Value? = None
  for source in ordered {
    let layer = source.collect()
    let value = attach_origin(layer.value, layer.origin)
    acc = Some(
      match acc {
        None => value
        Some(base) =>
          match rule {
            MergeRule::Custom(custom) => custom(base, value)
            _ => merge_at(base, value, KeyPath::root(), self.strategies)
          }
      },
    )
  }
  acc.unwrap_or(Value::table(Map([], capacity=0)))
}

///|
/// 按合并规则决定来源的处理顺序；后面处理的优先级更高。
fn Config::ordered_sources(self : Config) -> Array[&Source] {
  let rule = self.rule
  match rule {
    MergeRule::FirstWins => self.sources.rev()
    MergeRule::ByKind(order) => {
      let keyed : Array[(Int32, Int32, &Source)] = []
      for i, source in self.sources {
        keyed.push((kind_rank(source.kind(), order), i, source))
      }
      keyed.sort_by(fn(a, b) {
        if a.0 != b.0 {
          b.0.compare(a.0)
        } else {
          a.1.compare(b.1)
        }
      })
      keyed.map(fn(entry) { entry.2 })
    }
    _ => self.sources
  }
}

///|
/// 给整棵树补上来源；表节点和数组节点也带上，叶子才有意义。
///
/// 已经有来源的节点保持不动：组合来源可以先给子树标好各自的 site，
/// 这里只补它们没标到的节点。
fn attach_origin(value : Value, origin : &OriginSite?) -> Value {
  match origin {
    None => value
    Some(_) => {
      let node_origin = match value.origin {
        Some(_) => value.origin
        None => origin
      }
      match value.kind {
        ValueKind::Table(table) => {
          let mapped : Map[String, Value] = Map([], capacity=table.length())
          for key, child in table {
            mapped[key] = attach_origin(child, origin)
          }
          { kind: ValueKind::Table(mapped), origin: node_origin, }
        }
        ValueKind::Array(array) =>
          {
            kind: ValueKind::Array(
              array.map(fn(child) { attach_origin(child, origin) }),
            ),
            origin: node_origin,
          }
        kind => { kind, origin: node_origin, }
      }
    }
  }
}

///|
/// 取路径上的字符串
pub fn Config::get_string(
  self : Config,
  path : String,
) -> String raise ConfigError {
  let value = self.get_value(path)
  match value.kind {
    ValueKind::Str(s) => s
    k => raise ConfigError::TypeMismatch(path, "Str", k.name())
  }
}

///|
/// 取路径上的整数（`Int64`，大整数不丢）
pub fn Config::get_int(self : Config, path : String) -> Int64 raise ConfigError {
  let value = self.get_value(path)
  match value.kind {
    ValueKind::Int(i) => i
    k => raise ConfigError::TypeMismatch(path, "Int", k.name())
  }
}

///|
/// 取路径上的布尔
pub fn Config::get_bool(self : Config, path : String) -> Bool raise ConfigError {
  let value = self.get_value(path)
  match value.kind {
    ValueKind::Bool(b) => b
    k => raise ConfigError::TypeMismatch(path, "Bool", k.name())
  }
}

///|
/// 取路径上的浮点数。
///
/// 整数按浮点加宽（`Int64` → `Double`），超出 2^53 时按浮点精度近似；
/// 需要只接受 `Float` 时用 `get_float_strict`。
pub fn Config::get_float(
  self : Config,
  path : String,
) -> Double raise ConfigError {
  let value = self.get_value(path)
  match value.kind {
    ValueKind::Float(f) => f
    ValueKind::Int(i) => i.to_double()
    k => raise ConfigError::TypeMismatch(path, "Float", k.name())
  }
}

///|
/// 取路径上的浮点数，只接受 `Float`，不把整数加宽。
pub fn Config::get_float_strict(
  self : Config,
  path : String,
) -> Double raise ConfigError {
  let value = self.get_value(path)
  match value.kind {
    ValueKind::Float(f) => f
    k => raise ConfigError::TypeMismatch(path, "Float", k.name())
  }
}

///|
/// 取路径上的字节串
pub fn Config::get_bytes(
  self : Config,
  path : String,
) -> Bytes raise ConfigError {
  let value = self.get_value(path)
  match value.kind {
    ValueKind::Bytes(b) => b
    k => raise ConfigError::TypeMismatch(path, "Bytes", k.name())
  }
}

///|
/// 当前合并树的根读取器：可选取值复用 `Getter` 的解码规则。
fn Config::root_getter(self : Config) -> Getter raise ConfigError {
  Getter::make(self.merged(), KeyPath::root())
}

///|
/// 取路径上的可选字符串：缺失或 `null` 都是 `None`，类型不符仍然报错。
pub fn Config::get_opt_string(
  self : Config,
  path : String,
) -> String? raise ConfigError {
  self.root_getter().opt_string(path)
}

///|
/// 取路径上的可选布尔：缺失或 `null` 都是 `None`，类型不符仍然报错。
pub fn Config::get_opt_bool(
  self : Config,
  path : String,
) -> Bool? raise ConfigError {
  self.root_getter().opt_bool(path)
}

///|
/// 取路径上的可选整数（`Int64`）：缺失或 `null` 都是 `None`。
pub fn Config::get_opt_int(
  self : Config,
  path : String,
) -> Int64? raise ConfigError {
  self.root_getter().opt_int(path)
}

///|
/// 取路径上的可选 32 位整数：缺失或 `null` 都是 `None`，越界仍然报错。
pub fn Config::get_opt_int32(
  self : Config,
  path : String,
) -> Int32? raise ConfigError {
  self.root_getter().opt_int32(path)
}

///|
/// 取路径上的可选无符号 64 位整数：缺失或 `null` 都是 `None`，负数仍然报错。
pub fn Config::get_opt_uint64(
  self : Config,
  path : String,
) -> UInt64? raise ConfigError {
  self.root_getter().opt_uint64(path)
}

///|
/// 取路径上的可选浮点数：缺失或 `null` 都是 `None`，整数来源按浮点加宽。
pub fn Config::get_opt_float(
  self : Config,
  path : String,
) -> Double? raise ConfigError {
  self.root_getter().opt_float(path)
}

///|
/// 取路径上的可选字节串：缺失或 `null` 都是 `None`。
pub fn Config::get_opt_bytes(
  self : Config,
  path : String,
) -> Bytes? raise ConfigError {
  self.root_getter().opt_bytes(path)
}

///|
/// 取路径上的原始值（要自己判断形状时用）
pub fn Config::get_value(
  self : Config,
  path : String,
) -> Value raise ConfigError {
  self.get_value_at(KeyPath::parse(path))
}

///|
/// 取路径上的原始值，路径已经拆好段
pub fn Config::get_value_at(
  self : Config,
  path : KeyPath,
) -> Value raise ConfigError {
  self.merged().get_at(path)
}

///|
/// 某个路径最终来自哪一层。路径不存在时给 `None`。
pub fn Config::origin_of(
  self : Config,
  path : String,
) -> Origin? raise ConfigError {
  self.origin_at(KeyPath::parse(path))
}

///|
/// 某个路径最终来自哪一层，路径已经拆好段
pub fn Config::origin_at(
  self : Config,
  path : KeyPath,
) -> Origin? raise ConfigError {
  let value = self.get_value_at(path) catch {
    ConfigError::MissingKey(_) | ConfigError::TypeMismatch(_, _, _) =>
      return None
    error => raise error
  }
  match value.origin {
    Some(site) => Some(Origin::{ site, path, })
    None => None
  }
}

///|
/// 错误涉及的键最终来自哪一层。
///
/// 键不存在（`MissingKey`）、错误没有键路径（`ParseError` / `IoError` /
/// `UnknownFormat`），或这一层没做来源追踪时给 `None`。
///
/// Example:
///
/// ```mbt check
/// test {
///   let cfg = Config::new()
///     .add(
///       MemorySource::new(
///         Value::table({ "db": Value::table({ "host": Value::str("localhost") }) }),
///       ),
///     )
///     .build()
///   let error = ConfigError::TypeMismatch("db.host", "Int", "Str")
///   let origin = @config.origin_of_error(cfg, error).unwrap()
///   assert_eq(origin.label(), "memory")
///   assert_true(
///     @config.origin_of_error(cfg, ConfigError::MissingKey("db.user")) is None,
///   )
/// }
/// ```
pub fn origin_of_error(
  cfg : Config,
  error : ConfigError,
) -> Origin? raise ConfigError {
  let path = match error {
    TypeMismatch(path, _, _) => path
    InvalidValue(path, _, _) => path
    UnknownKey(path) => path
    MergeConflict(path, _, _) => path
    MissingKey(_)
    | ParseError(_, _)
    | IoError(_)
    | UnknownFormat(_, _)
    | Interpolation(_) => return None
  }
  cfg.origin_of(path)
}

///|
/// 某个路径的值在来源原文里的位置。路径不存在、来源层没追踪、
/// 或格式给不出位置时给 `None`。
///
/// Example:
///
/// ```mbt check
/// test {
///   let cfg = Config::new()
///     .add(
///       MemorySource::new(
///         Value::table({ "db": Value::table({ "host": Value::str("localhost") }) }),
///       ),
///     )
///     .build()
///   // 内存表没有原文位置；文件和文本来源按格式给出行列
///   assert_true(cfg.position_of("db.host") is None)
/// }
/// ```
pub fn Config::position_of(
  self : Config,
  path : String,
) -> SourcePosition? raise ConfigError {
  self.position_at(KeyPath::parse(path))
}

///|
/// 某个路径的值在来源原文里的位置，路径已经拆好段
pub fn Config::position_at(
  self : Config,
  path : KeyPath,
) -> SourcePosition? raise ConfigError {
  match self.origin_at(path) {
    Some(origin) => origin.position()
    None => None
  }
}

///|
/// 错误涉及的键的值在来源原文里的位置，口径与 `origin_of_error` 一致：
/// 四类带键路径的错误去查，其余给 `None`。`ParseError` 的位置本来就在
/// 错误字段里，这里不重复给。
pub fn position_of_error(
  cfg : Config,
  error : ConfigError,
) -> SourcePosition? raise ConfigError {
  let path = match error {
    TypeMismatch(path, _, _) => path
    InvalidValue(path, _, _) => path
    UnknownKey(path) => path
    MergeConflict(path, _, _) => path
    MissingKey(_)
    | ParseError(_, _)
    | IoError(_)
    | UnknownFormat(_, _)
    | Interpolation(_) => return None
  }
  cfg.position_of(path)
}

///|
/// 所有叶子路径和它们的来源，适合做 `--print-config` 这类诊断命令。
///
/// 叶子口径和 `snapshot()` 一致，只是不返回值；来源未追踪的叶子会被跳过。
pub fn Config::origins(self : Config) -> Array[Origin] raise ConfigError {
  let result : Array[Origin] = []
  for entry in self.snapshot() {
    match entry.origin() {
      Some(origin) => result.push(origin)
      None => ()
    }
  }
  result
}
