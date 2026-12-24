///|
/// 把 `Value` 渲染成 YAML 文本（标量 / 数组 / 表）。`Bytes` 暂写成空字符串。
pub fn to_yaml_text(value : @config.Value) -> String {
  @yaml.Yaml::dump(yaml_of(value))
}

///|
fn yaml_of(value : @config.Value) -> @yaml.Yaml {
  match value.kind {
    @config.ValueKind::Null => @yaml.Yaml::Null
    @config.ValueKind::Bool(flag) => @yaml.Yaml::Boolean(flag)
    @config.ValueKind::Int(number) => @yaml.Yaml::Integer(number)
    @config.ValueKind::Float(number) =>
      @yaml.Yaml::Real(number, repr=number.to_string())
    @config.ValueKind::Str(text) => @yaml.Yaml::String(text)
    @config.ValueKind::Bytes(bytes) => {
      let out : Array[@yaml.Yaml] = []
      for b in bytes {
        out.push(@yaml.Yaml::Integer(b.to_int().to_int64()))
      }
      @yaml.Yaml::Array(out)
    }
    @config.ValueKind::Array(items) => {
      let out : Array[@yaml.Yaml] = []
      for item in items {
        out.push(yaml_of(item))
      }
      @yaml.Yaml::Array(out)
    }
    @config.ValueKind::Table(table) => {
      let out : Map[String, @yaml.Yaml] = Map([], capacity=0)
      for key, item in table {
        out[key] = yaml_of(item)
      }
      @yaml.Yaml::Map(out)
    }
  }
}
