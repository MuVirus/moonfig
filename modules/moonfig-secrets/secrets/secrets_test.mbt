///|
fn key_with(mark : Byte) -> @secrets.SecretKey raise @config.ConfigError {
  @secrets.SecretKey::from_bytes(Bytes::make(32, mark))
}

///|
fn sample_value() -> @config.Value {
  let db : Map[String, @config.Value] = Map([])
  db["password"] = @config.Value::str("s3cr3t")
  db["port"] = @config.Value::int(5432L)
  let nested : Map[String, @config.Value] = Map([])
  nested["key"] = @config.Value::str("nested-secret")
  let api : Map[String, @config.Value] = Map([])
  api["token"] = @config.Value::str("tok-123")
  api["nested"] = @config.Value::table(nested)
  let tls : Map[String, @config.Value] = Map([])
  tls["key"] = @config.Value::bytes(b"bytes-secret")
  tls["enabled"] = @config.Value::bool(true)
  let credentials : Map[String, @config.Value] = Map([])
  credentials["user"] = @config.Value::str("alice")
  credentials["pass"] = @config.Value::str("p123")
  let root : Map[String, @config.Value] = Map([])
  root["db"] = @config.Value::table(db)
  root["api"] = @config.Value::table(api)
  root["tls"] = @config.Value::table(tls)
  root["credentials"] = @config.Value::table(credentials)
  root["pin"] = @config.Value::int(1234L)
  root["host"] = @config.Value::str("public.example")
  @config.Value::table(root)
}

///|
test "secret key validates length and is always shown redacted" {
  let key = key_with(b'\x2a')
  assert_true(key.to_string().contains("<redacted>"))
  let message = try {
    ignore(@secrets.SecretKey::from_bytes(b"short"))
    "no error"
  } catch {
    error => error.to_string()
  }
  assert_true(message.contains("32 bytes"))
  let encoded = @base64.encode(Bytes::make(32, b'\x07'), url_safe=true)
  ignore(@secrets.SecretKey::from_base64(encoded))
  let bad = try {
    ignore(@secrets.SecretKey::from_base64("not base64 !!"))
    "no error"
  } catch {
    error => error.to_string()
  }
  assert_true(bad.contains("base64"))
  let env_name = "MOONFIG_SECRETS_TEST_KEY_MISSING"
  @env.unset_env_var(env_name)
  let missing = try {
    ignore(@secrets.SecretKey::from_env(env_name))
    "no error"
  } catch {
    error => error.to_string()
  }
  assert_true(missing.contains(env_name))
  @env.set_env_var(env_name, encoded)
  ignore(@secrets.SecretKey::from_env(env_name))
  @env.unset_env_var(env_name)
}

///|
test "seal_value encrypts sensitive paths and unseal restores them" {
  let key = key_with(b'\x11')
  let original = sample_value()
  let sealed_val = @secrets.seal_value(original, key, [
    "db.password", "api.*", "tls.key", "credentials", "pin",
  ])
  let text = sealed_val.to_json_text()
  assert_false(text.contains("s3cr3t"))
  assert_false(text.contains("tok-123"))
  assert_false(text.contains("nested-secret"))
  assert_false(text.contains("alice"))
  assert_false(text.contains("p123"))
  assert_true(text.contains("public.example"))
  assert_true(text.contains("5432"))
  assert_true(text.contains(@secrets.TOKEN_PREFIX))
  let roundtrip = @secrets.unseal_value(sealed_val, key)
  assert_eq(roundtrip, original)
}

///|
test "sealing uses a fresh nonce each time" {
  let key = key_with(b'\x22')
  let value = @config.Value::str("s3cr3t")
  let first = match @secrets.seal_value(value, key, ["*"]).kind {
    @config.ValueKind::Str(token) => token
    _ => fail("expected a token string")
  }
  let second = match @secrets.seal_value(value, key, ["*"]).kind {
    @config.ValueKind::Str(token) => token
    _ => fail("expected a token string")
  }
  assert_true(first.has_prefix(@secrets.TOKEN_PREFIX))
  assert_true(first != second)
}

///|
test "secret source decrypts values and redacts sensitive origins" {
  let key = key_with(b'\x33')
  let patterns = ["db.password", "api.*"]
  let sealed_text = @secrets.seal_value(sample_value(), key, patterns).to_json_text()
  let source = @secrets.SecretSource::new(
    @config.StringSource::new(sealed_text, @jsonfmt.JsonFormat::new()),
    key,
    patterns,
  )
  let cfg = @config.Config::new().add(source).build()
  assert_eq(cfg.get_string("db.password"), "s3cr3t")
  assert_eq(cfg.get_int("db.port"), 5432L)
  assert_eq(cfg.get_string("api.nested.key"), "nested-secret")
  assert_eq(cfg.get_string("host"), "public.example")
  match cfg.origin_of("db.password") {
    Some(origin) => assert_eq(origin.label(), "secret:redacted")
    None => fail("expected an origin")
  }
  match cfg.origin_of("host") {
    Some(origin) => assert_eq(origin.label(), "string")
    None => fail("expected an origin")
  }
}

///|
test "wrong key and tampered tokens fail without leaking values or ciphertext" {
  let key = key_with(b'\x44')
  let other = key_with(b'\x55')
  let sealed_val = @secrets.seal_value(@config.Value::str("s3cr3t"), key, ["*"])
  let token = match sealed_val.kind {
    @config.ValueKind::Str(text) => text
    _ => fail("expected a token string")
  }
  let message = try {
    ignore(@secrets.unseal_value(sealed_val, other))
    "no error"
  } catch {
    error => error.to_string()
  }
  assert_true(message.contains("decryption failed"))
  assert_false(message.contains("s3cr3t"))
  assert_false(message.contains(token))
  let pos = @secrets.TOKEN_PREFIX.length() + 4
  let original_char = token[pos:pos + 1].to_owned()
  let replacement = if original_char == "A" { "B" } else { "A" }
  let tampered = token[:pos].to_owned() +
    replacement +
    token[pos + 1:].to_owned()
  let tampered_message = try {
    ignore(@secrets.unseal_value(@config.Value::str(tampered), key))
    "no error"
  } catch {
    error => error.to_string()
  }
  assert_true(tampered_message.contains("decryption failed"))
  assert_false(tampered_message.contains("s3cr3t"))
  assert_false(tampered_message.contains(tampered))
  let malformed = try {
    ignore(
      @secrets.unseal_value(
        @config.Value::str(@secrets.TOKEN_PREFIX + "!!!"),
        key,
      ),
    )
    "no error"
  } catch {
    error => error.to_string()
  }
  assert_true(malformed.contains("malformed token"))
}

///|
struct LeakySource {}

///|
impl @config.Source for LeakySource with fn collect(_ : LeakySource) -> @config.Layer raise @config.ConfigError {
  raise @config.ConfigError::IoError("failed on moonfig:v1:ABCDEF123")
}

///|
test "secret source redacts token payloads from inner errors" {
  let source = @secrets.SecretSource::new(LeakySource::{ }, key_with(b'\x77'), [
    "db.password",
  ])
  let message = try {
    ignore(@config.Source::collect(source))
    "no error"
  } catch {
    error => error.to_string()
  }
  assert_true(message.contains("moonfig:v1:[REDACTED]"))
  assert_false(message.contains("ABCDEF123"))
}

///|
test "redact_text hides tokens and known secret strings" {
  let key = key_with(b'\x66')
  let token = match
    @secrets.seal_value(@config.Value::str("s3cr3t"), key, ["*"]).kind {
    @config.ValueKind::Str(text) => text
    _ => fail("expected a token string")
  }
  let cleaned = @secrets.redact_text("failed value=\{token} password=s3cr3t", [
    "s3cr3t",
  ])
  assert_false(cleaned.contains(token))
  assert_false(cleaned.contains("s3cr3t"))
  assert_true(cleaned.contains(@secrets.TOKEN_PREFIX + "[REDACTED]"))
}
