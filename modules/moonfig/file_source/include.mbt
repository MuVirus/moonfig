///|
/// 从一个配置文件组装 `Config`：先合并它 `include` 列出的文件（相对被包含文件
/// 所在目录，优先级更低），再叠主文件，主文件覆盖同键。
///
/// `include` 是字符串或字符串数组；被包含文件用同一 `format` 解析。不做递归。
pub fn include_config(
  path : String,
  format : &@config.Format,
) -> @config.Config raise @config.ConfigError {
  let bytes = @fs.read_file_to_bytes(path) catch {
    _ => raise @config.ConfigError::IoError("cannot read \{path}")
  }
  let value = format.decode_path(path, bytes)
  let dir = parent_dir(path)
  let mut config = @config.Config::new()
  for entry in includes_of(value) {
    config = config.add(FileSource::new(join_path(dir, entry), format))
  }
  config.add(FileSource::new(path, format)).build()
}

///|
fn includes_of(
  value : @config.Value,
) -> Array[String] raise @config.ConfigError {
  let result : Array[String] = []
  let found = Some(value.get_path("include")) catch { _ => None }
  match found {
    None => ()
    Some(item) =>
      match item.kind {
        @config.ValueKind::Str(text) => result.push(text)
        @config.ValueKind::Array(items) =>
          for element in items {
            match element.kind {
              @config.ValueKind::Str(text) => result.push(text)
              kind =>
                raise @config.ConfigError::TypeMismatch(
                  "include",
                  "String or Array of String",
                  kind.name(),
                )
            }
          }
        kind =>
          raise @config.ConfigError::TypeMismatch(
            "include",
            "String or Array of String",
            kind.name(),
          )
      }
  }
  result
}

///|
fn parent_dir(path : String) -> String {
  let mut cut = -1
  let mut i = 0
  while i < path.length() {
    match path.get_char(i) {
      Some('/') | Some('\\') => cut = i
      _ => ()
    }
    i = i + 1
  }
  if cut < 0 {
    "."
  } else {
    path[0:cut].to_owned()
  }
}

///|
fn join_path(dir : String, name : String) -> String {
  if dir == "." {
    name
  } else {
    "\{dir}/\{name}"
  }
}
