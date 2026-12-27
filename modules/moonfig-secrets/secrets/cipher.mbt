///|
/// 密文令牌前缀；令牌本身是普通字符串值，可直接交给 JSON / TOML / YAML 写回。
pub const TOKEN_PREFIX : String = "moonfig:v1:"

///|
const NONCE_LEN : Int32 = 12

///|
const TAG_LEN : Int32 = 32

///|
const REDACTED : String = "[REDACTED]"

///|
fn derive_subkey(master : Bytes, label : String) -> Bytes {
  let digest = @crypto.hmac(@crypto.SHA256::new(), master, @utf8.encode(label))
  Bytes::from_array(digest[:])
}

///|
fn concat_bytes(parts : Array[Bytes]) -> Bytes {
  let out : Array[Byte] = []
  for part in parts {
    for byte in part {
      out.push(byte)
    }
  }
  Bytes::from_array(out[:])
}

///|
fn path_label(path : String) -> String {
  if path.is_empty() {
    "<root>"
  } else {
    path
  }
}

///|
fn decrypt_failed(path : String, detail : String) -> @config.ConfigError {
  @config.ConfigError::InvalidValue(
    path_label(path),
    "a valid encrypted secret",
    detail,
  )
}

///|
fn encrypt_token(
  key : SecretKey,
  kind : Byte,
  data : Bytes,
) -> String raise @config.ConfigError {
  let nonce = match @env.rand(NONCE_LEN) {
    Some(bytes) => bytes
    None =>
      raise @config.ConfigError::IoError("secure random source is unavailable")
  }
  let enc_key = derive_subkey(key.material, "moonfig/v1/enc")
  let mac_key = derive_subkey(key.material, "moonfig/v1/mac")
  let plain = concat_bytes([Bytes::make(1, kind), data])
  let chacha = @crypto.ChaCha::chacha20(enc_key, nonce) catch {
    _ => raise @config.ConfigError::IoError("secret encryption failed")
  }
  let cipher_arr = FixedArray::make(plain.length(), b'\x00')
  chacha.transform_checked(plain, cipher_arr) catch {
    _ => raise @config.ConfigError::IoError("secret encryption failed")
  }
  let cipher = Bytes::from_array(cipher_arr[:])
  let prefix = @utf8.encode(TOKEN_PREFIX)
  let tag_input = concat_bytes([prefix, nonce, cipher])
  let tag = @crypto.hmac(@crypto.SHA256::new(), mac_key, tag_input)
  let payload = concat_bytes([nonce, Bytes::from_array(tag[:]), cipher])
  TOKEN_PREFIX + @base64.encode(payload, padding=false, url_safe=true)
}

///|
fn add_utf8_redacted(text : String, secret : String) -> String {
  text.replace_all(old=secret[:], new=REDACTED[:])
}

///|
fn is_token_char(c : Char) -> Bool {
  let code = c.to_int()
  (code >= 48 && code <= 57) ||
  (code >= 65 && code <= 90) ||
  (code >= 97 && code <= 122) ||
  code == 45 ||
  code == 95
}

///|
fn redact_tokens(text : String) -> String {
  let chars = text.to_array()
  let marker = TOKEN_PREFIX.to_array()
  let out : Array[Char] = []
  let mut i = 0
  while i < chars.length() {
    let mut matched = i + marker.length() <= chars.length()
    if matched {
      for j, expected in marker {
        if chars[i + j] != expected {
          matched = false
          break
        }
      }
    }
    if matched {
      for c in marker {
        out.push(c)
      }
      i = i + marker.length()
      while i < chars.length() && is_token_char(chars[i]) {
        i = i + 1
      }
      for c in REDACTED.to_array() {
        out.push(c)
      }
    } else {
      out.push(chars[i])
      i = i + 1
    }
  }
  String::from_array(out)
}

///|
/// 脱敏一段文本：令牌只保留前缀，已知敏感值替换成 `[REDACTED]`。
pub fn redact_text(text : String, secrets : Array[String]) -> String {
  let mut out = redact_tokens(text)
  for secret in secrets {
    if !secret.is_empty() {
      out = add_utf8_redacted(out, secret)
    }
  }
  out
}

///|
fn decode_utf8_secret(
  bytes : BytesView,
  path : String,
) -> String raise @config.ConfigError {
  @utf8.decode(bytes) catch {
    _ => raise decrypt_failed(path, "invalid plaintext")
  }
}

///|
fn decrypt_token(
  key : SecretKey,
  token : String,
  path : String,
) -> (Byte, Bytes) raise @config.ConfigError {
  let body = token[TOKEN_PREFIX.length():]
  let payload = @base64.decode(body, url_safe=true) catch {
    _ => raise decrypt_failed(path, "malformed token")
  }
  if payload.length() <= NONCE_LEN + TAG_LEN {
    raise decrypt_failed(path, "malformed token")
  }
  let nonce = payload.exact_view(start=0, end=NONCE_LEN)
  let tag = payload.exact_view(start=NONCE_LEN, end=NONCE_LEN + TAG_LEN)
  let cipher = payload.exact_view(start=NONCE_LEN + TAG_LEN)
  let enc_key = derive_subkey(key.material, "moonfig/v1/enc")
  let mac_key = derive_subkey(key.material, "moonfig/v1/mac")
  let prefix = @utf8.encode(TOKEN_PREFIX)
  let tag_input = concat_bytes([prefix, nonce.to_owned(), cipher.to_owned()])
  let expected = @crypto.hmac(@crypto.SHA256::new(), mac_key, tag_input)
  let mut diff = 0
  for i in 0..<TAG_LEN {
    diff = diff | (tag.at(i).to_int() ^ expected[i].to_int())
  }
  if diff != 0 {
    raise decrypt_failed(path, "decryption failed")
  }
  let chacha = @crypto.ChaCha::chacha20(enc_key, nonce) catch {
    _ => raise decrypt_failed(path, "decryption failed")
  }
  let plain_arr = FixedArray::make(cipher.length(), b'\x00')
  chacha.transform_checked(cipher, plain_arr) catch {
    _ => raise decrypt_failed(path, "decryption failed")
  }
  let plain = Bytes::from_array(plain_arr[:])
  if plain.length() < 1 {
    raise decrypt_failed(path, "malformed token")
  }
  (plain[0], plain.exact_view(start=1).to_owned())
}

///|
fn encode_scalar(
  value : @config.Value,
) -> (Byte, Bytes) raise @config.ConfigError {
  match value.kind {
    Str(s) => (b's', @utf8.encode(s))
    Bytes(bytes) => (b'b', bytes)
    Int(_) | Float(_) | Bool(_) | Null =>
      (b'j', @utf8.encode(value.to_json_text()))
    Array(_) | Table(_) =>
      raise @config.ConfigError::IoError("cannot encode container as a secret")
  }
}

///|
fn decode_secret_value(
  key : SecretKey,
  token : String,
  path : String,
) -> @config.Value raise @config.ConfigError {
  let (kind, data) = decrypt_token(key, token, path)
  match kind {
    b's' => @config.Value::str(decode_utf8_secret(data, path))
    b'b' => @config.Value::bytes(data)
    b'j' => {
      let text = decode_utf8_secret(data, path)
      let bytes = @utf8.encode(text)
      @jsonfmt.JsonFormat::new().decode(bytes) catch {
        _ => raise decrypt_failed(path, "invalid plaintext")
      }
    }
    _ => raise decrypt_failed(path, "malformed token")
  }
}

///|
/// 路径是否命中敏感规则：`*` 命中全部；`a.b` 精确命中；`a.*` 命中 `a.` 下任意深度。
pub fn is_sensitive_path(path : String, patterns : Array[String]) -> Bool {
  for pattern in patterns {
    if pattern == "*" {
      return true
    } else if pattern == path {
      return true
    } else if pattern.has_suffix(".*") {
      let prefix = pattern[:pattern.length() - 1]
      if path.has_prefix(prefix) {
        return true
      }
    }
  }
  false
}

///|
fn child_path(parent : String, key : String) -> String {
  if parent.is_empty() {
    key
  } else {
    "\{parent}.\{key}"
  }
}

///|
fn seal_node(
  value : @config.Value,
  key : SecretKey,
  patterns : Array[String],
  path : String,
  forced : Bool,
) -> @config.Value raise @config.ConfigError {
  let sensitive = forced || is_sensitive_path(path, patterns)
  match value.kind {
    Array(items) => {
      let out : Array[@config.Value] = []
      for i, item in items {
        out.push(
          seal_node(
            item,
            key,
            patterns,
            child_path(path, i.to_string()),
            sensitive,
          ),
        )
      }
      @config.Value::array(out)
    }
    Table(map) => {
      let out : Map[String, @config.Value] = Map([])
      for name, item in map {
        out[name] = seal_node(
          item,
          key,
          patterns,
          child_path(path, name),
          sensitive,
        )
      }
      @config.Value::table(out)
    }
    _ =>
      if sensitive {
        let (kind, data) = encode_scalar(value)
        @config.Value::str(encrypt_token(key, kind, data))
      } else {
        value
      }
  }
}

///|
/// 把敏感路径上的标量加密成令牌字符串；命中表/数组时其下所有叶子都加密。
/// 结构本身与普通字段保持明文，便于写回各格式。
pub fn seal_value(
  value : @config.Value,
  key : SecretKey,
  sensitive : Array[String],
) -> @config.Value raise @config.ConfigError {
  seal_node(value, key, sensitive, "", false)
}

///|
fn unseal_node(
  value : @config.Value,
  key : SecretKey,
  path : String,
) -> @config.Value raise @config.ConfigError {
  match value.kind {
    Str(text) =>
      if text.has_prefix(TOKEN_PREFIX) {
        decode_secret_value(key, text, path)
      } else {
        value
      }
    Array(items) => {
      let out : Array[@config.Value] = []
      for i, item in items {
        out.push(unseal_node(item, key, child_path(path, i.to_string())))
      }
      @config.Value::array(out)
    }
    Table(map) => {
      let out : Map[String, @config.Value] = Map([])
      for name, item in map {
        out[name] = unseal_node(item, key, child_path(path, name))
      }
      @config.Value::table(out)
    }
    _ => value
  }
}

///|
/// 解密值树里所有令牌字符串，还原原类型（字符串 / 字节 / 其它标量）。
pub fn unseal_value(
  value : @config.Value,
  key : SecretKey,
) -> @config.Value raise @config.ConfigError {
  unseal_node(value, key, "")
}
