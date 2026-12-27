# Secrets API

> **Conclusion**: optional module `moonfig-secrets` seals sensitive values into
> `moonfig:v1:` tokens, unseals them transparently in a `Source`, and redacts
> sensitive origins and errors.
> **Authority**: this page and
> [`modules/moonfig-secrets/secrets/`](../../modules/moonfig-secrets/secrets/).
> **Out of scope**: core error variants are in [errors.md](errors.md).

## Key

| Item | Shape | Behaviour |
|---|---|---|
| `SecretKey::from_bytes(bytes)` | `Bytes -> SecretKey` | requires exactly 32 bytes; wrong length raises `ParseError` |
| `SecretKey::from_base64(text)` | `String -> SecretKey` | URL-safe base64 decoding to 32 bytes |
| `SecretKey::from_env(name)` | `String -> SecretKey` | reads base64 from the env var; errors name the variable only |
| `SecretKey::random()` | `() -> SecretKey` | system random source; fails instead of falling back |
| `Show` | `SecretKey -> String` | always `SecretKey(<redacted>)` |

## Values

| Function | Shape | Behaviour |
|---|---|---|
| `seal_value(value, key, sensitive)` | `(Value, SecretKey, Array[String]) -> Value` | replaces sensitive leaves with token strings; structure and ordinary fields stay plaintext |
| `unseal_value(value, key)` | `(Value, SecretKey) -> Value` | decrypts every token string and restores its type |
| `is_sensitive_path(path, patterns)` | `(String, Array[String]) -> Bool` | `*` matches all; `a.b` matches exactly; `a.*` matches everything under `a.` |
| `redact_text(text, secrets)` | `(String, Array[String]) -> String` | masks token payloads as `moonfig:v1:[REDACTED]` and replaces known secret strings with `[REDACTED]` |
| `TOKEN_PREFIX` | `String` | `moonfig:v1:` |

When a pattern matches a table or array path exactly, every leaf under it is
sealed. Sealed leaves keep their type: strings and bytes are encrypted directly,
other scalars are encrypted as JSON text. Tokens are ordinary string values, so
`to_json_text` / `to_toml_text` / `to_yaml_text` write them as-is. Each seal uses
a fresh 12-byte random nonce; ChaCha20 encrypts and HMAC-SHA256 authenticates
(encrypt-then-MAC) with subkeys derived from the master key.

## Source

| Item | Shape | Behaviour |
|---|---|---|
| `SecretSource::new(inner, key, sensitive)` | `(&Source, SecretKey, Array[String]) -> SecretSource` | wraps any source; `collect` unseals tokens before merge |
| origin label | sensitive path | `secret:redacted`; other paths keep the inner label |
| origin position | any path | delegated to the inner source |
| origin locator | — | hidden (`None`) |
| `kind` / `raw_locator` | — | delegated to the inner source, so live polling still works |

Getters on a `Config` built from a `SecretSource` return plaintext. A parse error
from the inner source has token payloads redacted before it is re-raised.

## Errors

Failures reuse `ConfigError` so callers catch one type; exact messages are in
[errors.md](errors.md#secrets-module).
