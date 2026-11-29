///|
/// 字符串来源：一段文本加一个 `Format`。
///
/// 文本先编码成字节，再交给 `Format::decode`。来源不知道格式是什么，
/// 格式也不知道文本从哪来。
pub struct StringSource {
  text : String
  format : &Format
}

///|
/// `StringSource` 的 site：说明这层来自一段文本，带上格式给的位置表
priv struct StringSite {
  positions : Map[String, SourcePosition]
}

///|
impl OriginSite for StringSite with fn kind(_ : StringSite) -> SourceKind {
  SourceKind::Custom
}

///|
impl OriginSite for StringSite with fn describe(_ : StringSite, _ : KeyPath) -> String {
  "string"
}

///|
impl OriginSite for StringSite with fn position(
  self : StringSite,
  path : KeyPath,
) -> SourcePosition? {
  self.positions.get(path.to_string())
}

///|
/// 用一段文本和一个格式构造来源
pub fn StringSource::new(text : String, format : &Format) -> StringSource {
  { text, format, }
}

///|
pub impl Source for StringSource with fn collect(self : StringSource) -> Layer raise ConfigError {
  let bytes = @utf8.encode(self.text)
  let positions = self.format.positions(bytes)
  Layer::new(
    self.format.decode(bytes),
    Some(StringSite::{ positions, } as &OriginSite),
  )
}

///|
pub impl Source for StringSource with fn kind(_ : StringSource) -> SourceKind {
  SourceKind::Custom
}

///|
pub extend StringSource with Source::{collect, kind, raw_locator}
