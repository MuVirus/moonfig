# Sensitive value encryption and redaction

> Sensitive value surface: algorithms, token format, key sources, sensitivity
> rules, value coverage, source integration, origin and error redaction. Status:
> `full` / `partial` / `planned`. Core is the optional `moonfig-secrets` module.
> Acceptance: [secrets-api](../secrets-api.md),
> [tests](../../../modules/moonfig-secrets/secrets/secrets_test.mbt).

## Encryption suite

- **ChaCha20**
  - Status: full
  - RFC 8439 stream cipher used to encrypt sensitive values.
- **HMAC-SHA256 authentication**
  - Status: full
  - Encrypt-then-MAC; constant-time tag compare.
- **HMAC-SHA256 subkey derivation**
  - Status: full
  - Derives separate encryption and authentication subkeys from the master key.
- **Fresh nonce per encryption**
  - Status: full
  - 12-byte system random; failure raises instead of falling back to weak randomness.
- **Runtime algorithm selection**
  - Status: planned
  - Single suite; choosing between multiple algorithms is not implemented.

## Token format

- **`moonfig:v1:` prefix**
  - Status: full
  - Current token format version; a future algorithm change introduces a new prefix so old tokens stay readable.
  - Payload is URL-safe base64 (no padding) of nonce ‖ tag ‖ ciphertext.
- **Type tag**
  - Status: full
  - Encrypted first byte: `s` string, `b` bytes, `j` JSON scalar.

## Key

- **`SecretKey::from_bytes`**
  - Status: full
  - Raw key, exactly 32 bytes.
- **`SecretKey::from_base64`**
  - Status: full
  - URL-safe base64.
- **`SecretKey::from_env`**
  - Status: full
  - Reads an env var; errors name the variable only.
- **`SecretKey::random`**
  - Status: full
  - System randomness.
- **`Show` redaction**
  - Status: full
  - Always prints `SecretKey(<redacted>)`.
- **Key rotation**
  - Status: planned
  - One key per source; multi-key decrypt / re-seal not yet.
- **External KMS / Vault provider**
  - Status: planned
  - Belongs to remote Tier 3.

## Sensitivity rules

- **Exact path**
  - Status: full
  - `db.password`.
- **Wildcard `*` / `a.*`**
  - Status: full
  - `*` matches all; `a.*` matches everything under `a.`.
- **Container match**
  - Status: full
  - Exact hit on a table/array seals every leaf under it.

## Value coverage

- **String**
  - Status: full
  - Encrypted directly.
- **Bytes**
  - Status: full
  - Encrypted directly.
- **Int / Float / Bool / Null**
  - Status: full
  - Encrypted as JSON text, restored on unseal.
- **Table / array shape**
  - Status: full
  - Keys and ordinary fields stay plaintext.

## Write-back

- **JSON / TOML / YAML**
  - Status: full
  - The token is an ordinary string value, written as-is.

## Source integration

- **`SecretSource` transparent unseal**
  - Status: full
  - Unseals tokens in `collect`.
- **Getters read plaintext**
  - Status: full
  - A `Config` built from `SecretSource` returns plaintext.
- **Live polling**
  - Status: full
  - `kind` / `raw_locator` delegated to the inner source.

## Redaction

- **Sensitive origin label**
  - Status: full
  - Label `secret:redacted`; position delegated; locator hidden.
- **Ordinary origin label**
  - Status: full
  - Inner origin label preserved.
- **Wrong key / tampered / malformed error**
  - Status: full
  - `InvalidValue(path, "a valid encrypted secret", detail)`; no key, plaintext or ciphertext.
- **Inner source error**
  - Status: full
  - Token payloads redacted before re-raising.
- **Token masking**
  - Status: full
  - `redact_text` masks token payloads as `[REDACTED]`.
- **Known secret masking**
  - Status: full
  - `redact_text` replaces literal secret strings.
