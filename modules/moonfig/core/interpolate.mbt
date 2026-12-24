///|
/// 展开值里的 `${...}` 引用：
///
/// - `${path}` 引用合并后的另一个键，整串引用保留类型，子串拼成字符串；
/// - `${env:NAME}` 交给传入的 resolver，core 不依赖环境；
/// - 迭代解析嵌套引用，成环、未解析、无法内嵌都报 `Interpolation`。
///
/// Example:
///
/// ```mbt check
/// test {
///   let cfg = @config.Config::new()
///     .add(
///       @config.MemorySource::new(
///         @config.Value::table({
///           "host": @config.Value::str("localhost"),
///           "url": @config.Value::str("http://${host}:80"),
///         }),
///       ),
///     )
///     .build()
///   assert_eq(cfg.expand().get_string("url"), "http://localhost:80")
/// }
/// ```
pub fn Config::expand(self : Config) -> Config raise ConfigError {
  self.expand_with(fn(_name) { None })
}

///|
/// 同 `expand`，但 `${env:NAME}` 交给 `resolver` 解析；返回 `None` 表示未设置。
pub fn Config::expand_with(
  self : Config,
  resolver : (String) -> String?,
) -> Config raise ConfigError {
  let stack : Array[String] = []
  let value = expand_tree(self.value, self, resolver, stack, KeyPath::root())
  {
    sources: self.sources,
    rule: self.rule,
    strategies: self.strategies,
    value,
  }
}

///|
fn expand_tree(
  value : Value,
  cfg : Config,
  resolver : (String) -> String?,
  stack : Array[String],
  path : KeyPath,
) -> Value raise ConfigError {
  match value.kind {
    ValueKind::Table(table) => {
      let out : Map[String, Value] = Map([], capacity=0)
      for key, child in table {
        out[key] = expand_tree(child, cfg, resolver, stack, path.add(key))
      }
      Value::table(out)
    }
    ValueKind::Array(items) => {
      let out : Array[Value] = []
      for child in items {
        out.push(expand_tree(child, cfg, resolver, stack, path))
      }
      Value::array(out)
    }
    ValueKind::Str(text) => expand_string(text, cfg, resolver, stack, path)
    _ => value
  }
}

///|
fn expand_string(
  text : String,
  cfg : Config,
  resolver : (String) -> String?,
  stack : Array[String],
  path : KeyPath,
) -> Value raise ConfigError {
  if is_single_ref(text) {
    let name = text[2:text.length() - 1].to_owned()
    return resolve_ref(name, cfg, resolver, stack, path)
  }
  let out = StringBuilder()
  let len = text.length()
  let mut i = 0
  while i < len {
    let ch = text.get_char(i).unwrap()
    if ch == '$' && i + 1 < len && text.get_char(i + 1).unwrap() == '{' {
      let mut j = i + 2
      while j < len && text.get_char(j).unwrap() != '}' {
        j = j + 1
      }
      if j >= len {
        raise ConfigError::Interpolation(
          "unterminated reference in '\{path.to_string()}'",
        )
      }
      let name = text[i + 2:j].to_owned()
      let resolved = resolve_ref(name, cfg, resolver, stack, path)
      for c in scalar_text(resolved, name) {
        out.write_char(c)
      }
      i = j + 1
    } else {
      out.write_char(ch)
      i = i + 1
    }
  }
  Value::str(out.to_string())
}

///|
fn is_single_ref(text : String) -> Bool {
  let len = text.length()
  if len < 3 || !text.has_prefix("${") || text.get_char(len - 1).unwrap() != '}' {
    return false
  }
  match text.find("}") {
    Some(index) => index == len - 1
    None => false
  }
}

///|
fn resolve_ref(
  name : String,
  cfg : Config,
  resolver : (String) -> String?,
  stack : Array[String],
  path : KeyPath,
) -> Value raise ConfigError {
  if name.has_prefix("env:") {
    let rest = name[4:].to_owned()
    let (key, fallback) = match rest.find(":-") {
      Some(index) =>
        (rest[0:index].to_owned(), Some(rest[index + 2:].to_owned()))
      None => (rest, None)
    }
    match resolver(key) {
      Some(value) => Value::str(value)
      None =>
        match fallback {
          Some(default) => Value::str(default)
          None =>
            raise ConfigError::Interpolation(
              "environment variable '\{key}' is not set (referenced in '\{path.to_string()}')",
            )
        }
    }
  } else {
    if stack.contains(name) {
      raise ConfigError::Interpolation("interpolation cycle at '\{name}'")
    }
    let found = Some(cfg.get_value(name)) catch { _ => None }
    match found {
      None =>
        raise ConfigError::Interpolation(
          "unresolved reference '\{name}' in '\{path.to_string()}'",
        )
      Some(value) => {
        stack.push(name)
        let expanded = expand_tree(
          value,
          cfg,
          resolver,
          stack,
          KeyPath::parse(name),
        )
        let _ = stack.pop()
        expanded
      }
    }
  }
}

///|
fn scalar_text(value : Value, name : String) -> String raise ConfigError {
  match value.kind {
    ValueKind::Str(text) => text
    ValueKind::Int(number) => number.to_string()
    ValueKind::Float(number) => number.to_string()
    ValueKind::Bool(flag) => if flag { "true" } else { "false" }
    ValueKind::Null => "null"
    kind =>
      raise ConfigError::Interpolation(
        "cannot embed \{kind.name()} from '\{name}' in a string",
      )
  }
}
