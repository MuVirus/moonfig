///|
/// 一条规则失败的处置级别。
///
/// `Error` 让 `validate` / `validate_all` 失败;`Warning` 只出现在
/// `diagnose` 的清单里,校验和热重载都不受阻。两种级别跑同一条检查、
/// 报同一种 `ConfigError`,消息一字不差,差别只在处置。
#derive(Eq, @debug.Debug)
pub(all) enum Severity {
  Error
  Warning
}

///|
/// 一条诊断:规则在哪一级别下报了什么。
///
/// `error` 就是 `validate` 会抛出的那个 `ConfigError`,消息一字不差;
/// 校验是否失败由调用方按 `severity` 定夺。由 `Config::diagnose` 按
/// 规则顺序产出。
#derive(Eq, @debug.Debug)
pub struct Diagnostic {
  priv severity : Severity
  priv error : ConfigError
}

///|
/// 这条诊断按错误还是警告处置
pub fn Diagnostic::severity(self : Diagnostic) -> Severity {
  self.severity
}

///|
/// 诊断背后原本要报的错误
pub fn Diagnostic::error(self : Diagnostic) -> ConfigError {
  self.error
}
