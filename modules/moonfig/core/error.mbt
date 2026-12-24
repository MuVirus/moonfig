///|
/// 解析错误发生的位置。
///
/// 行号从 1 起；列号从 1 起，解析器是行粒度（INI、`.env`）时是 `None`；
/// 字节偏移从 0 起，留给二进制格式。位置只来自格式的解析器本身——
/// 解析之后才发现的错误（整数超范围、字面量推断失败）没有 span，是 `None`。
#derive(Eq, @debug.Debug)
pub(all) enum SourcePosition {
  Text(Int32, Int32?) // 行号，列号
  Bytes(Int32) // 字节偏移
}

///|
/// 库的错误类型。
///
/// 唯一的体验标准：用户看到错误，能立刻知道**哪个键、期望什么、实际什么**。
#derive(Eq, @debug.Debug)
pub(all) suberror ConfigError {
  MissingKey(String) // 路径没被任何来源提供
  TypeMismatch(String, String, String) // 路径、期望、实际
  ParseError(String, SourcePosition?) // 文本解析失败、原因、发生位置
  IoError(String) // 读取外部数据失败（文件、环境变量……）
  MergeConflict(String, String, String) // 类型冲突：路径、两侧类型
  InvalidValue(String, String, String) // 校验失败：路径、期望约束、实际
  UnknownKey(String) // 校验时发现不在允许列表里的键
  UnknownFormat(String, Array[String]) // 无法判断格式：名称、支持的后缀
  Interpolation(String) // 插值失败：无法解析、成环或无法内嵌
}

///|
/// 报错时给人看的消息：哪个键、期望什么、实际什么。
pub impl Show for ConfigError with fn output(self, logger) {
  match self {
    MissingKey(path) => logger <+ "missing key '\{path}': no source provides it"
    TypeMismatch(path, expected, actual) =>
      logger <+ "key '\{path}': expected \{expected}, got \{actual}"
    ParseError(message, position) =>
      match position {
        Some(Text(line, Some(column))) =>
          logger <+ "parse error at line \{line}, column \{column}: \{message}"
        Some(Text(line, None)) =>
          logger <+ "parse error at line \{line}: \{message}"
        Some(Bytes(offset)) =>
          logger <+ "parse error at byte \{offset}: \{message}"
        None => logger <+ "parse error: \{message}"
      }
    IoError(message) => logger <+ "read error: \{message}"
    MergeConflict(path, left, right) =>
      logger <+ "merge conflict at key '\{path}': \{left} vs \{right}"
    InvalidValue(path, expected, actual) =>
      logger <+
        "invalid value for key '\{path}': expected \{expected}, got \{actual}"
    UnknownKey(path) => logger <+ "key '\{path}' is not allowed"
    Interpolation(message) => logger <+ "interpolation error: \{message}"
    UnknownFormat(name, suffixes) => {
      logger <+
        "unknown format for \{name}: suffix not recognized and content matches no candidate"
      if !suffixes.is_empty() {
        logger <+ "; supported suffixes: "
        for i, suffix in suffixes {
          if i > 0 {
            logger <+ " / "
          }
          logger <+ ".\{suffix}"
        }
      }
    }
  }
}

///|
/// `derive` 生成的 `impl` 不再自动变成方法，需要显式挂上去。
pub extend ConfigError with Show::{output, to_string}

///|
pub extend ConfigError with Eq::{equal, not_equal}

///|
pub extend ConfigError with @debug.Debug::{to_repr}
