///|
/// 把 `Value` 渲染成 TOML 文本（标量 / 数组 / 表；嵌套表与表数组交给上游）。
/// `Null` 与 `Bytes` 暂无法表示，写成空字符串（见文档说明）。
pub fn to_toml_text(value : @config.Value) -> String {
  toml_of(value).to_string()
}

///|
fn toml_of(value : @config.Value) -> @toml.TomlValue {
  match value.kind {
    @config.ValueKind::Null => @toml.TomlValue::TomlString("")
    @config.ValueKind::Bool(flag) => @toml.TomlValue::TomlBoolean(flag)
    @config.ValueKind::Int(number) => @toml.TomlValue::TomlInteger(number)
    @config.ValueKind::Float(number) => @toml.TomlValue::TomlFloat(number)
    @config.ValueKind::Str(text) => @toml.TomlValue::TomlString(text)
    @config.ValueKind::Bytes(bytes) => {
      let out : Array[@toml.TomlValue] = []
      for b in bytes {
        out.push(@toml.TomlValue::TomlInteger(b.to_int().to_int64()))
      }
      @toml.TomlValue::TomlArray(out)
    }
    @config.ValueKind::Array(items) => {
      let out : Array[@toml.TomlValue] = []
      for item in items {
        out.push(toml_of(item))
      }
      @toml.TomlValue::TomlArray(out)
    }
    @config.ValueKind::Table(table) => {
      let out : Map[String, @toml.TomlValue] = Map([], capacity=0)
      for key, item in table {
        out[key] = toml_of(item)
      }
      @toml.TomlValue::TomlTable(out)
    }
  }
}
