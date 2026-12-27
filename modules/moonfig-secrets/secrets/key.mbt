///|
/// 32 字节主密钥。只通过构造函数创建；`Show` 永远只打印 `<redacted>`。
pub struct SecretKey {
  priv material : Bytes
}

///|
const KEY_LEN : Int32 = 32

///|
/// 从 32 字节原始密钥构造。
pub fn SecretKey::from_bytes(
  bytes : Bytes,
) -> SecretKey raise @config.ConfigError {
  if bytes.length() != KEY_LEN {
    raise @config.ConfigError::ParseError("secret key must be 32 bytes", None)
  }
  SecretKey::{ material: bytes, }
}

///|
/// 从 URL-safe base64 文本构造（解码后必须 32 字节）。错误信息不带原文。
pub fn SecretKey::from_base64(
  text : String,
) -> SecretKey raise @config.ConfigError {
  let bytes = @base64.decode(text, url_safe=true) catch {
    _ =>
      raise @config.ConfigError::ParseError(
        "secret key is not valid base64",
        None,
      )
  }
  SecretKey::from_bytes(bytes)
}

///|
/// 从环境变量读取 base64 密钥；缺失只报变量名，不回显变量值。
pub fn SecretKey::from_env(
  name : String,
) -> SecretKey raise @config.ConfigError {
  match @env.get_env_var(name) {
    Some(text) => SecretKey::from_base64(text.trim().to_owned())
    None =>
      raise @config.ConfigError::IoError("secret key env '\{name}' is not set")
  }
}

///|
/// 取系统安全随机源生成新密钥；不可用时报错，不退回弱随机。
pub fn SecretKey::random() -> SecretKey raise @config.ConfigError {
  match @env.rand(KEY_LEN) {
    Some(bytes) => SecretKey::{ material: bytes, }
    None =>
      raise @config.ConfigError::IoError("secure random source is unavailable")
  }
}

///|
pub impl Show for SecretKey with fn output(_ : SecretKey, logger : &Logger) -> Unit {
  logger.write_string("SecretKey(<redacted>)")
}

///|
pub extend SecretKey with Show::{output, to_string}
