# 密钥 API

> **结论**：可选模块 `moonfig-secrets` 把敏感值加密成 `moonfig:v1:` 令牌，在
> `Source` 里透明解密，并对敏感来源与错误脱敏。
> **权威**：本页与
> [`modules/moonfig-secrets/secrets/`](../../modules/moonfig-secrets/secrets/)。
> **范围外**：核心错误变体见 [errors.md](errors.zh.md)。

## 密钥

| 项 | 形状 | 行为 |
|---|---|---|
| `SecretKey::from_bytes(bytes)` | `Bytes -> SecretKey` | 必须恰好 32 字节；长度不对报 `ParseError` |
| `SecretKey::from_base64(text)` | `String -> SecretKey` | 解码 URL-safe base64 为 32 字节 |
| `SecretKey::from_env(name)` | `String -> SecretKey` | 从环境变量读 base64；错误只写变量名 |
| `SecretKey::random()` | `() -> SecretKey` | 取系统随机源；失败不退回弱随机 |
| `Show` | `SecretKey -> String` | 恒为 `SecretKey(<redacted>)` |

## 值

| 函数 | 形状 | 行为 |
|---|---|---|
| `seal_value(value, key, sensitive)` | `(Value, SecretKey, Array[String]) -> Value` | 把敏感叶子替换成令牌字符串；结构与普通字段保持明文 |
| `unseal_value(value, key)` | `(Value, SecretKey) -> Value` | 解密所有令牌字符串并还原类型 |
| `is_sensitive_path(path, patterns)` | `(String, Array[String]) -> Bool` | `*` 命中全部；`a.b` 精确命中；`a.*` 命中 `a.` 下所有路径 |
| `redact_text(text, secrets)` | `(String, Array[String]) -> String` | 令牌正文替换成 `moonfig:v1:[REDACTED]`，已知敏感串替换成 `[REDACTED]` |
| `TOKEN_PREFIX` | `String` | `moonfig:v1:` |

规则精确命中表或数组路径时，其下所有叶子都加密。被加密叶子保留类型：字符串和
字节直接加密，其它标量按 JSON 文本加密。令牌是普通字符串值，`to_json_text` /
`to_toml_text` / `to_yaml_text` 原样写出。每次加密用新的 12 字节随机 nonce；
ChaCha20 加密、HMAC-SHA256 认证（先加密后 MAC），子密钥由主密钥派生。

## 来源

| 项 | 形状 | 行为 |
|---|---|---|
| `SecretSource::new(inner, key, sensitive)` | `(&Source, SecretKey, Array[String]) -> SecretSource` | 包任意来源；`collect` 在合并前解密令牌 |
| 来源标签 | 敏感路径 | `secret:redacted`；其它路径沿用内层标签 |
| 来源位置 | 任意路径 | 透传内层来源 |
| 来源 locator | — | 隐藏（`None`） |
| `kind` / `raw_locator` | — | 透传内层来源，热更新轮询仍可用 |

用 `SecretSource` 构建的 `Config`，getter 读到的是明文。内层来源的解析错误在重新
抛出前会把令牌正文脱敏。

## 错误

失败复用 `ConfigError`，调用方只需捕获一种错误；具体消息见
[errors.md](errors.zh.md#密钥模块)。
