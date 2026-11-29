///|
/// JSON 格式：文本 → `Value`，用 core 的 `@json`，零第三方依赖。
pub struct JsonFormat {}

///|
/// 构造 JSON 格式
pub fn JsonFormat::new() -> JsonFormat {
  JsonFormat::{ }
}

///|
pub impl @config.Format for JsonFormat with fn decode(
  _ : JsonFormat,
  bytes : Bytes,
) -> @config.Value raise @config.ConfigError {
  let text = @utf8.decode(bytes) catch {
    _ =>
      raise @config.ConfigError::ParseError(
        "JSON content is not valid UTF-8",
        None,
      )
  }
  // 保留每个数字的原文：核心库默认只在超出 Double 精确范围时才留 `repr`，
  // 那会把 `1.0`、`1e2` 这种浮点写法误判成整数。
  let json = @json.parse(text, preserve_number_repr=true) catch {
    e => {
      let (message, position) = json_error_parts(e.to_string())
      raise @config.ConfigError::ParseError(message, position)
    }
  }
  json_to_value(json)
}

///|
pub extend JsonFormat with @config.Format::{decode}

///|
pub impl @config.Format for JsonFormat with fn suffixes(_ : JsonFormat) -> Array[
  String,
] {
  ["json"]
}

///|
/// 第一个非空白字符是 `{` 或 `[` 就像 JSON。
pub impl @config.Format for JsonFormat with fn sniff(
  _ : JsonFormat,
  bytes : Bytes,
) -> Bool {
  for byte in bytes {
    let code = byte.to_int()
    if code == 0x20 || code == 0x09 || code == 0x0A || code == 0x0D {
      continue
    }
    return code == 0x7B || code == 0x5B
  }
  false
}

///|
/// `Json` → `Value`：数字按字面量形状分成 `Int` / `Float`，整数一律 `Int64`。
///
/// `decode` 用 `preserve_number_repr=true` 解析，每个数字的原文都留在
/// `Json::Number` 的 `repr` 里。所以 `1.0`、`1e2` 不会因为数值恰好是整数
/// 就被当成 `Int`：有没有小数点／指数决定形状。
///
/// `repr` 缺失只可能来自手工构造的 `Json`。拿不到原文时一律按浮点处理：
/// 宁可让整数读取报类型不符，也不能把浮点静默当成整数。
fn json_to_value(json : Json) -> @config.Value raise @config.ConfigError {
  match json {
    Json::Null => @config.Value::null()
    Json::True => @config.Value::bool(true)
    Json::False => @config.Value::bool(false)
    Json::Number(n, repr~) =>
      match repr {
        Some(literal) =>
          // 整数形状按 Int64 精确解析（大整数不丢）；浮点形状直接保留 Double
          if is_integer_literal(literal) {
            @config.Value::int(int64_of(literal))
          } else {
            @config.Value::float(n)
          }
        None => @config.Value::float(n)
      }
    Json::String(s) => @config.Value::str(s)
    Json::Array(arr) => @config.Value::array(arr.map(json_to_value))
    Json::Object(obj) => {
      let table = Map([], capacity=obj.length())
      for k, v in obj {
        table[k] = json_to_value(v)
      }
      @config.Value::table(table)
    }
  }
}

///|
/// 字面量是不是整数形式。
///
/// JSON 的数字字面量只有两种非整数的写法：带小数点，或者带 `e` / `E` 指数。
/// `int64_of` 只接受整数形式，否则 `@bigint` 会 `abort` 整个进程
/// 而不是抛错——那种失败方式对一个配置库来说是不能接受的。
fn is_integer_literal(literal : String) -> Bool {
  !literal.contains(".") && !literal.contains("e") && !literal.contains("E")
}

///|
/// 按 `Int64` 精确解析一个字面量。
///
/// 调用前必须先用 `is_integer_literal` 过一遍。
/// 真的塞不进 `Int64` 的整数直接报错，不做静默截断。
fn int64_of(literal : String) -> Int64 raise @config.ConfigError {
  let big = @string.parse_bigint(literal) catch {
    _ =>
      raise @config.ConfigError::ParseError(
        "\{literal} is not a valid integer",
        None,
      )
  }
  if big.compare_int64(9223372036854775807L) > 0 ||
    big.compare_int64(-9223372036854775808L) < 0 {
    raise @config.ConfigError::ParseError(
      "integer \{literal} exceeds Int64 range",
      None,
    )
  }
  big.to_int64()
}

///|
/// 从 `@json` 的错误文本里取出行号和列号，消息去掉位置后缀。
///
/// `@json.ParseError` 对包外是抽象的，变体解构不了，位置只能取自它稳定的
/// `Show` 文本：带位置的变体都以 `" at line L, column C"` 结尾，列号从 0 起。
/// 提取失败时消息原样保留、位置是 `None`，取词的取舍见
/// [decisions.md](../../../../../docs/decisions/decisions.md#21-parse-error-positions-are-a-field-the-file-label-stays-in-the-message)。
fn json_error_parts(text : String) -> (String, @config.SourcePosition?) {
  let len = text.length()
  let (column, col_start) = match digits_before(text, len) {
    Some(pair) => pair
    None => return (text, None)
  }
  // 列号前面是 ", column "，再往前一串数字是行号，行号前面是 " at line "
  if col_start < 9 || !marker_at(text, col_start - 9, ", column ") {
    return (text, None)
  }
  let (lineno, line_start) = match digits_before(text, col_start - 9) {
    Some(pair) => pair
    None => return (text, None)
  }
  if line_start < 9 || !marker_at(text, line_start - 9, " at line ") {
    return (text, None)
  }
  let message = slice_str(text, 0, line_start - 9)
  // `@json` 的列号从 0 起，归一到其他格式一致的从 1 起
  (message, Some(@config.SourcePosition::Text(lineno, Some(column + 1))))
}

///|
/// `[0, end)` 之前的一串十进制数字，返回（数值，数字串起点）。
fn digits_before(text : String, end : Int32) -> (Int32, Int32)? {
  let mut i = end
  while i > 0 && text[i - 1].to_int() >= 0x30 && text[i - 1].to_int() <= 0x39 {
    i -= 1
  }
  if i == end {
    return None
  }
  let mut v : Int32 = 0
  for j in i..<end {
    v = v * 10 + text[j].to_int() - 0x30
  }
  if v > 100000000 {
    return None // 行列号不至于这么大，防溢出
  }
  Some((v, i))
}

///|
/// `text` 在 `[start, start + marker.length())` 这一段是否等于 `marker`。
fn marker_at(text : String, start : Int32, marker : StringView) -> Bool {
  let mut i = 0
  for c in marker {
    if text[start + i].to_int() != c.to_int() {
      return false
    }
    i += 1
  }
  true
}

///|
fn slice_str(s : String, from : Int32, to : Int32) -> String {
  let b = StringBuilder()
  let mut i = 0
  for c in s {
    if i >= from && i < to {
      b.write_char(c)
    }
    i += 1
  }
  b.to_string()
}

///|
/// 记一条「点号路径 → 值起点」。字符串值记在开头引号上，其余记在首字符。
fn record_json_value(
  map : Map[String, @config.SourcePosition],
  path : Array[String],
  pending : String,
  has_pending : Bool,
  line : Int32,
  col : Int32,
) -> Unit {
  let segs = path.copy()
  if has_pending {
    segs.push(pending)
  }
  map[segs.join(".")] = @config.SourcePosition::Text(line, Some(col))
}

///|
/// `\uXXXX` 的四个十六进制位；不是合法十六进制时给 `-1`
fn hex4(chars : Array[Char], start : Int32, n : Int32) -> Int32 {
  let mut v = 0
  let mut k = 0
  while k < 4 && start + k < n {
    let d = chars[start + k].to_int()
    let digit = if d >= 0x30 && d <= 0x39 {
      d - 0x30
    } else if d >= 0x41 && d <= 0x46 {
      d - 0x41 + 10
    } else if d >= 0x61 && d <= 0x66 {
      d - 0x61 + 10
    } else {
      return -1
    }
    v = v * 16 + digit
    k += 1
  }
  if k < 4 {
    -1
  } else {
    v
  }
}

///|
/// 旁路扫描：解析成功之后把每个值落在原文的行列记下来。
///
/// 输入必是 `@json` 已验收的文本，扫描只认结构——字符串、括号、逗号、
/// 冒号——把值的起点和键路径记下来。键里的转义会解码成和 `Value` 树
/// 一致的键，重复键后写者赢，和树一致；对不上结构时跳过，不报错。
///
/// 栈帧拆成平行数组，只存 `Bool` 和 `Int32`；「下一个值在本层的段名」
/// 用局部变量 `pending` 承载，数组的下标段在逗号处刷新。
fn json_positions(text : String) -> Map[String, @config.SourcePosition] {
  let map : Map[String, @config.SourcePosition] = Map([])
  let chars = text.to_array()
  let path : Array[String] = []
  let frame_obj : Array[Bool] = []
  let frame_pushed : Array[Bool] = [] // 这层入栈时往 path 压过段
  let frame_index : Array[Int32] = []
  let mut depth = 0
  let mut line = 1
  let mut col = 0
  let mut expect_key = false
  let mut expect_value = true
  let mut in_string = false // 字符串值：只找结尾
  let mut in_key = false // 对象键：边找结尾边解码
  let mut escaped = false
  let mut pending = "" // 下一个值在本层的段名
  let mut has_pending = false
  let key = StringBuilder()
  let n = chars.length()
  let mut i = 0
  while i < n {
    let c = chars[i]
    i += 1
    if c == '\n' {
      line += 1
      col = 0
      continue
    }
    col += 1
    if in_string || in_key {
      if escaped {
        escaped = false
        if c == 'u' {
          // \uXXXX：代理对合成一个字符，只影响键的解码；跳过的字符要补列号
          let cp = hex4(chars, i, n)
          i += 4
          col += 4
          if cp >= 0 {
            if in_key {
              match cp.to_char() {
                Some(ch) => key.write_char(ch)
                None => ()
              }
            }
            if cp >= 0xD800 &&
              cp <= 0xDBFF &&
              i + 1 < n &&
              chars[i] == '\\' &&
              chars[i + 1] == 'u' {
              let lo = hex4(chars, i + 2, n)
              if lo >= 0xDC00 && lo <= 0xDFFF {
                i += 6
                col += 6
                if in_key {
                  match
                    (0x10000 + (cp - 0xD800) * 0x400 + (lo - 0xDC00)).to_char() {
                    Some(ch) => key.write_char(ch)
                    None => ()
                  }
                }
              }
            }
          }
        } else if in_key {
          match c {
            'n' => key.write_char('\n')
            't' => key.write_char('\t')
            'r' => key.write_char('\r')
            'b' => key.write_char('\u{08}')
            'f' => key.write_char('\u{0C}')
            _ => {
              key.write_char('\\')
              key.write_char(c)
            }
          }
        }
        continue
      }
      if c == '\\' {
        escaped = true
        continue
      }
      if c == '"' {
        if in_key {
          pending = key.to_string()
          has_pending = true
          key.reset()
          in_key = false
        } else {
          in_string = false
          expect_value = false
        }
        continue
      }
      if in_key {
        key.write_char(c)
      }
      continue
    }
    // 结构区：空白直接跳过
    if c == ' ' || c == '\t' || c == '\r' {
      continue
    }
    if c == '{' || c == '[' {
      if !expect_value {
        continue
      }
      record_json_value(map, path, pending, has_pending, line, col)
      let obj = c == '{'
      let entry_pending = has_pending
      // 帧写到栈顶指针的位置：弹出过的槽位会被下一层复用，不能 append
      if frame_obj.length() == depth {
        frame_obj.push(obj)
        frame_pushed.push(entry_pending)
        frame_index.push(0)
      } else {
        frame_obj[depth] = obj
        frame_pushed[depth] = entry_pending
        frame_index[depth] = 0
      }
      if has_pending {
        path.push(pending)
        has_pending = false
      }
      depth += 1
      if !obj {
        pending = "0"
        has_pending = true
      }
      expect_key = obj
      expect_value = !obj
    } else if c == '"' {
      if expect_key {
        in_key = true
        key.reset()
        expect_key = false
      } else if expect_value {
        record_json_value(map, path, pending, has_pending, line, col)
        has_pending = false
        in_string = true
      }
    } else if c == ':' {
      expect_value = true
    } else if c == ',' {
      if depth > 0 {
        if frame_obj[depth - 1] {
          expect_key = true
        } else {
          let next = frame_index[depth - 1] + 1
          frame_index[depth - 1] = next
          pending = next.to_string()
          has_pending = true
          expect_value = true
        }
      }
    } else if c == '}' || c == ']' {
      if depth > 0 {
        depth -= 1
        if frame_pushed[depth] {
          let _ = path.pop()
        }
        // 回到父层：对象帧的段名已经在 key 解析时进 pending，这里清掉
        has_pending = false
        expect_value = false
        expect_key = false
      }
    } else if expect_value {
      // 数字或字面量：记下起点，消费到分隔符为止
      record_json_value(map, path, pending, has_pending, line, col)
      while i < n {
        let d = chars[i]
        if d == ',' ||
          d == '}' ||
          d == ']' ||
          d == ' ' ||
          d == '\t' ||
          d == '\r' ||
          d == '\n' {
          break
        }
        i += 1
        if d == '\n' {
          line += 1
          col = 0
        } else {
          col += 1
        }
      }
      expect_value = false
      has_pending = false
    }
  }
  map
}

///|
/// 每个值在原文里的行列。`@json` 的树不带位置，这里旁路扫一遍结构；
/// 列号按字符数从 1 起。
pub impl @config.Format for JsonFormat with fn positions(
  _ : JsonFormat,
  bytes : Bytes,
) -> Map[String, @config.SourcePosition] raise @config.ConfigError {
  let text = @utf8.decode(bytes) catch {
    _ =>
      raise @config.ConfigError::ParseError(
        "JSON content is not valid UTF-8",
        None,
      )
  }
  json_positions(text)
}

///|
pub extend JsonFormat with @config.Format::{
  decode_path,
  positions,
  suffixes,
  sniff,
}

///|
/// `Value` → `Json`。
///
/// 注意这是自由函数不是方法：MoonBit 不允许给别的包定义的类型加方法
/// （`4059: Cannot define method for foreign type`），所以核心里的
/// `Value::to_json` 在拆分时只能降级成这样。
///
/// `Int` 走 `Json::number`，同时把原文塞进 `repr`：`FromJson for Int` 这类
/// 只认数字的字段能取到值，`repr` 又让超出 `Double` 精确范围的整数不丢精度
/// （`Json::stringify` 用的也是 `repr`）。代价是 `FromJson for Int64` 仍只吃
/// 字符串，结构体里的 64 位字段要写 `Int64Text`，见 `extract.mbt`。
///
/// `Bytes` 走 core 的 `ToJson for Bytes`：可打印 ASCII 直通，其余写成
/// `\xHH`，和 `FromJson for Bytes` 读的是同一套格式，两头对称。
///
/// 浮点原样映射成 `Json::Number`；提取阶段对浮点和字符串的严格类型检查
/// 在 `extract_at` 的逐节点探针里做，不在这里。
pub fn to_json(v : @config.Value) -> Json {
  match v.kind {
    @config.ValueKind::Null => Json::null()
    @config.ValueKind::Bool(b) => Json::boolean(b)
    @config.ValueKind::Int(i) => Json::number(i.to_double(), repr=i.to_string())
    @config.ValueKind::Float(f) => Json::number(f)
    @config.ValueKind::Str(s) => Json::string(s)
    @config.ValueKind::Bytes(b) => @json.to_json(b)
    @config.ValueKind::Array(arr) => Json::array(arr.map(to_json))
    @config.ValueKind::Table(t) => {
      let obj = Map([], capacity=t.length())
      for k, x in t {
        obj[k] = to_json(x)
      }
      Json::object(obj)
    }
  }
}

// extract / extract_from 在 extract.mbt：那里还要处理 64 位包装类型和错误翻译
