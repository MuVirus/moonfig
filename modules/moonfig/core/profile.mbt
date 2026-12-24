///|
/// 选一个 profile：把 `profiles.<name>` 这棵表按默认合并规则盖在根上，然后
/// 删掉 `profiles`。基础层没有 profiles 节、或该 profile 不是表时抛错。
///
/// 「include / 组合」已经由分层实现：多个来源各自 `collect` 后按顺序合并，
/// 需要从别的文件组装就给 `Config::add` 再加一个来源。
///
/// Example:
///
/// ```mbt check
/// test {
///   let cfg = @config.Config::new()
///     .add(
///       @config.MemorySource::new(
///         @config.Value::table({
///           "db": @config.Value::table({ "host": @config.Value::str("localhost") }),
///           "profiles": @config.Value::table({
///             "prod": @config.Value::table({
///               "db": @config.Value::table({ "host": @config.Value::str("prod") }),
///             }),
///           }),
///         }),
///       ),
///     )
///     .build()
///   assert_eq(cfg.with_profile("prod").get_string("db.host"), "prod")
/// }
/// ```
pub fn Config::with_profile(
  self : Config,
  name : String,
) -> Config raise ConfigError {
  let root_value = self.merged()
  let root = match root_value.kind {
    ValueKind::Table(table) => table
    kind => raise ConfigError::TypeMismatch("profiles", "Table", kind.name())
  }
  let profile = root_value.get_path("profiles.\{name}")
  let overlay = match profile.kind {
    ValueKind::Table(table) => table
    kind =>
      raise ConfigError::TypeMismatch("profiles.\{name}", "Table", kind.name())
  }
  let base : Map[String, Value] = Map([], capacity=0)
  for key, child in root {
    if key != "profiles" {
      base[key] = child
    }
  }
  let merged = Value::table(overlay_map(base, overlay))
  { sources: [], rule: self.rule, strategies: self.strategies, value: merged, }
}

///|
/// 把 `over` 盖到 `base` 上：两边都是表就逐键递归，否则 `over` 覆盖；
/// 数组整体替换。profile 只做覆盖，不套用 `MergeStrategy`。
fn overlay_map(
  base : Map[String, Value],
  over : Map[String, Value],
) -> Map[String, Value] {
  let out : Map[String, Value] = Map([], capacity=0)
  for key, value in base {
    out[key] = value
  }
  for key, value in over {
    match out.get(key) {
      Some(existing) =>
        match (existing.kind, value.kind) {
          (ValueKind::Table(left), ValueKind::Table(right)) =>
            out[key] = Value::table(overlay_map(left, right))
          _ => out[key] = value
        }
      None => out[key] = value
    }
  }
  out
}
