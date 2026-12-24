///|
/// 把 `Value` 渲染成 JSON 文本，供写回 / `--print-config` 这类用途。
///
/// 覆盖 Null / Bool / Int / Float / Str / Array / Table。`Bytes` 目前输出
/// `null`（写回字节串尚未支持）；对象键顺序不保证。
///
/// Example:
///
/// ```mbt check
/// test {
///   let value = @config.Value::array([
///     @config.Value::int(1L),
///     @config.Value::bool(true),
///   ])
///   assert_eq(value.to_json_text(), "[1,true]")
/// }
/// ```
pub fn Value::to_json_text(self : Value) -> String {
  match self.kind {
    ValueKind::Null => "null"
    ValueKind::Bool(flag) => if flag { "true" } else { "false" }
    ValueKind::Int(number) => number.to_string()
    ValueKind::Float(number) => number.to_string()
    ValueKind::Str(text) => quote(text)
    ValueKind::Bytes(bytes) => {
      let out = StringBuilder()
      out.write_char('[')
      let mut first = true
      for b in bytes {
        if !first {
          out.write_char(',')
        }
        first = false
        push_text(out, b.to_int().to_string())
      }
      out.write_char(']')
      out.to_string()
    }
    ValueKind::Array(items) => {
      let out = StringBuilder()
      out.write_char('[')
      for i, item in items {
        if i > 0 {
          out.write_char(',')
        }
        push_text(out, item.to_json_text())
      }
      out.write_char(']')
      out.to_string()
    }
    ValueKind::Table(table) => {
      let out = StringBuilder()
      out.write_char('{')
      let mut first = true
      for key, value in table {
        if !first {
          out.write_char(',')
        }
        first = false
        push_text(out, quote(key))
        out.write_char(':')
        push_text(out, value.to_json_text())
      }
      out.write_char('}')
      out.to_string()
    }
  }
}

///|
fn push_text(out : StringBuilder, text : String) -> Unit {
  for ch in text {
    out.write_char(ch)
  }
}

///|
fn quote(text : String) -> String {
  let out = StringBuilder()
  out.write_char('"')
  for ch in text {
    if ch == '"' {
      out.write_char('\\')
      out.write_char('"')
    } else if ch == '\\' {
      out.write_char('\\')
      out.write_char('\\')
    } else if ch == '\n' {
      out.write_char('\\')
      out.write_char('n')
    } else if ch == '\r' {
      out.write_char('\\')
      out.write_char('r')
    } else if ch == '\t' {
      out.write_char('\\')
      out.write_char('t')
    } else {
      out.write_char(ch)
    }
  }
  out.write_char('"')
  out.to_string()
}
