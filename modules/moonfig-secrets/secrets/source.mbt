///|
/// 包一层任意来源：把令牌字符串解密回原值，使 getter 读到明文；
/// 敏感路径的来源标签脱敏为 `secret:redacted`。
pub struct SecretSource {
  inner : &@config.Source
  key : SecretKey
  sensitive : Array[String]
}

///|
priv struct SecretSite {
  inner : &@config.OriginSite
  sensitive : Array[String]
}

///|
/// 构造：`inner` 提供原始层，`key` 解密令牌，`sensitive` 标记脱敏的路径。
pub fn SecretSource::new(
  inner : &@config.Source,
  key : SecretKey,
  sensitive : Array[String],
) -> SecretSource {
  { inner, key, sensitive, }
}

///|
impl @config.OriginSite for SecretSite with fn kind(self : SecretSite) -> @config.SourceKind {
  @config.OriginSite::kind(self.inner)
}

///|
impl @config.OriginSite for SecretSite with fn describe(
  self : SecretSite,
  path : @config.KeyPath,
) -> String {
  let key_path = path.to_string()
  if is_sensitive_path(key_path, self.sensitive) {
    "secret:redacted"
  } else {
    @config.OriginSite::describe(self.inner, path)
  }
}

///|
impl @config.OriginSite for SecretSite with fn position(
  self : SecretSite,
  path : @config.KeyPath,
) -> @config.SourcePosition? {
  @config.OriginSite::position(self.inner, path)
}

///|
fn redact_config_error(error : @config.ConfigError) -> @config.ConfigError {
  match error {
    @config.ConfigError::ParseError(message, position) =>
      @config.ConfigError::ParseError(redact_text(message, []), position)
    @config.ConfigError::IoError(message) =>
      @config.ConfigError::IoError(redact_text(message, []))
    @config.ConfigError::TypeMismatch(path, expected, actual) =>
      @config.ConfigError::TypeMismatch(path, expected, redact_text(actual, []))
    @config.ConfigError::InvalidValue(path, expected, actual) =>
      @config.ConfigError::InvalidValue(path, expected, redact_text(actual, []))
    @config.ConfigError::MergeConflict(path, left, right) =>
      @config.ConfigError::MergeConflict(redact_text(path, []), left, right)
    @config.ConfigError::Interpolation(message) =>
      @config.ConfigError::Interpolation(redact_text(message, []))
    @config.ConfigError::UnknownKey(path) =>
      @config.ConfigError::UnknownKey(redact_text(path, []))
    other => other
  }
}

///|
pub impl @config.Source for SecretSource with fn collect(self : SecretSource) -> @config.Layer raise @config.ConfigError {
  let layer = @config.Source::collect(self.inner) catch {
    error => raise redact_config_error(error)
  }
  let value = unseal_value(layer.value, self.key)
  let origin = match layer.origin {
    Some(site) =>
      Some(
        SecretSite::{ inner: site, sensitive: self.sensitive, }
        as &@config.OriginSite,
      )
    None => None
  }
  @config.Layer::new(value, origin)
}

///|
pub impl @config.Source for SecretSource with fn kind(self : SecretSource) -> @config.SourceKind {
  @config.Source::kind(self.inner)
}

///|
pub impl @config.Source for SecretSource with fn raw_locator(
  self : SecretSource,
) -> &@config.Locator? {
  @config.Source::raw_locator(self.inner)
}

///|
pub extend SecretSource with @config.Source::{collect, kind, raw_locator}
