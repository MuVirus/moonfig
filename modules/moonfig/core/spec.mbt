///|
/// 规格里一个选项的期望类型。数组带元素类型；表不是选项，只作为路径的
/// 中间层出现。
///
/// 类型一一对应，不做隐式转换，只有一处放宽：`Float` 接受整数值，与
/// `get_float` 的行为一致。
#derive(Eq, @debug.Debug)
pub(all) enum OptionKind {
  Bool
  Int
  Float
  Str
  Bytes
  Array(OptionKind)
}

///|
/// 类型名，与 `ValueKind::name` 同一词汇，错误消息用它
pub fn OptionKind::name(self : OptionKind) -> String {
  match self {
    OptionKind::Bool => "Bool"
    OptionKind::Int => "Int"
    OptionKind::Float => "Float"
    OptionKind::Str => "Str"
    OptionKind::Bytes => "Bytes"
    OptionKind::Array(_) => "Array"
  }
}

///|
/// 文档用的类型名：数组展开成 `array of ...`，供 `Spec::to_markdown` 用
fn OptionKind::label(self : OptionKind) -> String {
  match self {
    OptionKind::Array(elem) => "array of \{elem.label()}"
    other => other.name()
  }
}

///|
/// 取值域约束：判定和消息与对应的 `Rule` 构造器一字不差。
///
/// 约束落在选项本身的值上；数组元素级别的约束不在规格里表达。`Custom`
/// 与 `Rule::custom` 相同：`expected` 进错误消息，`check` 返回
/// `Some(实际值)` 表示失败——密码这类字段别原样返回实际值。
pub(all) enum Constraint {
  IntRange(Int64, Int64)
  StrLen(Int32, Int32)
  OneOf(Array[String])
  Custom(String, (Value) -> String?)
}

///|
/// 一个选项的规格：键路径、期望类型、默认值、取值域、帮助文本。
///
/// 字段公开；常用写法是按类型的入口起头，再用 `with_*` 补默认值、取值域
/// 和帮助文本：
///
/// ```mbt check
/// test {
///   let port = @config.OptionSpec::int("db.port")
///     .with_int_range(1L, 65535L)
///     .with_default(@config.Value::int(5432L))
///     .with_help("listen port")
///   assert_eq(port.path, "db.port")
/// }
/// ```
pub(all) struct OptionSpec {
  path : String
  kind : OptionKind
  default : Value?
  constraint : Constraint?
  help : String?
  short : String?
}

///|
/// 布尔选项
pub fn OptionSpec::bool(path : String) -> OptionSpec {
  {
    path,
    kind: OptionKind::Bool,
    default: None,
    constraint: None,
    help: None,
    short: None,
  }
}

///|
/// 整数选项，读取用 `get_int` 一族
pub fn OptionSpec::int(path : String) -> OptionSpec {
  {
    path,
    kind: OptionKind::Int,
    default: None,
    constraint: None,
    help: None,
    short: None,
  }
}

///|
/// 浮点选项；整数值也算通过，与 `get_float` 的放宽一致
pub fn OptionSpec::float(path : String) -> OptionSpec {
  {
    path,
    kind: OptionKind::Float,
    default: None,
    constraint: None,
    help: None,
    short: None,
  }
}

///|
/// 字符串选项
pub fn OptionSpec::str(path : String) -> OptionSpec {
  {
    path,
    kind: OptionKind::Str,
    default: None,
    constraint: None,
    help: None,
    short: None,
  }
}

///|
/// 字节串选项
pub fn OptionSpec::bytes(path : String) -> OptionSpec {
  {
    path,
    kind: OptionKind::Bytes,
    default: None,
    constraint: None,
    help: None,
    short: None,
  }
}

///|
/// 数组选项，元素类型由 `elem` 约定；元素里不再套数组以外的形状
pub fn OptionSpec::array(path : String, elem : OptionKind) -> OptionSpec {
  {
    path,
    kind: OptionKind::Array(elem),
    default: None,
    constraint: None,
    help: None,
    short: None,
  }
}

///|
/// 挂默认值，供 `Spec::defaults` 收进默认值树
pub fn OptionSpec::with_default(
  self : OptionSpec,
  default : Value,
) -> OptionSpec {
  {
    path: self.path,
    kind: self.kind,
    default: Some(default),
    constraint: self.constraint,
    help: self.help,
    short: self.short,
  }
}

///|
/// 挂帮助文本，供 `Spec::to_markdown` 渲染
pub fn OptionSpec::with_help(self : OptionSpec, help : String) -> OptionSpec {
  {
    path: self.path,
    kind: self.kind,
    default: self.default,
    constraint: self.constraint,
    help: Some(help),
    short: self.short,
  }
}

///|
/// 挂取值域约束；判定与消息和对应的 `Rule` 构造器一字不差
pub fn OptionSpec::with_constraint(
  self : OptionSpec,
  constraint : Constraint,
) -> OptionSpec {
  {
    path: self.path,
    kind: self.kind,
    default: self.default,
    constraint: Some(constraint),
    help: self.help,
    short: self.short,
  }
}

///|
/// 挂一个短选项（不带 `-`），`CliSource::from_spec` 会据此登记短选项
pub fn OptionSpec::with_short(self : OptionSpec, short : String) -> OptionSpec {
  {
    path: self.path,
    kind: self.kind,
    default: self.default,
    constraint: self.constraint,
    help: self.help,
    short: Some(short),
  }
}

///|
/// 取值域收进一个整数区间，两端都包含；等价于
/// `with_constraint(Constraint::IntRange(min, max))`
pub fn OptionSpec::with_int_range(
  self : OptionSpec,
  min : Int64,
  max : Int64,
) -> OptionSpec {
  self.with_constraint(Constraint::IntRange(min, max))
}

///|
/// 取值域收进一个长度区间，两端都包含；等价于
/// `with_constraint(Constraint::StrLen(min, max))`
pub fn OptionSpec::with_str_len(
  self : OptionSpec,
  min : Int32,
  max : Int32,
) -> OptionSpec {
  self.with_constraint(Constraint::StrLen(min, max))
}

///|
/// 取值域收进一组字符串；等价于 `with_constraint(Constraint::OneOf(allowed))`
pub fn OptionSpec::with_one_of(
  self : OptionSpec,
  allowed : Array[String],
) -> OptionSpec {
  self.with_constraint(Constraint::OneOf(allowed))
}

///|
/// 挂自定义取值域；等价于 `with_constraint(Constraint::Custom(expected, check))`
pub fn OptionSpec::with_check(
  self : OptionSpec,
  expected : String,
  check : (Value) -> String?,
) -> OptionSpec {
  self.with_constraint(Constraint::Custom(expected, check))
}

///|
/// 一张选项规格表：校验、未知键、默认值和文档都从它派生，是配置键的
/// 单一事实来源。
///
/// 同一路径写两次时，后一个生效，顺序按首次出现排。规格只描述「有哪些
/// 键、什么形状、什么取值域」；必填性不在规格里表达，缺失的键由提取时
/// 的 `get_*` 报 `MissingKey`。设计取舍见 docs/design/spec.md。
pub struct Spec {
  priv options : Array[OptionSpec]
}

///|
/// 从规格表构造；重复路径后一个生效
pub fn Spec::new(options : Array[OptionSpec]) -> Spec {
  let ordered : Array[OptionSpec] = []
  let index : Map[String, Int32] = Map([], capacity=0)
  for option in options {
    match index.get(option.path) {
      Some(at) => ordered[at] = option
      None => {
        index[option.path] = ordered.length()
        ordered.push(option)
      }
    }
  }
  { options: ordered, }
}

///|
/// 全部选项，顺序与构造一致（重复路径按首次出现的位置）。
///
/// 要别的文档版式（比如 CLI 帮助），拿这份数据自己拼。
pub fn Spec::options(self : Spec) -> Array[OptionSpec] {
  self.options.copy()
}

///|
/// 从规格派生校验规则，每条选项一个：先查类型，再查取值域，级别都是
/// `Error`。路径不存在或值为 `null` 时安静跳过——必填性归提取管。
///
/// 若配置里挂了 `defaults` 层，默认值也会被这些规则检查，坏默认值在
/// 这里暴露。
pub fn Spec::rules(self : Spec) -> Array[Rule] {
  self.options.map(option_rule)
}

///|
/// 一站式诊断：类型与取值域的错误，加上未知键的警告，按规则顺序排。
///
/// 等价于 `cfg.diagnose(spec.rules() ++ spec.unknown_keys(Severity::Warning))`；
/// 要把未知键当错误拦下来，用
/// `cfg.validate(spec.rules() ++ spec.unknown_keys(Severity::Error))`。
///
/// Example:
///
/// ```mbt check
/// test {
///   let spec = @config.Spec::new([
///     @config.OptionSpec::int("db.port").with_int_range(1L, 65535L),
///   ])
///   let cfg = @config.Config::new()
///     .add(
///       @config.MemorySource::new(
///         @config.Value::table({
///           "db": @config.Value::table({
///             "port": @config.Value::int(70000L),
///             "extra": @config.Value::bool(true),
///           }),
///         }),
///       ),
///     )
///     .build()
///   let report = spec.diagnose(cfg)
///   assert_eq(report.length(), 2)
///   assert_eq(report[0].severity(), @config.Severity::Error)
///   assert_eq(
///     report[0].error().to_string(),
///     "invalid value for key 'db.port': expected 1..65535, got 70000",
///   )
///   assert_eq(report[1].severity(), @config.Severity::Warning)
///   assert_eq(report[1].error().to_string(), "key 'db.extra' is not allowed")
/// }
/// ```
pub fn Spec::diagnose(
  self : Spec,
  cfg : Config,
) -> Array[Diagnostic] raise ConfigError {
  let all = self.rules()
  for rule in self.unknown_keys(Severity::Warning) {
    all.push(rule)
  }
  cfg.diagnose(all)
}

///|
/// 有默认值的选项拼成一棵默认值树，给 `MemorySource` 用，作最低优先级
/// 的来源——后面的来源只补空缺，不覆盖。
///
/// Example:
///
/// ```mbt check
/// test {
///   let spec = @config.Spec::new([
///     @config.OptionSpec::int("db.port").with_default(@config.Value::int(5432L)),
///     @config.OptionSpec::bool("debug").with_default(@config.Value::bool(false)),
///   ])
///   let cfg = @config.Config::new()
///     .add(@config.MemorySource::new(spec.defaults()))
///     .build()
///   assert_eq(cfg.get_int("db.port"), 5432L)
///   assert_false(cfg.get_bool("debug"))
/// }
/// ```
pub fn Spec::defaults(self : Spec) -> Value {
  let root : Map[String, Value] = Map([], capacity=0)
  for option in self.options {
    match option.default {
      Some(value) => insert_default(root, KeyPath::parse(option.path), value)
      None => ()
    }
  }
  Value::table(root)
}

///|
/// 一条选项的派生规则：类型不对报 `TypeMismatch`，取值越界报与对应
/// `Rule` 一致的 `InvalidValue`；数组元素带下标路径（`tags.0`）
fn option_rule(option : OptionSpec) -> Rule {
  rule_derived(KeyPath::parse(option.path), fn(found_path, value) {
    match value.kind {
      ValueKind::Null => None
      _ =>
        match check_kind(found_path, value, option.kind) {
          Some(error) => Some(error)
          None => check_constraint(found_path, value, option.constraint)
        }
    }
  })
}

///|
/// 期望类型与实际值比对；数组逐元素查，元素路径带下标
fn check_kind(
  path : KeyPath,
  value : Value,
  expected : OptionKind,
) -> ConfigError? {
  match (value.kind, expected) {
    (ValueKind::Array(items), OptionKind::Array(elem)) => {
      for i, item in items {
        match check_kind(path.add("\{i}"), item, elem) {
          Some(error) => return Some(error)
          None => ()
        }
      }
      None
    }
    (kind, wanted) =>
      if kind_matches(kind, wanted) {
        None
      } else {
        Some(
          ConfigError::TypeMismatch(
            path.to_string(),
            wanted.name(),
            kind.name(),
          ),
        )
      }
  }
}

///|
/// 类型比对；`Int` 满足 `Float`，与 `get_float` 的放宽一致。
///
/// 数组不在这里判：`check_kind` 先把数组拆成元素，逐元素比，轮不到这一层。
fn kind_matches(kind : ValueKind, wanted : OptionKind) -> Bool {
  match (kind, wanted) {
    (ValueKind::Bool(_), OptionKind::Bool) => true
    (ValueKind::Int(_), OptionKind::Int) => true
    (ValueKind::Int(_), OptionKind::Float) => true
    (ValueKind::Float(_), OptionKind::Float) => true
    (ValueKind::Str(_), OptionKind::Str) => true
    (ValueKind::Bytes(_), OptionKind::Bytes) => true
    _ => false
  }
}

///|
/// 取值域检查，借对应 `Rule` 构造器的判定，消息一字不差
fn check_constraint(
  path : KeyPath,
  value : Value,
  constraint : Constraint?,
) -> ConfigError? {
  let rule = match constraint {
    None => return None
    Some(Constraint::IntRange(min, max)) =>
      Rule::int_range(path.to_string(), min, max)
    Some(Constraint::StrLen(min, max)) =>
      Rule::string_len(path.to_string(), min, max)
    Some(Constraint::OneOf(allowed)) => Rule::one_of(path.to_string(), allowed)
    Some(Constraint::Custom(expected, check)) =>
      Rule::custom(path.to_string(), expected, check)
  }
  (rule.check)(path, value)
}

///|
/// 从规格派生未知键规则：规格路径的每个父层一条，允许集是该层下出现过
/// 的下一级键名，根层自动含中间表名。父层不存在或值为 `null` 时安静
/// 跳过，所以可选的整节不报 `MissingKey`。
///
/// 级别由调用方定：`Warning` 让多余键只进诊断清单，`Error` 让 `validate`
/// 直接拦。
pub fn Spec::unknown_keys(self : Spec, severity : Severity) -> Array[Rule] {
  levels_of(self.options).map(fn(level) {
    rule_derived(level.path, fn(found_path, value) {
      match value.kind {
        ValueKind::Table(table) => {
          for key, _ in table {
            if !level.children.contains(key) {
              return Some(
                ConfigError::UnknownKey(found_path.add(key).to_string()),
              )
            }
          }
          None
        }
        ValueKind::Null => None
        kind =>
          Some(
            ConfigError::TypeMismatch(
              found_path.to_string(),
              "Table",
              kind.name(),
            ),
          )
      }
    }).with_severity(severity)
  })
}

///|
/// 规格路径的父层清单：每个父层和它下面出现过的下一级键名，按首次出现
/// 排序。根层路径是 `KeyPath::root()`。
priv struct Level {
  path : KeyPath
  children : Array[String]
}

///|
fn levels_of(options : Array[OptionSpec]) -> Array[Level] {
  let levels : Array[Level] = []
  for option in options {
    let segments = KeyPath::parse(option.path).segments()
    let mut parent = KeyPath::root()
    for i in 0..<segments.length() {
      let level = find_level(levels, parent)
      let child = segments[i]
      if !level.children.contains(child) {
        level.children.push(child)
      }
      parent = parent.add(child)
    }
  }
  levels
}

///|
/// 找到（或建出）这一层的允许集
fn find_level(levels : Array[Level], path : KeyPath) -> Level {
  let key = path.to_string()
  for level in levels {
    if level.path.to_string() == key {
      return level
    }
  }
  let level = { path, children: [], }
  levels.push(level)
  level
}

///|
/// 把一个默认值按路径挂进表里；中途遇到非表就换新表，后一个生效
fn insert_default(
  table : Map[String, Value],
  path : KeyPath,
  value : Value,
) -> Unit {
  let segments = path.segments()
  if segments.is_empty() {
    return
  }
  let mut current = table
  for i in 0..<(segments.length() - 1) {
    let inner : Map[String, Value] = match current.get(segments[i]) {
      Some(v) =>
        match v.kind {
          ValueKind::Table(inner) => inner
          _ => Map([], capacity=0)
        }
      None => Map([], capacity=0)
    }
    current[segments[i]] = Value::table(inner)
    current = inner
  }
  current[segments[segments.length() - 1]] = value
}

///|
/// 渲染成 Markdown 表：键、类型、默认值、说明，顺序与规格一致。
/// 单元格里的 `|` 会转义；没有默认值或说明时空着。
///
/// 要别的版式（比如 CLI 帮助），用 `Spec::options` 自己拼。
///
/// Example:
///
/// ```mbt check
/// test {
///   let spec = @config.Spec::new([
///     @config.OptionSpec::int("db.port").with_help("listen port"),
///   ])
///   assert_eq(
///     spec.to_markdown(),
///     "| Key | Type | Default | Description |\n| --- | --- | --- | --- |\n| db.port | Int |  | listen port |\n",
///   )
/// }
/// ```
pub fn Spec::to_markdown(self : Spec) -> String {
  let rows : Array[String] = [
    "| Key | Type | Default | Description |", "| --- | --- | --- | --- |",
  ]
  for option in self.options {
    let default = match option.default {
      Some(value) => "`\{escape_cell(literal(value))}`"
      None => ""
    }
    let help = match option.help {
      Some(text) => escape_cell(text)
      None => ""
    }
    rows.push(
      "| \{escape_cell(option.path)} | \{option.kind.label()} | \{default} | \{help} |",
    )
  }
  "\{rows.join("\n")}\n"
}

///|
/// CLI 帮助：每个选项一行 `--path <type>`，附默认值与说明。给脚本里自动
/// 生成的 `--help` 用；要别的版式用 `Spec::options` 自己拼。
///
/// ```mbt check
/// test {
///   let spec = @config.Spec::new([
///     @config.OptionSpec::int("db.port")
///     .with_default(@config.Value::int(5432L))
///     .with_help("listen port"),
///   ])
///   assert_eq(
///     spec.to_cli_help(),
///     "  --db.port <Int> (default 5432)  listen port\n",
///   )
/// }
/// ```
pub fn Spec::to_cli_help(self : Spec) -> String {
  let rows : Array[String] = []
  for option in self.options {
    let default = match option.default {
      Some(value) => " (default \{literal(value)})"
      None => ""
    }
    let help = match option.help {
      Some(text) => "  \{text}"
      None => ""
    }
    let head = match option.short {
      Some(short) => "-\{short}, "
      None => ""
    }
    rows.push(
      "  \{head}--\{option.path} <\{option.kind.label()}>\{default}\{help}",
    )
  }
  "\{rows.join("\n")}\n"
}

///|
/// 环境变量帮助：每个选项一行 `PREFIX_path`（点号换下划线，保留大小写），
/// 附说明。给脚本打印“可用环境变量”用。
///
/// ```mbt check
/// test {
///   let spec = @config.Spec::new([
///     @config.OptionSpec::int("db.port").with_help("listen port"),
///   ])
///   assert_eq(spec.to_env_help("APP"), "  APP_db_port  listen port\n")
/// }
/// ```
pub fn Spec::to_env_help(self : Spec, prefix : String) -> String {
  let rows : Array[String] = []
  for option in self.options {
    let name = env_name(prefix, option.path)
    let help = match option.help {
      Some(text) => "  \{text}"
      None => ""
    }
    rows.push("  \{name}\{help}")
  }
  "\{rows.join("\n")}\n"
}

///|
fn env_name(prefix : String, path : String) -> String {
  let body = StringBuilder()
  for ch in path {
    if ch == '.' {
      body.write_char('_')
    } else {
      body.write_char(ch)
    }
  }
  if prefix == "" {
    body.to_string()
  } else {
    "\{prefix}_\{body.to_string()}"
  }
}

///|
/// 默认值的字面量形态：标量直写，字符串带引号，数组带方括号
fn literal(value : Value) -> String {
  match value.kind {
    ValueKind::Bool(flag) => if flag { "true" } else { "false" }
    ValueKind::Int(number) => number.to_string()
    ValueKind::Float(number) => number.to_string()
    ValueKind::Str(text) => "\"\{escape_quotes(text)}\""
    ValueKind::Bytes(_) => "bytes"
    ValueKind::Array(items) => "[\{items.map(literal).join(", ")}]"
    ValueKind::Null => "null"
    ValueKind::Table(_) => "table"
  }
}

///|
/// 字符串字面量里的引号与反斜杠转义
fn escape_quotes(text : String) -> String {
  let out = StringBuilder()
  for ch in text {
    if ch == '"' || ch == '\\' {
      out.write_char('\\')
    }
    out.write_char(ch)
  }
  out.to_string()
}

///|
/// Markdown 表格单元格转义：竖线会截断单元格
fn escape_cell(text : String) -> String {
  let out = StringBuilder()
  for ch in text {
    if ch == '|' {
      out.write_char('\\')
    }
    out.write_char(ch)
  }
  out.to_string()
}
