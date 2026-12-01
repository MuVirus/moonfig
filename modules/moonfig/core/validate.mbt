///|
/// 一条校验规则：查哪个路径、怎么判断、失败报什么、按错误还是警告处置。
///
/// 规则只读合并后的结果，不改值；失败不自动回退，回退策略留给调用方。
/// `path` 是规则关心的位置；`check` 拿到的也是这个路径，组合规则（比如
/// `allowed_keys`）可以在它下面再拼一段。级别默认 `Error`，用
/// `with_severity` 调整。
pub struct Rule {
  priv path : KeyPath
  priv check : (KeyPath, Value) -> ConfigError?
  priv severity : Severity
  priv skip_missing : Bool
}

///|
/// 从已经拆好的路径构造规则，给内置规则和 `custom` 共用
fn rule_at(path : KeyPath, check : (KeyPath, Value) -> ConfigError?) -> Rule {
  { path, check, severity: Severity::Error, skip_missing: false, }
}

///|
/// 规格派生的规则用：路径不存在时安静跳过，必填性归提取时的 `get_*` 管
fn rule_derived(
  path : KeyPath,
  check : (KeyPath, Value) -> ConfigError?,
) -> Rule {
  { path, check, severity: Severity::Error, skip_missing: true, }
}

///|
/// 换一条规则的处置级别，判定本身不变。
///
/// 降为 `Warning` 后，`validate` / `validate_all` 不再把它当失败，热重载
/// 也不受阻，只有 `diagnose` 还能看到。
pub fn Rule::with_severity(self : Rule, severity : Severity) -> Rule {
  {
    path: self.path,
    check: self.check,
    severity,
    skip_missing: self.skip_missing,
  }
}

///|
/// 自定义规则：返回 `None` 表示通过，`Some(实际值)` 表示失败。
///
/// `实际值` 会进错误消息，密码这类字段别原样返回，只写长度或类型。
pub fn Rule::custom(
  path : String,
  expected : String,
  check : (Value) -> String?,
) -> Rule {
  rule_at(KeyPath::parse(path), fn(found_path, value) {
    match check(value) {
      Some(actual) =>
        Some(
          ConfigError::InvalidValue(found_path.to_string(), expected, actual),
        )
      None => None
    }
  })
}

///|
/// 整数范围，两端都包含
pub fn Rule::int_range(path : String, min : Int64, max : Int64) -> Rule {
  let expected = "\{min}..\{max}"
  rule_at(KeyPath::parse(path), fn(found_path, value) {
    match value.kind {
      ValueKind::Int(number) =>
        if number < min || number > max {
          Some(
            ConfigError::InvalidValue(
              found_path.to_string(),
              expected,
              number.to_string(),
            ),
          )
        } else {
          None
        }
      kind =>
        Some(
          ConfigError::InvalidValue(
            found_path.to_string(),
            expected,
            kind.name(),
          ),
        )
    }
  })
}

///|
/// 字符串长度，两端都包含
pub fn Rule::string_len(path : String, min : Int32, max : Int32) -> Rule {
  let expected = "\{min}..\{max} characters"
  rule_at(KeyPath::parse(path), fn(found_path, value) {
    match value.kind {
      ValueKind::Str(text) => {
        let length = text.length()
        if length < min || length > max {
          Some(
            ConfigError::InvalidValue(
              found_path.to_string(),
              expected,
              "\{length} characters",
            ),
          )
        } else {
          None
        }
      }
      kind =>
        Some(
          ConfigError::InvalidValue(
            found_path.to_string(),
            expected,
            kind.name(),
          ),
        )
    }
  })
}

///|
/// 只接受列表里的字符串
pub fn Rule::one_of(path : String, allowed : Array[String]) -> Rule {
  let expected = allowed.join(" / ")
  rule_at(KeyPath::parse(path), fn(found_path, value) {
    match value.kind {
      ValueKind::Str(text) =>
        if allowed.contains(text) {
          None
        } else {
          Some(
            ConfigError::InvalidValue(found_path.to_string(), expected, text),
          )
        }
      kind =>
        Some(
          ConfigError::InvalidValue(
            found_path.to_string(),
            expected,
            kind.name(),
          ),
        )
    }
  })
}

///|
/// 这一层只允许出现列表里的键；多出来的键报 `UnknownKey`，路径指到具体的键。
///
/// `derive(FromJson)` 会忽略结构体里没有的字段，所以未知键只能这样按路径查，
/// 不写这条规则就不查。
pub fn Rule::allowed_keys(path : String, allowed : Array[String]) -> Rule {
  rule_at(KeyPath::parse(path), fn(found_path, value) {
    match value.kind {
      ValueKind::Table(table) => {
        for key, _ in table {
          if !allowed.contains(key) {
            return Some(
              ConfigError::UnknownKey(found_path.add(key).to_string()),
            )
          }
        }
        None
      }
      kind =>
        Some(
          ConfigError::TypeMismatch(
            found_path.to_string(),
            "Table",
            kind.name(),
          ),
        )
    }
  })
}

///|
/// 检查一个整数是否落在范围内，给 `Validate` 实现用
pub fn check_int_range(
  path : KeyPath,
  value : Int64,
  min : Int64,
  max : Int64,
) -> Unit raise ConfigError {
  if value < min || value > max {
    raise ConfigError::InvalidValue(
      path.to_string(),
      "\{min}..\{max}",
      value.to_string(),
    )
  }
}

///|
/// 检查字符串长度，给 `Validate` 实现用
pub fn check_string_len(
  path : KeyPath,
  value : String,
  min : Int32,
  max : Int32,
) -> Unit raise ConfigError {
  let length = value.length()
  if length < min || length > max {
    raise ConfigError::InvalidValue(
      path.to_string(),
      "\{min}..\{max} characters",
      "\{length} characters",
    )
  }
}

///|
/// 结构体自己的约束：提取后立刻跑，`prefix` 是提取时的起始路径。
///
/// 字段改了，约束跟着改，不用在别处再维护一份路径字符串。
pub(open) trait Validate {
  fn validate(Self, KeyPath) -> Unit raise ConfigError
}

///|
/// 按键校验：遇到第一个错误就停；警告级失败不算错误，直接跳过
pub fn Config::validate(
  self : Config,
  rules : Array[Rule],
) -> Unit raise ConfigError {
  let value = self.merged()
  for rule in rules {
    match check_rule(value, rule) {
      Some(error) =>
        match rule.severity {
          Severity::Error => raise error
          Severity::Warning => ()
        }
      None => ()
    }
  }
}

///|
/// 按键校验：一次列出全部错误，顺序和规则表一致。
///
/// 警告级失败不在此列；错误和警告都要看，用 `diagnose`。
pub fn Config::validate_all(
  self : Config,
  rules : Array[Rule],
) -> Array[ConfigError] raise ConfigError {
  let value = self.merged()
  let errors : Array[ConfigError] = []
  for rule in rules {
    match check_rule(value, rule) {
      Some(error) =>
        match rule.severity {
          Severity::Error => errors.push(error)
          Severity::Warning => ()
        }
      None => ()
    }
  }
  errors
}

///|
/// 按键诊断：一次列出全部失败，错误和警告都带级别，顺序和规则表一致。
///
/// 校验是否失败由调用方按 `Diagnostic::severity` 定夺：比如错误进退出码、
/// 警告只打印。只看错误时用 `validate` / `validate_all`。
///
/// Example:
///
/// ```mbt check
/// test {
///   let cfg = @config.Config::new()
///     .add(
///       @config.MemorySource::new(
///         @config.Value::table({
///           "db": @config.Value::table({
///             "port": @config.Value::int(5432L),
///             "extra": @config.Value::bool(true),
///           }),
///         }),
///       ),
///     )
///     .build()
///   // 未知键降为警告：校验不再拦，诊断里还能看到
///   let report = cfg.diagnose([
///     @config.Rule::allowed_keys("db", ["port"]).with_severity(
///       @config.Severity::Warning,
///     ),
///   ])
///   assert_eq(report.length(), 1)
///   assert_eq(report[0].severity(), @config.Severity::Warning)
///   assert_eq(report[0].error().to_string(), "key 'db.extra' is not allowed")
/// }
/// ```
pub fn Config::diagnose(
  self : Config,
  rules : Array[Rule],
) -> Array[Diagnostic] raise ConfigError {
  let value = self.merged()
  let found : Array[Diagnostic] = []
  for rule in rules {
    match check_rule(value, rule) {
      Some(error) => found.push({ severity: rule.severity, error, })
      None => ()
    }
  }
  found
}

///|
/// 取路径、跑检查；路径本身不存在时，手写规则报 `MissingKey`，规格派生的
/// 规则（`skip_missing`）安静跳过——必填性归提取时的 `get_*` 管
fn check_rule(value : Value, rule : Rule) -> ConfigError? {
  let outcome : Result[Value, ConfigError] = Ok(value.get_at(rule.path)) catch {
    error => Err(error)
  }
  match outcome {
    Ok(found) => (rule.check)(rule.path, found)
    Err(error) =>
      if rule.skip_missing && error is ConfigError::MissingKey(_) {
        None
      } else {
        Some(error)
      }
  }
}
